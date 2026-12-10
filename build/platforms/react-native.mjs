// React Native -> packages/react-native/src/tokens (TypeScript constants, RN style objects).
// Self-contained: registers its own formats. Names match Swift/Flutter (DSSpacing.md, DSColors.light.bgPrimary).
import {
  header, isThemed, isUnthemedSemantic, groupByCategory, categoryType, pascal, memberName, doc,
  parseColor, parseDimension, parseDuration, parseFontWeight, parseNumber, parseShadow, parseTypography,
  rgbaHex, num,
} from '../lib/tokens.mjs';

const OUT = 'packages/react-native/src/tokens/';
const IDENT = /^[A-Za-z_$][A-Za-z0-9_$]*$/;
const key = (n) => (IDENT.test(n) ? n : JSON.stringify(n));
const str = (s) => `'${String(s).replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`;
/** RN accepts #RRGGBBAA; drop the alpha when opaque for readability. */
const hex = (c) => {
  const h = rgbaHex(c);
  return `#${h.endsWith('FF') ? h.slice(0, 6) : h}`;
};
const weight = (v) => str(String(Math.min(900, Math.max(100, Math.round(parseFontWeight(v) / 100) * 100))));
const docLine = (t, indent = '  ') => (doc(t) ? `${indent}/** ${doc(t).replace(/\*\//g, '*\\/')} */\n` : '');

/** $type -> [TS type for the whole category (or null = inferred), literal(value)] */
const TYPES = {
  dimension: (v) => num(parseDimension(v)),
  number: (v) => num(parseNumber(v)),
  // Milliseconds, as used by Animated / Reanimated.
  duration: (v) => num(parseDuration(v)),
  fontWeight: weight,
  fontFamily: (v) => str(Array.isArray(v) ? v[0] : v),
  color: (v) => str(hex(parseColor(v))),
  // iOS shadow* props + Android elevation (approximated from the blur radius).
  shadow: (v) => {
    const s = parseShadow(v);
    const opaque = { ...s.color, a: 255 };
    return `{ shadowColor: ${str(hex(opaque))}, shadowOffset: { width: ${num(s.x)}, height: ${num(s.y)} }, ` +
      `shadowOpacity: ${num(s.color.a / 255)}, shadowRadius: ${num(s.blur / 2)}, elevation: ${num(s.blur > 0 ? Math.max(1, Math.round(s.blur / 3)) : 0)} }`;
  },
  // "System" = platform default font -> omit fontFamily. lineHeight/letterSpacing are absolute (points).
  typography: (v) => {
    const t = parseTypography(v);
    const family = t.fontFamily === 'System' ? '' : `fontFamily: ${str(t.fontFamily)}, `;
    return `{ ${family}fontSize: ${num(t.fontSize)}, fontWeight: ${weight(t.fontWeight)}, lineHeight: ${num(t.lineHeight)}, letterSpacing: ${num(t.letterSpacing)} }`;
  },
};
/** Categories whose values are RN style objects get a `satisfies` check against RN's style types. */
const STYLE_TYPE = { typography: 'TextStyle', shadow: 'ViewStyle' };

const literal = (t) => {
  const f = TYPES[t.$type];
  if (!f) throw new Error(`react-native: unsupported $type "${t.$type}" (${t.path.join('.')})`);
  return f(t.$value);
};
const fileFor = (category) => category; // spacing.ts, borderWidth.ts …

const formats = {
  'react-native/category': ({ dictionary, options }) => {
    const tokens = dictionary.allTokens.filter((t) => isUnthemedSemantic(t) && t.path[0] === options.category);
    categoryType(options.category, tokens);
    const name = `DS${pascal(options.category)}`;
    const styleType = STYLE_TYPE[tokens[0].$type];
    const importLine = styleType ? `import type { ${styleType} } from 'react-native';\n\n` : '';
    const check = styleType ? ` satisfies Record<string, ${styleType}>` : '';
    return `${header()}

${importLine}/** Semantic \`${options.category}\` tokens${tokens[0].$type === 'duration' ? ' (milliseconds)' : ''}. */
export const ${name} = {
${tokens.map((t) => `${docLine(t)}  ${key(memberName(t))}: ${literal(t)},`).join('\n')}
} as const${check};

export type ${name}Name = keyof typeof ${name};
`;
  },

  'react-native/colors-theme': ({ dictionary, options }) => `${header()}

import type { DSColorTheme } from './colors';

/** \`${options.theme}\` theme. */
export const ${options.theme}: DSColorTheme = {
${dictionary.allTokens.filter(isThemed).map((t) => `  ${key(memberName(t))}: ${literal(t)},`).join('\n')}
};
`,

  'react-native/colors': ({ dictionary, options }) => {
    const tokens = dictionary.allTokens.filter(isThemed);
    const themes = options.themes;
    return `${header()}

${themes.map((th) => `import { ${th} } from './colors.${th}';`).join('\n')}

/** Semantic colors for ONE theme. Values are \`#RRGGBB\` / \`#RRGGBBAA\` strings. */
export interface DSColorTheme {
${tokens.map((t) => `${docLine(t)}  ${key(memberName(t))}: string;`).join('\n')}
}

export type DSColorName = keyof DSColorTheme;

/** Built-in themes. In components use \`useDSColors()\`, which follows light/dark and app overrides. */
export const DSColors = { ${themes.map((th) => `${key(th)}: ${th}`).join(', ')} } as const;

export type DSColorSchemeName = keyof typeof DSColors;

/** Every color token name, in declaration order. */
export const DSColorNames: readonly DSColorName[] = [
${tokens.map((t) => `  ${str(memberName(t))},`).join('\n')}
];
`;
  },

  'react-native/barrel': ({ options }) => `${header()}

${options.modules.map((m) => `export * from './${m}';`).join('\n')}
`,
};

export default {
  name: 'react-native',
  hooks: { formats },
  platform: ({ theme, themes, isDefault, tokens }) => {
    const files = [{ destination: `colors.${theme}.ts`, format: 'react-native/colors-theme', options: { theme } }];
    if (isDefault) {
      const categories = [...groupByCategory(tokens.filter(isUnthemedSemantic)).keys()];
      files.push(
        ...categories.map((category) => ({ destination: `${fileFor(category)}.ts`, format: 'react-native/category', options: { category } })),
        { destination: 'colors.ts', format: 'react-native/colors', options: { themes } },
        { destination: 'index.ts', format: 'react-native/barrel', options: { modules: [...categories.map(fileFor), 'colors'] } },
      );
    }
    return { buildPath: OUT, files };
  },
  outputs: [OUT],
};
