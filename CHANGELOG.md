# Changelog

All notable changes to this project are documented here. One version applies to every platform
(SwiftPM, Flutter, and future packages). Format: [Keep a Changelog](https://keepachangelog.com/),
versioning: [SemVer](https://semver.org/) — see README › Versioning.

## [Unreleased]

## [0.1.0] - 2026-12-10

### Added
- DTCG token sources: core primitives, semantic tokens, light/dark themes (placeholder brand values).
- Style Dictionary 5 build with per-platform modules: `swift-tokens`, `swiftui`, `uikit`, `flutter`.
- Swift package (iOS 15+): `DesignTokens`, `DesignSystemSwiftUI`, `DesignSystemUIKit`.
- Flutter package `design_system`: token classes, `DSColors` ThemeExtension, `DSTheme.light()/dark()`, example app.
- Generated token reference `docs/TOKENS.md`, MIT license.
- CI: generated-code check, Swift build/test (macOS + iOS Simulator), Flutter analyze/test, tag releases.
