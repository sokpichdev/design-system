# design-system

[![CI](https://github.com/sokpichdev/design-system/actions/workflows/ci.yml/badge.svg)](https://github.com/sokpichdev/design-system/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![iOS 15+](https://img.shields.io/badge/iOS-15%2B-black)
![Flutter 3.32+](https://img.shields.io/badge/Flutter-3.32%2B-02569B)
![React Native 0.72+](https://img.shields.io/badge/React%20Native-0.72%2B-61DAFB)

Design tokens for mobile apps — **colors, spacing, sizes, radius, typography, elevation, motion** — for
**SwiftUI**, **UIKit**, **Flutter** and **React Native**, generated from one shared source so every platform looks the same.

- 🎨 Semantic names (`textPrimary`, `spacing.md`, `bodyMd`) instead of magic numbers
- 🌗 Light & dark mode built in — colors switch automatically
- 🔠 Dynamic Type on iOS, Material 3 theme on Flutter, system font scaling on React Native
- ♿ Default palette meets WCAG AA contrast (checked by tests)
- 📦 Plain Swift Package / Dart package / npm tarball — no build step needed to use it

> **Note:** the default palette is a neutral starting point (blue primary, gray neutrals, system font).
> Token *names* are the stable API; brand values may be refined in patch releases.

<p align="center">
  <img src="docs/images/ios-sample-light.png" width="200" alt="iOS sample screen, light">
  <img src="docs/images/ios-sample-dark.png" width="200" alt="iOS sample screen, dark">
  <img src="docs/images/ios-colors.png" width="200" alt="Color tokens, light and dark values">
  <img src="docs/images/flutter-sample-light.png" width="200" alt="Flutter sample screen">
</p>
<p align="center"><sub>Same tokens, same screen: SwiftUI light · SwiftUI dark · color catalog · Flutter. See <a href="#examples">Examples</a>.</sub></p>

**Contents:** [Why use it](#why-use-it) · [AI-assisted development](#built-for-ai-assisted-development) ·
[Install](#install) · [SwiftUI](#swiftui) · [UIKit](#uikit) · [Flutter](#flutter) · [React Native](#react-native) · [Examples](#examples) ·
[Available tokens](#available-tokens) · [Dark mode](#dark-mode) · [Fonts](#custom-fonts) · [Versioning](#versioning) · [FAQ](#faq)

---

## Why use it

Most mobile codebases end up with `Color(hex: "#2563EB")` in one file, `.blue` in another, `padding(15)` here
and `padding(16)` there, and a dark mode that half works. This repo replaces those values with **one named
vocabulary** that every screen, every platform and every teammate shares.

| Without a design system | With this package |
| --- | --- |
| Hex codes and magic numbers copied between screens | `Color.ds.textPrimary`, `.dsPadding(.md)`, `DSTypography.bodyMd` |
| Dark mode needs a second set of colors per screen | Every color is light/dark aware; nothing to wire up |
| iOS and Android/Flutter drift apart | The same token names and values on every platform, built from one source |
| "Is this gray `#6B7280` or `#6B7281`?" in code review | Reviewers check *meaning* (`textSecondary`), not values |
| Rebranding means search-and-replace across apps | Change `tokens/core`, release, bump the version: every app updates |
| Accessibility is checked by hand, if at all | Text styles scale with Dynamic Type; the palette's contrast is tested in CI |

**What it helps you with, concretely:**
- **Build screens faster.** Pick from a short menu (`sm` `md` `lg`, `bodyMd`, `actionPrimaryDefault`) instead of deciding values each time.
- **Stay consistent without policing.** Spacing, radius and type follow one scale, so screens line up even when built by different people.
- **Ship dark mode and Dynamic Type for free.** Both come from the tokens, not from per-screen work.
- **Adopt it gradually.** It changes nothing until you use a token, so you can migrate one screen at a time ([guide](docs/MIGRATION.md)).
- **Upgrade safely.** One SemVer version for all platforms; renames only happen in major releases, listed in the [changelog](CHANGELOG.md).

## Built for AI-assisted development

Coding agents (Claude Code, Cursor, Copilot, Codex …) write a lot of mobile UI now, and they make the same
mistakes humans do, only faster: invented hex colors, one-off paddings, fonts that ignore Dynamic Type, dark
mode forgotten. A token package gives the agent **guardrails it can't easily drift out of**:

- **A small, named vocabulary.** "Use `Color.ds.feedbackError` and `.dsPadding(.md)`" is a far easier instruction
  to follow than "match the brand red and our spacing". The agent picks from a list instead of guessing values.
- **The compiler catches made-up tokens.** Tokens are typed constants, so a token the agent invents
  (`Color.ds.errorRed`) fails to build, and the agent sees the error and fixes it. A wrong hex string would compile
  and slip through to review.
- **One prompt, every platform.** Names are identical in SwiftUI, UIKit and Flutter, so the same instruction
  ("title uses `titleLg`, padding `md`, background `bgSecondary`") produces matching screens in each codebase.
- **Machine-readable reference.** [docs/TOKENS.md](docs/TOKENS.md) (generated, always current) and the
  DTCG JSON in [`tokens/`](tokens) let an agent look up exactly what exists instead of hallucinating it.
- **Mechanical review.** "No literal colors, sizes or fonts in UI code" is a rule you can grep or lint for,
  so agent output can be checked automatically before a human reads it.
- **Design changes don't need a re-prompt.** When the palette or scale changes, you bump the package version.
  The code the agent wrote keeps referring to the same names and picks up the new values.

**Get started:** copy the ready-made rules from [docs/AI_AGENTS.md](docs/AI_AGENTS.md) into your app repo's
`AGENTS.md` / `CLAUDE.md` / `.cursor/rules`, so every agent session follows the design system by default.

---

## Install

### iOS (Swift Package Manager)

**Xcode:** *File ▸ Add Package Dependencies…* → paste
`https://github.com/sokpichdev/design-system` → *Up to Next Major Version* from `1.0.0` (Xcode's default) →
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
    .package(url: "https://github.com/sokpichdev/design-system.git", from: "1.0.0"),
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
      ref: v1.0.0   # always pin a tag
```

Then `flutter pub get`. Requires Flutter 3.32+ / Dart 3.8+.

### React Native

Each release attaches a ready-built package to its [GitHub release](https://github.com/sokpichdev/design-system/releases).
Install it by URL (works with npm, yarn and pnpm; Expo too):

```sh
npm install https://github.com/sokpichdev/design-system/releases/download/v1.2.0/design-system-react-native.tgz
```

The version is in the URL, so upgrading = changing the tag. Requires React Native 0.72+ / React 18+.
No native code, so no `pod install` or rebuild.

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

## React Native

```tsx
import { View, Pressable } from 'react-native';
import { DSRadius, DSSize, DSSpacing, DSText, useDSColors } from '@sokpichdev/design-system-react-native';

export function WelcomeCard() {
  const colors = useDSColors(); // follows light/dark automatically
  return (
    <View style={{ padding: DSSpacing.md, gap: DSSpacing.stackMd, borderRadius: DSRadius.card, backgroundColor: colors.bgSecondary }}>
      <DSText variant="titleLg">Welcome back</DSText>
      <DSText variant="bodyMd" color="textSecondary">Here's what's new today.</DSText>

      <Pressable
        style={({ pressed }) => ({
          minHeight: DSSize.buttonHeightMd,
          borderRadius: DSRadius.control,
          alignItems: 'center',
          justifyContent: 'center',
          backgroundColor: pressed ? colors.actionPrimaryPressed : colors.actionPrimaryDefault,
        })}
      >
        <DSText variant="label" color="textOnAction">Continue</DSText>
      </Pressable>
    </View>
  );
}
```

| API | Example |
| --- | --- |
| Colors | `useDSColors().textPrimary` (hook, light/dark aware) · `DSColors.light.textPrimary` (raw) |
| Text | `<DSText variant="bodyMd" color="textSecondary">` or `style={[DSTypography.bodyMd, { color }]}` |
| Spacing / sizes | `DSSpacing.md`, `DSSize.iconMd`, `DSRadius.card`, `DSBorderWidth.regular` (numbers, dp) |
| Shadows | `style={DSElevation.sm}` (iOS `shadow*` + Android `elevation`) |
| Durations | `DSDuration.normal` (ms, for `Animated` / Reanimated) |
| Theme | `<DSThemeProvider>` (optional): brand colors, force light/dark · `useDSTheme().scheme` |

`DSThemeProvider` is optional. Without it, `useDSColors()` follows the device's light/dark setting.

---

## Examples

| Example | What it shows | Run it |
| --- | --- | --- |
| [**iOS catalog**](examples/ios) | Every token (colors light/dark, typography, spacing, radius, elevation), a sample screen in **SwiftUI** and the same screen in **UIKit**, a light/dark switch and a Dynamic Type preview | Open `examples/ios/DesignSystemCatalog.xcodeproj` ▸ Run |
| [**Flutter catalog**](packages/flutter/example) | The same catalog and sample screen in Flutter, with theme-mode and text-scale switches | `cd packages/flutter/example && flutter run` |
| [**React Native catalog**](packages/react-native/example) | The same catalog and sample screen in React Native (Expo), with a light/dark switch and a **brand colors** toggle that shows `DSThemeProvider` overrides | `cd packages/react-native/example && npm ci && npm run ios` |

All three use the package straight from this repo, so they always show the current tokens. The sample screens
contain **no literal colors, sizes or fonts**. They're a good template for your own screens, and a good
reference to point an AI agent at.

<p align="center">
  <img src="docs/images/ios-typography.png" width="200" alt="Typography catalog">
  <img src="docs/images/ios-uikit-dark.png" width="200" alt="UIKit sample screen, dark">
  <img src="docs/images/rn-sample-brand.png" width="200" alt="React Native sample screen with brand colors">
  <img src="docs/images/rn-colors.png" width="200" alt="React Native color catalog">
</p>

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
- **React Native** — `useDSColors()` follows the device setting. Force one with
  `<DSThemeProvider colorScheme="dark">`.

Need the raw values of one theme (e.g. for a widget or a chart)? `DSColorTheme.dark.bgPrimary` (Swift) or
`DSColors.dark.bgPrimary` (Flutter, React Native).

## Using your own colors

The built-in palette is only a default. You can replace any or all of the colors with your brand's without
forking the repo. Token **names** stay the same, so your screens don't change; only the values do.

**SwiftUI / UIKit**: call `configure` once at launch, before any UI is created. Use `with(...)` to change
just the colors you need; anything you leave out keeps the default value:

```swift
import DesignSystemSwiftUI // or DesignSystemUIKit

@main
struct MyApp: App {
    init() {
        DSColorTheme.configure(
            light: .light.with(
                actionPrimaryDefault: DSRGBA(0x7C3AEDFF), // 0xRRGGBBAA
                actionPrimaryPressed: DSRGBA(0x6D28D9FF),
                textLink: DSRGBA(0x7C3AEDFF)
            ),
            dark: .dark.with(
                actionPrimaryDefault: DSRGBA(0xA78BFAFF),
                actionPrimaryPressed: DSRGBA(0x8B5CF6FF),
                textLink: DSRGBA(0xC4B5FDFF)
            )
        )
    }
    var body: some Scene { WindowGroup { ContentView() } }
}
```

After this, `Color.ds.*` and `UIColor.ds.*` return your colors everywhere (the call covers both SwiftUI and
UIKit). For a completely different palette, build a theme with `DSColorTheme(name:bgPrimary:…)`. To read the
active values, use `DSColorTheme.configuredLight` / `configuredDark`.

**Flutter**: copy a default set with `copyWith` and build the theme from it:

```dart
final light = DSColors.light.copyWith(
  actionPrimaryDefault: const Color(0xFF7C3AED),
  actionPrimaryPressed: const Color(0xFF6D28D9),
);
final dark = DSColors.dark.copyWith(actionPrimaryDefault: const Color(0xFFA78BFA));

MaterialApp(
  theme: DSTheme.fromColors(light, Brightness.light),
  darkTheme: DSTheme.fromColors(dark, Brightness.dark),
);
```

`context.dsColors.*` and the stock Material widgets (via `ColorScheme`) then use your colors.

**React Native**: wrap the app in `DSThemeProvider` and pass only the colors you change:

```tsx
import { DSThemeProvider, type DSColorOverrides } from '@sokpichdev/design-system-react-native';

const brand: DSColorOverrides = {
  light: { actionPrimaryDefault: '#7C3AED', actionPrimaryPressed: '#6D28D9' },
  dark: { actionPrimaryDefault: '#A78BFA' },
};

export default function App() {
  return (
    <DSThemeProvider colors={brand}>
      <RootNavigator />
    </DSThemeProvider>
  );
}
```

`useDSColors()` and `DSText` then use your colors. Outside React (e.g. a React Navigation theme), use
`resolveDSColors('dark', brand)`.

> The default palette is tested for WCAG AA contrast. Your own colors are not, so check that text stays
> readable on your new backgrounds (e.g. `textOnAction` on `actionPrimaryDefault`).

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
| **Patch** `1.0.x` | Values tweaked (a color, a size). No code changes. |
| **Minor** `1.x.0` | New tokens or helpers. No code changes. |
| **Major** `x.0.0` | Tokens renamed or removed. See [CHANGELOG.md](CHANGELOG.md) for the migration. |

Pin a tag (`from: "1.0.0"` in SwiftPM, `ref: v1.0.0` in Flutter, `/download/v1.2.0/` in the React Native URL)
and upgrade deliberately.

## FAQ

**Can I adopt this gradually in an existing app?** Yes — it doesn't touch anything until you use a token.
See [docs/MIGRATION.md](docs/MIGRATION.md) for a screen-by-screen approach.

**A value I need doesn't exist.** Open an issue describing the use case. Please avoid reaching into `DSCore`.

**Can I use my own brand colors?** Yes. Override any color at app launch, with no fork needed. See
[Using your own colors](#using-your-own-colors). To change the default palette for *every* app, change
`tokens/core/` instead (see [CONTRIBUTING.md](CONTRIBUTING.md)).

**Native Android (Compose / XML)?** Planned; the build is designed for it
([docs/ADDING_A_PLATFORM.md](docs/ADDING_A_PLATFORM.md)). Contributions welcome.

## Contributing

Bug reports, token requests and PRs are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
