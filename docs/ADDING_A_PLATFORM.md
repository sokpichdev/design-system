# Adding a platform

Adding a platform is always the same two-part job:

1. **One new file** in `build/platforms/` + one line in `build/platforms/index.mjs`.
2. **One new package folder** in `packages/<platform>/` with the hand-written runtime (theme wiring, helpers).

Nothing in `tokens/`, `build/build.mjs` or the other platforms changes.

## Anatomy of a platform module

```js
// build/platforms/<name>.mjs
export default {
  name: 'compose',                         // unique; also the Style Dictionary platform key
  hooks: { formats: { 'compose/…': fn } }, // its OWN formats/transforms (prefix names with the platform)
  platform: (ctx) => ({ buildPath, files }), // Style Dictionary platform config, called once per theme
  outputs: ['packages/android/…/tokens/'],  // generated dirs it owns (used by clean/check)
};
```

`ctx = { theme, themes, isDefault, tokens }`:
- emit **theme-independent** files (core, spacing, typography …) only when `isDefault` is true;
- emit **one colors file per theme** every pass (`theme` = `light`, `dark`, …);
- `tokens` = resolved tokens for this pass (e.g. to emit one file per category).

Shared, platform-agnostic helpers live in `build/lib/tokens.mjs`: `isCore`, `isThemed`, `isUnthemedSemantic`,
`groupByCategory`, `memberName` (→ `stackMd`), `pascal`, value parsers (`parseColor`, `parseDimension`,
`parseDuration`, `parseShadow`, `parseTypography` …) and `header()` for the DO-NOT-EDIT banner.

Each format receives `{ dictionary, options }`; `dictionary.allTokens` are fully resolved (references
replaced). Copy `build/platforms/_template.mjs` to start.

## Example: Jetpack Compose

1. `cp build/platforms/_template.mjs build/platforms/compose.mjs` and implement:
   - `compose/core` → `DSCore.kt` (`internal object DSCore`) — default theme only
   - `compose/semantic` → `DSSpacing.kt`, `DSRadius.kt`, … (`object DSSpacing { val md = 16.dp }`, `sp` for font sizes,
     `TextStyle` for typography, `Long` ms for durations) — default theme only
   - `compose/colors` → `DSColors.kt` (`@Immutable data class DSColors(...)`) — default theme only
   - `compose/colors-theme` → `DSColorsLight.kt` / `DSColorsDark.kt` (`val LightDSColors = DSColors(...)`) — every theme
   - colors: `Color(0xAARRGGBB)` — use `argbHex(parseColor(v))`
2. Register: add `import compose from './compose.mjs'` and `compose` to the `platforms` array in `build/platforms/index.mjs`.
3. Create `packages/android/` (Gradle library module, see its README): `build.gradle.kts`, hand-written `DSTheme`
   composable that provides `LocalDSColors` and maps to `MaterialTheme`, unit tests.
4. `npm run build` → files appear under the module's `tokens/` dir. Commit tokens + generated files.
5. CI: add a job (`./gradlew :designsystem:test lint`) after `tokens`, and a publish step to the `release` job.
6. Versioning: add `build.gradle.kts`'s `version = "…"` to `manifests` in `build/version.mjs`.
7. Docs: install + usage snippet in `README.md`.

Android Views (XML) is a second module (`android-xml.mjs`) writing `values/ds_*.xml` + `values-night/ds_colors.xml`
(dark theme → night qualifier) into the **same** `packages/android` folder.

## Example: React Native

> **Implemented** in `build/platforms/react-native.mjs` + `packages/react-native/`; use it as a working reference.

1. `build/platforms/react-native.mjs`: emit TypeScript into `packages/react-native/src/tokens/`:
   - `spacing.ts` etc.: `export const spacing = { md: 16 } as const;` (unitless numbers = dp)
   - `typography.ts`: `{ fontSize, lineHeight, fontWeight: '600', letterSpacing }` (RN `TextStyle`; omit `fontFamily` for "System")
   - `colors.ts`: `export const colors = { light: {...}, dark: {...} } as const; export type DSColors = typeof colors.light;`
   - `index.ts`: barrel (generate it, like Flutter's `tokens.dart`, so new categories export automatically)
2. Register it in `build/platforms/index.mjs`.
3. `packages/react-native/`: `package.json` (name, `main`, `types`), hand-written `useDSColors()` (uses `useColorScheme()`),
   `ThemeProvider`, jest tests, `tsconfig.json`.
4. CI: `npm ci && npx tsc --noEmit && npx jest` in that folder; publish on tag.
5. Add its `package.json` to `build/version.mjs` manifests.

## Checklist
- [ ] `build/platforms/<name>.mjs` with prefixed format names and `outputs`
- [ ] registered in `build/platforms/index.mjs`
- [ ] `packages/<name>/` with runtime helpers + tests
- [ ] `npm run build` twice → no diff (`npm run check`)
- [ ] CI job + release step, manifest in `build/version.mjs`
- [ ] README install/usage section, CHANGELOG entry (MINOR)
