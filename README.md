# design-system

[![CI](https://github.com/sokpichdev/design-system/actions/workflows/ci.yml/badge.svg)](https://github.com/sokpichdev/design-system/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![iOS 15+](https://img.shields.io/badge/iOS-15%2B-black)
![Flutter 3.32+](https://img.shields.io/badge/Flutter-3.32%2B-02569B)

Design tokens for mobile apps — **colors, spacing, sizes, radius, typography, elevation, motion** — for
**SwiftUI**, **UIKit** and **Flutter**, generated from one shared source so every platform looks the same.

- 🎨 Semantic names (`textPrimary`, `spacing.md`, `bodyMd`) instead of magic numbers
- 🌗 Light & dark mode built in — colors switch automatically
- 🔠 Dynamic Type on iOS, Material 3 theme on Flutter
- ♿ Default palette meets WCAG AA contrast (checked by tests)
- 📦 Plain Swift Package / Dart package — no Node or build step needed to use it

> **Status:** `0.x` — the default palette is a neutral placeholder (blue primary, gray neutrals, system font).
> Token *names* are the stable part; values may still change in minor releases until `1.0`.

**Contents:** [Install](#install) · [SwiftUI](#swiftui) · [UIKit](#uikit) · [Flutter](#flutter) ·
[Available tokens](#available-tokens) · [Dark mode](#dark-mode) · [Fonts](#custom-fonts) · [Versioning](#versioning) · [FAQ](#faq)

---

## Install

### iOS (Swift Package Manager)

**Xcode:** *File ▸ Add Package Dependencies…* → paste
`https://github.com/sokpichdev/design-system` → *Up to Next Major Version* from `0.1.0` →
add **one** of the libraries to your app target:

| Library | Use when |
| --- | --- |
| `DesignSystemSwiftUI` | Your UI is SwiftUI |
| `DesignSystemUIKit` | Your UI is UIKit |
| `DesignTokens` | You only need raw values (no UI framework) |

Both UI libraries can be added side by side in mixed apps; each one re-exports `DesignTokens`.

**Package.swift:**

```swift
dependencies: [
    .package(url: "https://github.com/sokpichdev/design-system.git", from: "0.1.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "DesignSystemSwiftUI", package: "design-system"),
    ]),
]
```

Requires iOS 15+, Xcode 16+ (Swift 6 toolchain).

### Flutter

```yaml
# pubspec.yaml
dependencies:
  design_system:
    git:
      url: https://github.com/sokpichdev/design-system.git
      path: packages/flutter
      ref: v0.1.0   # always pin a tag
```

Then `flutter pub get`. Requires Flutter 3.32+ / Dart 3.8+.

---

## SwiftUI

```swift
import SwiftUI
import DesignSystemSwiftUI

struct WelcomeCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.stackMd.value) {
            Text("Welcome back")
                .dsTextStyle(.titleLg)                    // font + Dynamic Type + line height
                .foregroundStyle(Color.ds.textPrimary)    // light/dark automatically
            Text("Here's what's new today.")
                .dsTextStyle(.bodyMd)
                .foregroundStyle(Color.ds.textSecondary)

            Button("Continue") {}
                .dsTextStyle(.label)
                .foregroundStyle(Color.ds.textOnAction)
                .frame(maxWidth: .infinity, minHeight: DSSize.buttonHeightMd.value)
                .background(Color.ds.actionPrimaryDefault)
                .dsCornerRadius(.control)
        }
        .dsPadding(.md)
        .background(Color.ds.bgSecondary)
        .dsCornerRadius(.card)
        .dsShadow(.sm)
        .dsPadding(.horizontal, .screen)
    }
}
```

| API | Example |
| --- | --- |
| Colors | `Color.ds.textPrimary`, `Color.ds.feedbackError` |
| Text style | `.dsTextStyle(.bodyMd)` — scales with Dynamic Type |
| Font only | `Font.ds(.label)` (fixed size; prefer `.dsTextStyle`) |
| Padding | `.dsPadding(.md)`, `.dsPadding(.horizontal, .screen)` |
| Corner radius | `.dsCornerRadius(.card)` (continuous corners) |
| Shadow | `.dsShadow(.md)` |
| Touch target | `.dsMinTouchTarget()` (≥ 44 pt) |
| Insets | `EdgeInsets(ds: .md)`, `EdgeInsets(dsVertical: .sm, horizontal: .screen)` |
| Animation | `withAnimation(.ds(.normal)) { … }` |
| Raw number | `DSSpacing.md.value` → `16` |

## UIKit

```swift
import UIKit
import DesignSystemUIKit

let title = UILabel()
title.text = "Welcome back"
title.dsApply(.titleLg)                    // UIFontMetrics → Dynamic Type, auto-updates
title.textColor = UIColor.ds.textPrimary   // resolves per trait collection (light/dark)
title.numberOfLines = 0

let stack = UIStackView(arrangedSubviews: [title])
stack.axis = .vertical
stack.spacing = .ds(.stackMd)
stack.directionalLayoutMargins = NSDirectionalEdgeInsets(ds: .md)
stack.isLayoutMarginsRelativeArrangement = true

let card = UIView()
card.backgroundColor = UIColor.ds.bgSecondary
card.dsCornerRadius(.card)
card.dsShadow(.sm)

var config = UIButton.Configuration.filled()
config.title = "Continue"
config.baseBackgroundColor = UIColor.ds.actionPrimaryDefault
config.baseForegroundColor = UIColor.ds.textOnAction
config.dsTitleStyle(.label)
```

| API | Example |
| --- | --- |
| Colors | `UIColor.ds.textPrimary` (dynamic) |
| Fonts | `UIFont.ds(.bodyMd)` (scaled), `label.dsApply(.bodyMd)` |
| Attributed text | `DSTypography.bodyMd.attributes(color: .ds.textPrimary)` — includes line height & kerning |
| Constants | `.ds(.md)` (spacing), `.dsSize(.iconMd)`, `.dsRadius(.card)` — all `CGFloat` |
| Insets | `UIEdgeInsets(ds: .md)`, `NSDirectionalEdgeInsets(dsVertical: .sm, horizontal: .screen)` |
| Layers | `view.dsCornerRadius(.card)`, `view.dsShadow(.md)` |

## Flutter

```dart
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

void main() => runApp(MaterialApp(
      theme: DSTheme.light(),
      darkTheme: DSTheme.dark(),   // follows the system setting
      home: const HomePage(),
    ));

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors; // = Theme.of(context).extension<DSColors>()!
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(DSSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome back', style: DSTypography.titleLg.copyWith(color: colors.textPrimary)),
            const SizedBox(height: DSSpacing.stackMd),
            Text("Here's what's new today.", style: DSTypography.bodyMd.copyWith(color: colors.textSecondary)),
            const SizedBox(height: DSSpacing.section),
            FilledButton(onPressed: () {}, child: const Text('Continue')), // already themed
          ],
        ),
      ),
    );
  }
}
```

| API | Example |
| --- | --- |
| Theme | `DSTheme.light()`, `DSTheme.dark()` → `ThemeData` (ColorScheme, TextTheme, buttons, inputs, cards) |
| Colors | `context.dsColors.textPrimary` or `Theme.of(context).extension<DSColors>()!` |
| Text styles | `DSTypography.bodyMd` (`TextStyle`) |
| Spacing / sizes | `DSSpacing.md`, `DSSize.iconMd`, `DSRadius.card`, `DSBorderWidth.regular` (`double`) |
| Shadows | `DSElevation.sm` (`List<BoxShadow>`) |
| Durations | `DSDuration.normal` (`Duration`) |
| Already have a theme? | `myTheme.copyWith(extensions: [DSColors.light])` |

A runnable demo lives in [`packages/flutter/example`](packages/flutter/example).

---

## Available tokens

Full list with values: **[docs/TOKENS.md](docs/TOKENS.md)** (generated, always up to date). Overview:

| Group | Tokens |
| --- | --- |
| Colors – background | `bgPrimary` `bgSecondary` `bgTertiary` `bgInverse` `bgOverlay` |
| Colors – text | `textPrimary` `textSecondary` `textTertiary` `textDisabled` `textInverse` `textOnAction` `textLink` |
| Colors – border | `borderSubtle` `borderDefault` `borderStrong` `borderFocus` |
| Colors – action | `action{Primary,Secondary,Danger}{Default,Pressed,Disabled}` |
| Colors – feedback | `feedbackSuccess` `feedbackWarning` `feedbackError` `feedbackInfo` |
| Spacing | `none` 0 · `xxs` 2 · `xs` 4 · `sm` 8 · `md` 16 · `lg` 24 · `xl` 32 · `xxl` 48 · `xxxl` 64 · `screen` 16 · `section` 32 · `stackSm/Md/Lg` 8/12/16 · `inlineSm/Md/Lg` 4/8/12 |
| Size | `iconSm/Md/Lg` 16/24/32 · `touchTargetMin` 44 · `buttonHeightSm/Md/Lg` 32/44/52 |
| Radius | `none` `xs` `sm` `md` `lg` `xl` `full` · `control` 8 · `card` 12 · `sheet` 16 |
| Typography | `display` `titleLg` `titleMd` `titleSm` `bodyLg` `bodyMd` `bodySm` `label` `caption` |
| Other | `DSBorderWidth` · `DSOpacity` (`disabled` `pressed` `hover`) · `DSElevation` (`none` `sm` `md` `lg`) · `DSDuration` (`instant` `fast` `normal` `slow`) |

Names are identical on every platform. Use **semantic** tokens only — `DSCore` holds the raw palette and
scales used internally and may change without notice.

## Dark mode

Nothing to configure:
- **SwiftUI / UIKit** — `Color.ds.*` / `UIColor.ds.*` are dynamic and follow the system or any
  `.preferredColorScheme` / `overrideUserInterfaceStyle` you set.
- **Flutter** — pass both `theme: DSTheme.light()` and `darkTheme: DSTheme.dark()`; `context.dsColors`
  returns the active set. Force one with `themeMode: ThemeMode.dark`.

Need the raw values of one theme (e.g. for a widget or a chart)? `DSColorTheme.dark.bgPrimary` (Swift) or
`DSColors.dark.bgPrimary` (Flutter).

## Custom fonts

Out of the box everything uses the **system font** (SF Pro on iOS, Roboto on Android) with the sizes,
weights and line heights from the tokens. Brand fonts can be added later without any code change in your
app — on iOS just call this once at launch:

```swift
DSFonts.registerBundledFonts() // no-op while the system font is used
```

## Versioning

One version number covers every platform. Releases follow [SemVer](https://semver.org/):

| Release | What it means for you |
| --- | --- |
| **Patch** `0.1.x` | Values tweaked (a color, a size). No code changes. |
| **Minor** `0.x.0` | New tokens or helpers. No code changes. |
| **Major** `x.0.0` | Tokens renamed or removed. See [CHANGELOG.md](CHANGELOG.md) for the migration. |

Pin a tag (`from: "0.1.0"` in SwiftPM, `ref: v0.1.0` in Flutter) and upgrade deliberately.
Before `1.0`, treat minor releases as potentially visual-changing.

## FAQ

**Can I adopt this gradually in an existing app?** Yes — it doesn't touch anything until you use a token.
See [docs/MIGRATION.md](docs/MIGRATION.md) for a screen-by-screen approach.

**A value I need doesn't exist.** Open an issue describing the use case. Please avoid reaching into `DSCore`.

**Can I use my own brand colors?** Fork the repo and change the values in `tokens/core/` — all platforms
regenerate from them (see [CONTRIBUTING.md](CONTRIBUTING.md)). Built-in multi-brand support is planned.

**Android (Compose / XML) or React Native?** Planned; the build is designed for it
([docs/ADDING_A_PLATFORM.md](docs/ADDING_A_PLATFORM.md)). Contributions welcome.

## Contributing

Bug reports, token requests and PRs are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
