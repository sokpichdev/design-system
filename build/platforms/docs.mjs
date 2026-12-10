// Docs -> docs/TOKENS.md: human-readable token reference (always in sync; verified by `npm run check`).
// Also a minimal example of a non-code platform module.
import {
  header, isThemed, isUnthemedSemantic, groupByCategory, pascal, memberName, doc,
  parseColor, parseDimension, parseDuration, parseNumber, parseShadow, parseTypography, rgbaHex, num,
} from '../lib/tokens.mjs';

const OUT = 'docs/';
const colorsByTheme = {}; // filled once per theme pass; emitted on the last pass

const hex = (v) => {
  const h = rgbaHex(parseColor(v));
  return `\`#${h.endsWith('FF') ? h.slice(0, 6) : h}\``;
};
const display = (t) => {
  const v = t.$value;
  switch (t.$type) {
    case 'dimension': return `${num(parseDimension(v))}`;
    case 'number': return num(parseNumber(v));
    case 'duration': return `${num(parseDuration(v))} ms`;
    case 'shadow': { const s = parseShadow(v); return `x ${num(s.x)}, y ${num(s.y)}, blur ${num(s.blur)}, ${hex(`#${rgbaHex(s.color)}`)}`; }
    case 'typography': { const ty = parseTypography(v); return `${num(ty.fontSize)} / ${num(ty.lineHeight)}, weight ${ty.fontWeight}${ty.letterSpacing ? `, tracking ${num(ty.letterSpacing)}` : ''}${ty.fontFamily === 'System' ? '' : `, ${ty.fontFamily}`}`; }
    default: return `\`${JSON.stringify(v)}\``;
  }
};
const cell = (s) => (s ?? '').replace(/\|/g, '\\|');

const formats = {
  'docs/tokens-md': ({ dictionary, options }) => {
    const out = [`<!-- ${header('').replace(/^ /gm, '').replace(/\n/g, ' ')} -->`, '', '# Token reference', '',
      'Semantic tokens only — these are the public API. Dimensions are points (iOS) / logical pixels (Flutter, React Native).', ''];

    const themes = options.themes;
    const colors = colorsByTheme[themes[0]];
    out.push('## Colors', '',
      'SwiftUI `Color.ds.<name>` · UIKit `UIColor.ds.<name>` · Flutter `context.dsColors.<name>` · React Native `useDSColors().<name>`', '',
      `| Name | ${themes.map(pascal).join(' | ')} | Description |`,
      `| --- | ${themes.map(() => '---').join(' | ')} | --- |`);
    colors.forEach((t, i) => {
      out.push(`| \`${memberName(t)}\` | ${themes.map((th) => hex(colorsByTheme[th][i].$value)).join(' | ')} | ${cell(doc(t))} |`);
    });

    for (const [category, tokens] of groupByCategory(dictionary.allTokens.filter(isUnthemedSemantic))) {
      const type = `DS${pascal(category)}`;
      out.push('', `## ${pascal(category).replace(/([a-z])([A-Z])/g, '$1 $2')}`, '',
        `Swift \`${type}.<name>\` (\`.value\` for the raw number) · Flutter / React Native \`${type}.<name>\``, '',
        '| Name | Value | Description |', '| --- | --- | --- |');
      for (const t of tokens) out.push(`| \`${memberName(t)}\` | ${display(t)} | ${cell(doc(t))} |`);
    }
    return `${out.join('\n')}\n`;
  },
};

export default {
  name: 'docs',
  hooks: { formats },
  platform: ({ theme, themes, tokens }) => {
    colorsByTheme[theme] = tokens.filter(isThemed);
    const isLast = theme === themes.at(-1);
    return {
      buildPath: OUT,
      files: isLast ? [{ destination: 'TOKENS.md', format: 'docs/tokens-md', options: { themes } }] : [],
    };
  },
  outputs: [`${OUT}TOKENS.md`],
};
