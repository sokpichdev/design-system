# design-system

Single source of truth for our mobile design tokens — spacing, sizes, radius, colors, typography,
elevation, motion — generated for **SwiftUI**, **UIKit** and **Flutter** from one set of
[W3C DTCG](https://www.designtokens.org/) JSON files. React Native and Jetpack Compose / Android Views
can be added later by adding one build module and one package folder ([guide](docs/ADDING_A_PLATFORM.md)).

```
tokens/                     ← edit these (DTCG JSON)
  core/                     ← primitives: palette, space scale, radii, font sizes … (INTERNAL, brand values live here)
  semantic/                 ← meaning: color.text.primary, spacing.screen, typography.body.md … (what apps use)
  themes/light|dark/        ← per-theme overrides of semantic colors
build/                      ← Style Dictionary 5 build (Node ESM)
  build.mjs                 ← loops themes × platforms
  platforms/<platform>.mjs  ← one self-contained module per target (+ index.mjs registry)
Package.swift               ← SwiftPM manifest (must be at repo root)
packages/
  ios/Sources/              ← DesignTokens, DesignSystemSwiftUI, DesignSystemUIKit (+ Generated/ dirs)
  flutter/                  ← Dart package `design_system`
  react-native/  android/   ← reserved placeholders
```

## Token tiers

| Tier | Example | Who uses it |
| --- | --- | --- |
| **core** | `core.color.blue.600`, `core.space.16` | Only semantic tokens. Exported (`DSCore`) but **internal** — may change any time. |
| **semantic** | `color.action.primary.default`, `spacing.md`, `typography.body.md` | **Apps.** Stable public API. |
| **themes** | `themes/dark` overrides `color.bg.primary` | Resolved automatically (dynamic colors / `ThemeExtension`). |

Rules enforced by the build:
- Semantic & theme tokens must be **references** (`{core.x.y}`), never literals → brand values exist only in `tokens/core`.
- A theme may only **override** semantic tokens, not add/remove them.
- Generated files start with `DO NOT EDIT – generated`; they are committed so apps need no Node toolchain.

Future **brands**: add `tokens/brands/<brand>/{core,themes/<theme>}/` — `build/config.mjs#layersFor` already
defines the layer order (core → brand core → semantic → theme → brand theme); the generated
`DSColorTheme` / `DSColors` types accept any theme instance.

### Naming in code
Token path minus its category, camelCased, inside a `DS<Category>` type:
`spacing.stack.md` → `DSSpacing.stackMd` · `typography.title.lg` → `DSTypography.titleLg` ·
`color.action.primary.pressed` → `Color.ds.actionPrimaryPressed` / `DSColors.actionPrimaryPressed`.

## Install

### iOS — Swift Package Manager (iOS 15+)
Xcode ▸ *File ▸ Add Package Dependencies…* → repo URL, *Up to Next Major* from `0.1.0`, or:

```swift
.package(url: "https://github.com/<org>/design-system.git", from: "0.1.0"),
// target dependencies – pick what you need:
.product(name: "DesignSystemSwiftUI", package: "design-system"),
.product(name: "DesignSystemUIKit", package: "design-system"),
.product(name: "DesignTokens", package: "design-system"), // raw values only
```

### Flutter (git dependency)
```yaml
dependencies:
  design_system:
    git:
      url: https://github.com/<org>/design-system.git
      path: packages/flutter
      ref: v0.1.0
```

## Usage

### SwiftUI
```swift
import DesignSystemSwiftUI   // re-exports DesignTokens

Text("Welcome")
    .dsTextStyle(.titleLg)                 // font + Dynamic Type + line height + tracking
    .foregroundStyle(Color.ds.textPrimary) // light/dark automatically
    .dsPadding(.md)
    .dsPadding(.horizontal, .screen)
    .background(Color.ds.bgSecondary)
    .dsCornerRadius(.card)
    .dsShadow(.sm)

VStack(spacing: DSSpacing.stackMd.value) { … }
withAnimation(.ds(.normal)) { … }
```

### UIKit
```swift
import DesignSystemUIKit

label.dsApply(.bodyMd)                       // UIFontMetrics → Dynamic Type
label.textColor = UIColor.ds.textSecondary   // dynamic via trait collection
stack.spacing = .ds(.md)
button.configuration?.dsTitleStyle(.label)
card.dsCornerRadius(.card); card.dsShadow(.md)
view.directionalLayoutMargins = NSDirectionalEdgeInsets(dsVertical: .sm, horizontal: .screen)
let attrs = DSTypography.bodyMd.attributes(color: .ds.textPrimary)
```

### Flutter
```dart
import 'package:design_system/design_system.dart';

MaterialApp(theme: DSTheme.light(), darkTheme: DSTheme.dark());

final colors = context.dsColors;            // == Theme.of(context).extension<DSColors>()!
Padding(
  padding: const EdgeInsets.all(DSSpacing.md),
  child: Text('Hi', style: DSTypography.bodyMd.copyWith(color: colors.textPrimary)),
);
Container(decoration: BoxDecoration(
  borderRadius: BorderRadius.circular(DSRadius.card), boxShadow: DSElevation.sm));
```
See [`packages/flutter/example`](packages/flutter/example).

### Custom fonts
Tokens use `"System"` (SF Pro / Roboto) until brand fonts exist. To switch: set `core.font.family.*`, rebuild, then
- iOS: drop files into `packages/ios/Sources/DesignSystemFonts/Resources/Fonts` (`<Family>-<Weight>` PostScript names) and call `DSFonts.registerBundledFonts()` at launch;
- Flutter: add files under `packages/flutter/fonts/` and declare them in `pubspec.yaml`.

## Developing

```sh
npm install
npm run build     # tokens → Swift + Dart
npm run check     # rebuild; fails if generated files differ from git (CI runs this)
npm run clean     # delete generated dirs
swift build && swift test
cd packages/flutter && flutter pub get && flutter analyze && flutter test
```

Edit **only** `tokens/**/*.json` (and hand-written code outside `Generated/` / `lib/src/tokens/`), run
`npm run build`, commit tokens + generated files together.

## Versioning

One semver tag (`vX.Y.Z`) versions **all** platforms. SwiftPM reads the tag; Flutter uses it as `ref`.

| Change | Bump |
| --- | --- |
| Rename or remove a semantic token, change a type, raise min OS | **MAJOR** |
| Add a token / category / theme / platform helper | **MINOR** |
| Tweak a value (color hex, size), fix generator output without API change | **PATCH** |

Core tokens are internal: renaming them is only MAJOR if a semantic token's *value* changes accordingly.

Release:
```sh
npm run version:set -- 1.2.0    # updates package.json + pubspec.yaml
# update CHANGELOG.md, commit
git tag v1.2.0 && git push --follow-tags   # CI verifies versions & creates the GitHub release
```

## Docs
- [Adding a platform](docs/ADDING_A_PLATFORM.md)
- [Migrating an existing app](docs/MIGRATION.md)
- [Changelog](CHANGELOG.md)
