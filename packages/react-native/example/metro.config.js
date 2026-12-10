// Resolves the design-system package straight from ../src (its "react-native" entry), so the example always
// shows the current tokens without building or packing. Like examples/ios using `path: ../..`.
const path = require('path');
const { getDefaultConfig } = require('expo/metro-config');

const projectRoot = __dirname;
const packageSrc = path.resolve(projectRoot, '../src');

const config = getDefaultConfig(projectRoot);
config.watchFolders = [packageSrc];
config.resolver.extraNodeModules = { '@sokpichdev/design-system-react-native': packageSrc };
// One copy of react / react-native: everything (including ../src) resolves from this app's node_modules.
config.resolver.nodeModulesPaths = [path.resolve(projectRoot, 'node_modules')];
config.resolver.disableHierarchicalLookup = true;

module.exports = config;
