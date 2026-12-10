# Changelog

All notable changes to this project are documented here. One version applies to every platform
(SwiftPM, Flutter, React Native, and future packages). Format: [Keep a Changelog](https://keepachangelog.com/),
versioning: [SemVer](https://semver.org/) — see README › Versioning.

## [Unreleased]
### Added
- React Native catalog example (`packages/react-native/example`, Expo SDK 58): sample screen, colors,
  typography and layout tabs, light/dark switch and a brand-colors toggle (`DSThemeProvider` overrides).
  CI typechecks, tests and Metro-bundles it; `scripts/screenshots-react-native.sh` refreshes README images.

## [1.2.0] - 2026-12-10
### Added
- React Native package `@sokpichdev/design-system-react-native` (RN 0.72+, no native code): generated
  TypeScript tokens with the same names as Swift/Flutter (`DSSpacing.md`, `DSTypography.bodyMd`,
  `DSColors.light.*`, `DSElevation.*` for iOS shadows + Android elevation, `DSDuration.*` in ms),
  `useDSColors()` / `useDSTheme()` following light/dark, optional `DSThemeProvider` for brand-color overrides
  and forcing a scheme, `resolveDSColors()`, and a `DSText` component.
- Release builds attach `design-system-react-native.tgz` to the GitHub release (install by URL).
- CI job: typecheck, Jest tests (incl. WCAG AA contrast) and `npm pack`.

## [1.1.1] - 2026-12-10
### Added
- iOS: apps can use their own colors without forking. `DSColorTheme.configure(light:dark:)` replaces the
  palette behind `Color.ds` / `UIColor.ds` app-wide, and `DSColorTheme.with(...)` copies a theme while
  changing only the given colors. Also `configuredLight` / `configuredDark` / `resetConfiguration()`.
- README "Using your own colors" (iOS + Flutter) and an AI-agent rule for brand colors.

### Changed
- `DSSwiftUIColors.standard` / `DSUIKitColors.standard` are now computed from the configured themes
  (they were `static let`). Code that only reads them is unaffected.

## [1.1.0] - 2026-12-10
### Added
- Swift `DSColorTheme.allColors`; Flutter `DSColors.toMap()` and `all` maps on every token class.
- iOS catalog example app (SwiftUI + UIKit) and a matching Flutter catalog example.
- README: why use it, AI-assisted development, screenshots; `docs/AI_AGENTS.md` rules for app repos.
- CI builds the iOS catalog.

## [1.0.0] - 2026-12-10
### Changed
- First stable release: token names and the Swift/Flutter APIs are now covered by SemVer.
  Same tokens and values as 0.1.0. SwiftPM: `from: "1.0.0"` (Xcode's default rule); Flutter: `ref: v1.0.0`.

## [0.1.0] - 2026-12-10

### Added
- DTCG token sources: core primitives, semantic tokens, light/dark themes (placeholder brand values).
- Style Dictionary 5 build with per-platform modules: `swift-tokens`, `swiftui`, `uikit`, `flutter`.
- Swift package (iOS 15+): `DesignTokens`, `DesignSystemSwiftUI`, `DesignSystemUIKit`.
- Flutter package `design_system`: token classes, `DSColors` ThemeExtension, `DSTheme.light()/dark()`, example app.
- Generated token reference `docs/TOKENS.md`, MIT license.
- CI: generated-code check, Swift build/test (macOS + iOS Simulator), Flutter analyze/test, tag releases.
