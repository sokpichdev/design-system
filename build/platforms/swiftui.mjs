// SwiftUI layer -> packages/ios/Sources/DesignSystemSwiftUI/Generated
// Generates typed, documented `Color.ds.<token>` accessors (light/dark resolved at runtime).
// Raw values come from the DesignTokens target (see swift-tokens.mjs).
import { header, isThemed, memberName, doc } from '../lib/tokens.mjs';
import { swiftIdent } from './swift-tokens.mjs';

const OUT = 'packages/ios/Sources/DesignSystemSwiftUI/Generated/';

const formats = {
  'swiftui/colors': ({ dictionary }) => {
    const members = dictionary.allTokens.filter(isThemed).map((t) => {
      const d = doc(t) ? `    /// ${doc(t)}\n` : '';
      return `${d}    var ${swiftIdent(memberName(t))}: Color { color(\\.${memberName(t)}) }`;
    }).join('\n');
    return `${header()}

import SwiftUI
import DesignTokens

public extension DSSwiftUIColors {
${members}
}
`;
  },
};

export default {
  name: 'swiftui',
  hooks: { formats },
  platform: ({ isDefault }) => ({
    buildPath: OUT,
    files: isDefault ? [{ destination: 'DSSwiftUIColors+Generated.swift', format: 'swiftui/colors' }] : [],
  }),
  outputs: [OUT],
};
