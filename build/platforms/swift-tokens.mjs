// Swift raw tokens -> packages/ios/Sources/DesignTokens/Generated (Foundation only, no UI imports).
// Shared by the SwiftUI and UIKit layers. Self-contained: registers its own formats.
import {
  header, isCore, isThemed, isUnthemedSemantic, groupByCategory, categoryType, pascal, memberName, doc,
  parseColor, parseDimension, parseDuration, parseFontWeight, parseNumber, parseShadow, parseTypography,
  rgbaHex, num,
} from '../lib/tokens.mjs';

const SWIFT_KEYWORDS = new Set(['default', 'case', 'class', 'struct', 'enum', 'func', 'let', 'var', 'import', 'in', 'is', 'as', 'return', 'self', 'Self', 'static', 'protocol', 'extension', 'init', 'internal', 'public', 'private', 'operator', 'where', 'switch', 'repeat', 'while', 'for', 'if', 'else', 'do', 'try', 'throw', 'nil', 'true', 'false', 'super', 'Type']);
export const swiftIdent = (n) => (SWIFT_KEYWORDS.has(n) ? `\`${n}\`` : n);
const swiftString = (s) => JSON.stringify(String(s));

/** $type -> [Swift type, literal(value, token)] */
const TYPES = {
  color: ['DSRGBA', (v) => `DSRGBA(0x${rgbaHex(parseColor(v))})`],
  dimension: ['CGFloat', (v) => num(parseDimension(v))],
  number: ['Double', (v) => num(parseNumber(v))],
  duration: ['TimeInterval', (v) => num(parseDuration(v) / 1000)],
  fontWeight: ['Int', (v) => String(parseFontWeight(v))],
  fontFamily: ['String', (v) => swiftString(Array.isArray(v) ? v[0] : v)],
  shadow: ['DSShadowValue', (v) => {
    const s = parseShadow(v);
    return `DSShadowValue(color: DSRGBA(0x${rgbaHex(s.color)}), x: ${num(s.x)}, y: ${num(s.y)}, blur: ${num(s.blur)}, spread: ${num(s.spread)})`;
  }],
  typography: ['DSTypographyValue', (v, t) => {
    const ty = parseTypography(v);
    const ios = t.$extensions?.['com.designsystem.ios']?.textStyle ?? 'body';
    return `DSTypographyValue(fontFamily: ${swiftString(ty.fontFamily)}, fontSize: ${num(ty.fontSize)}, fontWeight: ${ty.fontWeight}, lineHeight: ${num(ty.lineHeight)}, letterSpacing: ${num(ty.letterSpacing)}, textStyle: .${ios})`;
  }],
};
export const swiftType = (t) => {
  const entry = TYPES[t.$type];
  if (!entry) throw new Error(`swift: unsupported $type "${t.$type}" (${t.path.join('.')})`);
  return entry;
};
export const swiftLiteral = (t) => swiftType(t)[1](t.$value, t);
const docLine = (t, indent) => (doc(t) ? `${indent}/// ${doc(t)}\n` : '');

const OUT = 'packages/ios/Sources/DesignTokens/Generated/';

const formats = {
  'swift/ds-core': ({ dictionary }) => {
    const body = dictionary.allTokens.filter(isCore).map((t) =>
      `${docLine(t, '    ')}    public static let ${swiftIdent(memberName(t))}: ${swiftType(t)[0]} = ${swiftLiteral(t)}`).join('\n');
    return `${header()}

import Foundation

/// Core primitive tokens.
///
/// - Important: INTERNAL to the design system. Apps should use semantic tokens
///   (\`DSSpacing\`, \`DSColorTheme\`, \`DSTypography\` …) so primitives can change without breaking them.
public enum DSCore {
${body}
}
`;
  },

  'swift/ds-semantic': ({ dictionary }) => {
    const out = [];
    for (const [category, tokens] of groupByCategory(dictionary.allTokens.filter(isUnthemedSemantic))) {
      const typeName = `DS${pascal(category)}`;
      const [valueType] = swiftType(tokens[0]);
      categoryType(category, tokens);
      const members = tokens.map((t) =>
        `${docLine(t, '    ')}    static let ${swiftIdent(memberName(t))} = ${typeName}(name: ${swiftString(t.path.join('.'))}, value: ${swiftLiteral(t)})`).join('\n');
      out.push(`/// Semantic \`${category}\` tokens.
public struct ${typeName}: DSToken {
    public let name: String
    public let value: ${valueType}
    public init(name: String, value: ${valueType}) {
        self.name = name
        self.value = value
    }
}

public extension ${typeName} {
${members}

    /// Every \`${category}\` token, in declaration order.
    static let allCases: [${typeName}] = [${tokens.map((t) => `.${swiftIdent(memberName(t))}`).join(', ')}]
}`);
    }
    return `${header()}

import Foundation

${out.join('\n\n')}
`;
  },

  // Struct definition (shape) for themed colors – generated once from the default theme.
  'swift/ds-color-theme': ({ dictionary, options }) => {
    const tokens = dictionary.allTokens.filter(isThemed);
    const props = tokens.map((t) => `${docLine(t, '    ')}    public let ${swiftIdent(memberName(t))}: DSRGBA`).join('\n');
    const params = tokens.map((t) => `        ${swiftIdent(memberName(t))}: DSRGBA`).join(',\n');
    const assigns = tokens.map((t) => `        self.${memberName(t)} = ${swiftIdent(memberName(t))}`).join('\n');
    const themes = options.themes.map((th) => `${swiftString(th)}: .${swiftIdent(th)}`).join(', ');
    return `${header()}

import Foundation

/// Raw semantic color values for ONE theme. UI layers combine themes into dynamic colors
/// (\`Color.ds.textPrimary\`, \`UIColor.ds.textPrimary\`).
public struct DSColorTheme: Sendable, Hashable {
    public let name: String
${props}

    public init(
        name: String,
${params}
    ) {
        self.name = name
${assigns}
    }

    /// All generated themes keyed by name.
    public static let all: [String: DSColorTheme] = [${themes}]

    /// Copy of this theme with some colors replaced; omitted arguments keep their current value.
    ///
    /// \`\`\`swift
    /// let brandLight = DSColorTheme.light.with(name: "brand-light", actionPrimaryDefault: DSRGBA(0x7C3AEDFF))
    /// \`\`\`
    public func with(
        name: String? = nil,
${tokens.map((t) => `        ${swiftIdent(memberName(t))}: DSRGBA? = nil`).join(',\n')}
    ) -> DSColorTheme {
        DSColorTheme(
            name: name ?? self.name,
${tokens.map((t) => `            ${memberName(t)}: ${swiftIdent(memberName(t))} ?? self.${memberName(t)}`).join(',\n')}
        )
    }

    /// Every color of this theme with its token name, in declaration order (for catalogs, debugging, snapshots).
    public var allColors: [(name: String, value: DSRGBA)] {
        [
${tokens.map((t) => `            (${swiftString(memberName(t))}, ${swiftIdent(memberName(t))}),`).join('\n')}
        ]
    }
}
`;
  },

  'swift/ds-color-theme-values': ({ dictionary, options }) => {
    const tokens = dictionary.allTokens.filter(isThemed);
    const args = tokens.map((t) => `        ${memberName(t)}: ${swiftLiteral(t)}`).join(',\n');
    return `${header()}

import Foundation

public extension DSColorTheme {
    /// \`${options.theme}\` theme.
    static let ${swiftIdent(options.theme)} = DSColorTheme(
        name: ${swiftString(options.theme)},
${args}
    )
}
`;
  },
};

export default {
  name: 'swift-tokens',
  hooks: { formats },
  /** @param {{theme: string, themes: string[], isDefault: boolean}} ctx */
  platform: ({ theme, themes, isDefault }) => ({
    buildPath: OUT,
    files: [
      ...(isDefault
        ? [
            { destination: 'DSCore.swift', format: 'swift/ds-core' },
            { destination: 'DSSemantic.swift', format: 'swift/ds-semantic' },
            { destination: 'DSColorTheme.swift', format: 'swift/ds-color-theme', options: { themes } },
          ]
        : []),
      { destination: `DSColorTheme+${pascal(theme)}.swift`, format: 'swift/ds-color-theme-values', options: { theme } },
    ],
  }),
  /** Directories this platform owns (used by `npm run clean`). */
  outputs: [OUT],
};
