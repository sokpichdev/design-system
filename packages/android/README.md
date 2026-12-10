# Android package (placeholder – not implemented)

Reserved for a Gradle library module (`com.yourorg.designsystem`, name TBD) published to Maven
(GitHub Packages / JitPack) from CI on `v*` tags.

## Intended output

### Jetpack Compose — `build/platforms/compose.mjs`
`designsystem/src/main/kotlin/<pkg>/tokens/`:
- `DSSpacing.kt`, `DSRadius.kt`, `DSSize.kt` … → `object DSSpacing { val md = 16.dp }`
- `DSTypography.kt` → `object DSTypography { val bodyMd = TextStyle(fontSize = 16.sp, lineHeight = 24.sp, …) }`
- `DSColors.kt` → `@Immutable data class DSColors(val bgPrimary: Color, …)` + `val LightDSColors`, `val DarkDSColors`
- Hand-written: `DSTheme { }` composable providing `LocalDSColors` via `CompositionLocalProvider` and mapping to `MaterialTheme`.

### Android Views (XML) — `build/platforms/android-xml.mjs`
`designsystem/src/main/res/`:
- `values/ds_dimens.xml` (`<dimen name="ds_spacing_md">16dp</dimen>`, text sizes in `sp`)
- `values/ds_colors.xml` + `values-night/ds_colors.xml` (dark theme overrides → automatic night mode)
- `values/ds_text_appearances.xml` (`TextAppearance.DS.BodyMd` styles)

See [docs/ADDING_A_PLATFORM.md](../../docs/ADDING_A_PLATFORM.md).
