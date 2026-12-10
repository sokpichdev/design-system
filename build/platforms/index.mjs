// Platform registry. Adding a platform = create build/platforms/<name>.mjs and add it here.
import swiftTokens from './swift-tokens.mjs';
import swiftui from './swiftui.mjs';
import uikit from './uikit.mjs';
import flutter from './flutter.mjs';
import reactNative from './react-native.mjs';
import docs from './docs.mjs';

export const platforms = [swiftTokens, swiftui, uikit, flutter, reactNative, docs];
