// UIKit layer -> packages/ios/Sources/DesignSystemUIKit/Generated
// Generates typed, documented `UIColor.ds.<token>` accessors (dynamic via trait collection).
import { header, isThemed, memberName, doc } from '../lib/tokens.mjs';
import { swiftIdent } from './swift-tokens.mjs';

const OUT = 'packages/ios/Sources/DesignSystemUIKit/Generated/';

const formats = {
  'uikit/colors': ({ dictionary }) => {
    const members = dictionary.allTokens.filter(isThemed).map((t) => {
      const d = doc(t) ? `    /// ${doc(t)}\n` : '';
      return `${d}    var ${swiftIdent(memberName(t))}: UIColor { color(\\.${memberName(t)}) }`;
    }).join('\n');
    return `${header()}

#if canImport(UIKit)
import UIKit
import DesignTokens

public extension DSUIKitColors {
${members}
}
#endif
`;
  },
};

export default {
  name: 'uikit',
  hooks: { formats },
  platform: ({ isDefault }) => ({
    buildPath: OUT,
    files: isDefault ? [{ destination: 'DSUIKitColors+Generated.swift', format: 'uikit/colors' }] : [],
  }),
  outputs: [OUT],
};
