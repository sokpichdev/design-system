# Using the design system with AI coding agents

Agents follow written rules well, and the compiler checks the rest. Copy the block below into your
**app** repository, in whichever file your agent reads:

| Agent | File |
| --- | --- |
| Claude Code | `CLAUDE.md` |
| Codex, Amp and other `AGENTS.md`-aware tools | `AGENTS.md` |
| Cursor | `.cursor/rules/design-system.mdc` |
| GitHub Copilot | `.github/copilot-instructions.md` |

Delete the platform sections you don't use.

---

```markdown
## Design system (UI rules)

This app uses the design-system package (https://github.com/sokpichdev/design-system) for ALL visual values.
Token reference: https://github.com/sokpichdev/design-system/blob/main/docs/TOKENS.md

### Rules
- Never write literal colors (hex, RGB, `.blue`, `Colors.blue`), spacing/size numbers, corner radii, font sizes or
  font weights in UI code. Use a semantic token instead.
- Use only semantic tokens. Never use `DSCore` (internal primitives).
- If no token fits, do not invent one and do not hard-code a value. Use the closest existing token and leave a
  `// TODO(design-system): <what is missing>` comment, then mention it in your summary.
- Text must use a typography token so it scales with Dynamic Type / text scaling.
- Interactive elements must be at least `size.touchTarget.min` (44 pt).
- Colors adapt to dark mode automatically; never branch on light/dark yourself.
- Brand colors are set in ONE place at app launch (`DSColorTheme.configure(light:dark:)` on iOS,
  `DSTheme.fromColors(DSColors.light.copyWith(...), ...)` on Flutter, `<DSThemeProvider colors={...}>` on
  React Native). UI code still uses only `Color.ds.*` / `UIColor.ds.*` / `context.dsColors.*` / `useDSColors()`.
  Never hard-code a brand color in a screen.

### Choosing tokens
- Backgrounds: `bgPrimary` (screen), `bgSecondary` (cards, grouped), `bgTertiary` (nested), `bgOverlay` (scrims)
- Text: `textPrimary` (main), `textSecondary` (supporting), `textTertiary` (hints), `textDisabled`, `textOnAction` (on filled buttons), `textLink`
- Borders: `borderSubtle`, `borderDefault`, `borderStrong`, `borderFocus`
- Buttons: `action{Primary|Secondary|Danger}{Default|Pressed|Disabled}`
- Status: `feedbackSuccess`, `feedbackWarning`, `feedbackError`, `feedbackInfo`
- Spacing: `xxs` 2 · `xs` 4 · `sm` 8 · `md` 16 · `lg` 24 · `xl` 32 · `xxl` 48 · `xxxl` 64;
  screen edges `screen`; between sections `section`; vertical gaps `stackSm/Md/Lg`; horizontal gaps `inlineSm/Md/Lg`
- Radius: `control` (buttons, inputs), `card`, `sheet`, `full` (pills)
- Text styles: `display`, `titleLg`, `titleMd`, `titleSm`, `bodyLg`, `bodyMd` (default body), `bodySm`, `label` (buttons, form labels), `caption`
- Elevation: `sm` (cards), `md` (raised), `lg` (popovers)

### SwiftUI (import DesignSystemSwiftUI)
- Color: `Color.ds.textPrimary` · Text: `.dsTextStyle(.bodyMd)` · Padding: `.dsPadding(.md)`, `.dsPadding(.horizontal, .screen)`
- Radius: `.dsCornerRadius(.card)` · Shadow: `.dsShadow(.sm)` · Stack spacing: `VStack(spacing: DSSpacing.stackMd.value)`
- Animation: `withAnimation(.ds(.normal))`

### UIKit (import DesignSystemUIKit)
- Color: `UIColor.ds.textPrimary` · Text: `label.dsApply(.bodyMd)` · Spacing: `stack.spacing = .ds(.md)`
- Insets: `NSDirectionalEdgeInsets(ds: .md)` · Radius: `view.dsCornerRadius(.card)` · Shadow: `view.dsShadow(.sm)`

### Flutter (import 'package:design_system/design_system.dart')
- App: `MaterialApp(theme: DSTheme.light(), darkTheme: DSTheme.dark())`
- Color: `context.dsColors.textPrimary` · Text: `DSTypography.bodyMd.copyWith(color: ...)`
- Spacing: `EdgeInsets.all(DSSpacing.md)`, `SizedBox(height: DSSpacing.stackMd)` · Radius: `BorderRadius.circular(DSRadius.card)`
- Shadow: `boxShadow: DSElevation.sm`

### React Native (import from '@sokpichdev/design-system-react-native')
- Color: `const colors = useDSColors();` then `colors.textPrimary` (never `DSColors.light.*` in components; it ignores dark mode)
- Text: `<DSText variant="bodyMd" color="textSecondary">` or `style={[DSTypography.bodyMd, { color: colors.textPrimary }]}`
- Spacing: `padding: DSSpacing.md`, `gap: DSSpacing.stackMd` · Radius: `borderRadius: DSRadius.card`
- Shadow: `style={[styles.card, DSElevation.sm]}` · Animation: `duration: DSDuration.normal`

### Before finishing UI work
- Build the project; an unknown token name is a compile error, so fix it rather than replacing it with a literal.
- Search your diff for literal values (`#`, `Color(0x`, `Color(red:`, `.padding(<number>)`, `fontSize:`) and replace them with tokens.
```

---

## Making it stick

- **Point the agent at a reference screen.** `examples/ios/DesignSystemCatalog/SampleScreen.swift` and
  `packages/flutter/example/lib/screens/sample_screen.dart` use only tokens; "build it like SampleScreen"
  is an effective instruction.
- **Lint for literals** so violations fail CI no matter who (or what) wrote them:
  - iOS (SwiftLint `custom_rules`): forbid `Color\(red:`, `UIColor\(red:`, `#colorLiteral`, `\.padding\(\d`, `systemFont\(ofSize:` outside an allow-list.
  - Flutter: a CI grep for `Color\(0x`, `EdgeInsets\.all\(\d`, `fontSize:` in `lib/`, or a `custom_lint` rule.
  - React Native: ESLint `no-restricted-syntax` / a CI grep for `'#[0-9a-fA-F]{3,8}'`, `fontSize: \d`, `padding: \d` in `src/`.
- **Keep the version pinned** and upgrade deliberately; the agent's code keeps referring to the same names.
