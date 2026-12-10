// Flutter -> packages/flutter/lib/src/tokens (Dart const classes + DSColors ThemeExtension).
// Self-contained: registers its own formats.
import {
  header, isCore, isThemed, isUnthemedSemantic, groupByCategory, categoryType, pascal, memberName, doc,
  parseColor, parseDimension, parseDuration, parseFontWeight, parseNumber, parseShadow, parseTypography,
  argbHex, num,
} from '../lib/tokens.mjs';

const OUT = 'packages/flutter/lib/src/tokens/';
const PACKAGE = 'design_system';
const DART_RESERVED = new Set(['default', 'in', 'is', 'new', 'null', 'true', 'false', 'class', 'const', 'final', 'var', 'void', 'this', 'super', 'switch', 'case', 'do', 'if', 'else', 'for', 'while', 'return', 'enum', 'extends', 'with', 'try', 'catch', 'throw', 'assert', 'break', 'continue', 'rethrow', 'finally']);
const ident = (n) => {
  if (DART_RESERVED.has(n)) throw new Error(`flutter: token name "${n}" is a Dart reserved word – rename the token.`);
  return n;
};
const snake = (s) => s.replace(/([a-z0-9])([A-Z])/g, '$1_$2').toLowerCase();
const dartString = (s) => `'${String(s).replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`;
const color = (v) => `Color(0x${argbHex(parseColor(v))})`;

/** $type -> [Dart type, literal(value)] */
const TYPES = {
  color: ['Color', color],
  dimension: ['double', (v) => num(parseDimension(v))],
  number: ['double', (v) => num(parseNumber(v))],
  duration: ['Duration', (v) => `Duration(microseconds: ${Math.round(parseDuration(v) * 1000)})`],
  fontWeight: ['FontWeight', (v) => `FontWeight.w${Math.min(900, Math.max(100, Math.round(parseFontWeight(v) / 100) * 100))}`],
  fontFamily: ['String', (v) => dartString(Array.isArray(v) ? v[0] : v)],
  shadow: ['List<BoxShadow>', (v) => {
    const s = parseShadow(v);
    return `<BoxShadow>[BoxShadow(color: ${color(`#${[s.color.r, s.color.g, s.color.b, s.color.a].map((n) => n.toString(16).padStart(2, '0')).join('')}`)}, offset: Offset(${num(s.x)}, ${num(s.y)}), blurRadius: ${num(s.blur)}, spreadRadius: ${num(s.spread)})]`;
  }],
  typography: ['TextStyle', (v) => {
    const t = parseTypography(v);
    // "System" = platform default font -> leave fontFamily unset so the platform font is used.
    const family = t.fontFamily === 'System' ? '' : `fontFamily: ${dartString(t.fontFamily)}, package: ${dartString(PACKAGE)}, `;
    return `TextStyle(${family}fontSize: ${num(t.fontSize)}, fontWeight: ${TYPES.fontWeight[1](t.fontWeight)}, height: ${num(t.lineHeight / t.fontSize)}, letterSpacing: ${num(t.letterSpacing)}, leadingDistribution: TextLeadingDistribution.even)`;
  }],
};
const dartType = (t) => {
  const e = TYPES[t.$type];
  if (!e) throw new Error(`flutter: unsupported $type "${t.$type}" (${t.path.join('.')})`);
  return e;
};
const docLine = (t, indent = '  ') => (doc(t) ? `${indent}/// ${doc(t)}\n` : '');
const field = (t) => `${docLine(t)}  static const ${dartType(t)[0]} ${ident(memberName(t))} = ${dartType(t)[1](t.$value)};`;

const IMPORT_PAINTING = "import 'package:flutter/painting.dart';";
// Only these $types need Flutter types; plain doubles/Durations/Strings come from dart:core.
const NEEDS_PAINTING = new Set(['color', 'shadow', 'typography', 'fontWeight']);
const imports = (tokens) => (tokens.some((t) => NEEDS_PAINTING.has(t.$type)) ? `${IMPORT_PAINTING}\n\n` : '');

const categoryFile = (category) => `ds_${snake(category)}.dart`;

const formats = {
  'flutter/core': ({ dictionary }) => `${header()}

${IMPORT_PAINTING}

/// Core primitive tokens.
///
/// INTERNAL to the design system: apps should use semantic tokens (DSSpacing, DSColors,
/// DSTypography …) so primitives can change without breaking them.
abstract final class DSCore {
${dictionary.allTokens.filter(isCore).map(field).join('\n')}
}
`,

  'flutter/category': ({ dictionary, options }) => {
    const tokens = dictionary.allTokens.filter((t) => isUnthemedSemantic(t) && t.path[0] === options.category);
    categoryType(options.category, tokens);
    const type = dartType(tokens[0])[0];
    return `${header()}

${imports(tokens)}/// Semantic \`${options.category}\` tokens.
abstract final class DS${pascal(options.category)} {
${tokens.map(field).join('\n')}

  /// Every \`${options.category}\` token by name, in declaration order.
  static const Map<String, ${type}> all = <String, ${type}>{
${tokens.map((t) => `    ${dartString(memberName(t))}: ${ident(memberName(t))},`).join('\n')}
  };
}
`;
  },

  'flutter/colors': ({ dictionary, options }) => {
    const tokens = dictionary.allTokens.filter(isThemed);
    const n = (t) => ident(memberName(t));
    return `${header()}

import 'package:flutter/material.dart';

${options.themes.map((th) => `part 'ds_colors_${snake(th)}.dart';`).join('\n')}

/// Semantic colors as a [ThemeExtension].
///
/// Reach them with \`Theme.of(context).extension<DSColors>()!\` or \`DSColors.of(context)\`.
@immutable
class DSColors extends ThemeExtension<DSColors> {
  const DSColors({
${tokens.map((t) => `    required this.${n(t)},`).join('\n')}
  });

${options.themes.map((th) => `  /// \`${th}\` theme.\n  static const DSColors ${ident(th)} = _${th};`).join('\n\n')}

  /// All generated themes keyed by name.
  static const Map<String, DSColors> all = <String, DSColors>{${options.themes.map((th) => `${dartString(th)}: ${th}`).join(', ')}};

  /// Colors of the closest [Theme]. Falls back to [light] if the extension is missing.
  static DSColors of(BuildContext context) => Theme.of(context).extension<DSColors>() ?? light;

${tokens.map((t) => `${docLine(t)}  final Color ${n(t)};`).join('\n')}

  /// Every color by token name, in declaration order (for catalogs, debugging, snapshots).
  Map<String, Color> toMap() => <String, Color>{
${tokens.map((t) => `    ${dartString(memberName(t))}: ${n(t)},`).join('\n')}
  };

  @override
  DSColors copyWith({
${tokens.map((t) => `    Color? ${n(t)},`).join('\n')}
  }) {
    return DSColors(
${tokens.map((t) => `      ${n(t)}: ${n(t)} ?? this.${n(t)},`).join('\n')}
    );
  }

  @override
  DSColors lerp(covariant ThemeExtension<DSColors>? other, double t) {
    if (other is! DSColors) return this;
    return DSColors(
${tokens.map((tk) => `      ${n(tk)}: Color.lerp(${n(tk)}, other.${n(tk)}, t)!,`).join('\n')}
    );
  }
}
`;
  },

  'flutter/colors-theme': ({ dictionary, options }) => `${header()}

part of 'ds_colors.dart';

const DSColors _${options.theme} = DSColors(
${dictionary.allTokens.filter(isThemed).map((t) => `  ${ident(memberName(t))}: ${color(t.$value)},`).join('\n')}
);
`,

  'flutter/barrel': ({ options }) => `${header()}

${options.files.map((f) => `export '${f}';`).join('\n')}
`,
};

export default {
  name: 'flutter',
  hooks: { formats },
  platform: ({ theme, themes, isDefault, tokens }) => {
    const categories = [...groupByCategory(tokens.filter(isUnthemedSemantic)).keys()];
    const files = [{ destination: `ds_colors_${snake(theme)}.dart`, format: 'flutter/colors-theme', options: { theme } }];
    if (isDefault) {
      const exported = ['ds_core.dart', ...categories.map(categoryFile), 'ds_colors.dart'];
      files.push(
        { destination: 'ds_core.dart', format: 'flutter/core' },
        ...categories.map((category) => ({ destination: categoryFile(category), format: 'flutter/category', options: { category } })),
        { destination: 'ds_colors.dart', format: 'flutter/colors', options: { themes } },
        { destination: 'tokens.dart', format: 'flutter/barrel', options: { files: exported } },
      );
    }
    return { buildPath: OUT, files };
  },
  outputs: [OUT],
};
