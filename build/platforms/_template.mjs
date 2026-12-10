// TEMPLATE for a new platform (NOT registered). Copy to e.g. compose.mjs or react-native.mjs,
// implement the formats, then add it to build/platforms/index.mjs. See docs/ADDING_A_PLATFORM.md.
//
// A platform module is a plain object:
//   name     – unique id (also the Style Dictionary platform key)
//   hooks    – { formats, transforms } registered on the Style Dictionary instance (prefix names with your platform!)
//   platform – (ctx) => Style Dictionary platform config, called once per theme pass.
//              ctx = { theme, themes, isDefault, tokens }
//                isDefault: true on the default-theme pass – emit theme-independent files only then.
//                tokens:    all resolved tokens of this pass (to decide which files to emit).
//   outputs  – generated directories this platform owns (wiped by `npm run clean`).
//
// Example sketch for Jetpack Compose (packages/android/designsystem/src/main/kotlin/.../tokens):
//
// import { header, isCore, isThemed, isUnthemedSemantic, groupByCategory, pascal, memberName,
//          parseColor, parseDimension, argbHex, num } from '../lib/tokens.mjs';
//
// const OUT = 'packages/android/designsystem/src/main/kotlin/com/example/designsystem/tokens/';
// const formats = {
//   'compose/semantic': ({ dictionary }) => `${header()}\npackage com.example.designsystem.tokens\n\n` +
//     `import androidx.compose.ui.unit.dp\n\n` +
//     [...groupByCategory(dictionary.allTokens.filter(isUnthemedSemantic))].map(([cat, tokens]) =>
//       `object DS${pascal(cat)} {\n` +
//       tokens.map((t) => `    val ${memberName(t)} = ${num(parseDimension(t.$value))}.dp`).join('\n') + '\n}').join('\n\n'),
//   'compose/colors': ({ dictionary, options }) => `... data class DSColors(...) + val ${options.theme}DSColors = DSColors(...)`,
// };
//
// export default {
//   name: 'compose',
//   hooks: { formats },
//   platform: ({ theme, isDefault }) => ({
//     buildPath: OUT,
//     files: [
//       ...(isDefault ? [{ destination: 'DSSemantic.kt', format: 'compose/semantic' }] : []),
//       { destination: `DSColors${pascal(theme)}.kt`, format: 'compose/colors', options: { theme } },
//     ],
//   }),
//   outputs: [OUT],
// };

export {};
