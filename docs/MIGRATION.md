# Adopting the design system in an existing app

The goal is **gradual** adoption: the package can live next to your current styles, and every screen
you touch gets a little closer. No big-bang rewrite.

## 0. Add the dependency
- iOS: add the SwiftPM package, link `DesignSystemSwiftUI` and/or `DesignSystemUIKit` to the app target.
- Flutter: add the `git:` dependency (see README) pinned to a tag.

Nothing changes visually until you use a token.

## 1. Bridge your existing constants (no screen changes yet)
Point your current style constants at tokens so existing code picks them up immediately:

```swift
// Before: enum AppSpacing { static let medium: CGFloat = 15 }
enum AppSpacing {
    @available(*, deprecated, message: "Use DSSpacing.md")
    static let medium = DSSpacing.md.value
}
extension UIColor {
    @available(*, deprecated, renamed: "ds.textPrimary")
    static var appTitle: UIColor { .ds.textPrimary }
}
```
```dart
// Before: class AppColors { static const title = Color(0xFF222222); }
class AppColors {
  @Deprecated('Use context.dsColors.textPrimary')
  static const title = DSCore.colorNeutral900; // temporary bridge only
}
```
Deprecation warnings become your migration to-do list. Values that are "close but not equal" are design
decisions: agree with design whether to adopt the token value (usually yes) or add a semantic token.

## 2. Install the theme at the root
- Flutter: `MaterialApp(theme: DSTheme.light(), darkTheme: DSTheme.dark())`. If you already have a `ThemeData`,
  keep it and only add the extension: `existingTheme.copyWith(extensions: [DSColors.light])` — then
  `context.dsColors` works everywhere while stock widgets keep their old look.
- SwiftUI/UIKit: no root setup needed; colors are dynamic per trait collection / color scheme.
  Call `DSFonts.registerBundledFonts()` in `application(_:didFinishLaunching…)` once custom fonts exist.

## 3. Migrate screen by screen
Order that gives the most value with least risk:
1. **Colors** (enables correct dark mode): replace literals/asset colors with `Color.ds.*` / `UIColor.ds.*` / `context.dsColors.*`.
2. **Typography**: `.dsTextStyle(.bodyMd)` / `label.dsApply(.bodyMd)` / `DSTypography.bodyMd` (gets Dynamic Type for free on iOS).
3. **Spacing & radius**: `.dsPadding(.md)`, `.ds(.md)`, `DSSpacing.md`, `DSRadius.card`.
4. **Components**: build shared buttons/cards on top of tokens in your app (or later in this repo).

Rule of thumb for reviews: *new or touched code must not introduce raw values* for color, font, spacing, radius.

## 4. Enforce
- iOS: SwiftLint custom rules, e.g. forbid `Color(red:`, `UIColor(red:`, `.padding(<number>)`, `UIFont.systemFont(ofSize:` outside the design-system bridge files.
- Flutter: a `custom_lint` rule or a CI grep forbidding `Color(0x`, `EdgeInsets.all(<number>)`, `fontSize:` in `lib/` outside an allow-list.
- Track progress by counting remaining deprecation warnings / grep hits per release.

## 5. Delete the bridge
When the deprecated constants have no references, delete them. Upgrade the design-system dependency
regularly; MINOR/PATCH releases are safe, MAJOR releases list renamed tokens in CHANGELOG.md.

## FAQ
- **A value I need doesn't exist.** Ask design; if it's a real new meaning, add a *semantic* token (MINOR release).
  Don't reach into `DSCore` — it's internal and may change.
- **Different brand for one app?** Planned via `tokens/brands/<name>`; `DSSwiftUIColors(light:dark:)` / `DSTheme.fromColors` already accept any theme.
