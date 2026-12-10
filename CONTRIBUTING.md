# Contributing

Thanks for helping! This repo is the single source of truth for the tokens; platform code is mostly generated.

## How it works

```
tokens/                     ← edit these (W3C DTCG JSON)
  core/                     ← primitives: palette, scales (INTERNAL; all brand values live here)
  semantic/                 ← public API: color.text.primary, spacing.md, typography.body.md …
  themes/light|dark/        ← per-theme overrides of semantic colors
build/                      ← Style Dictionary 5 build (Node ESM)
  build.mjs                 ← loops themes × platforms
  platforms/<platform>.mjs  ← one self-contained module per target, registered in index.mjs
Package.swift               ← SwiftPM manifest (must stay at the repo root)
packages/ios/               ← DesignTokens, DesignSystemSwiftUI, DesignSystemUIKit (+ Generated/)
packages/flutter/           ← Dart package design_system (lib/src/tokens is generated)
docs/TOKENS.md              ← generated token reference
```

Rules enforced by the build:
- Semantic and theme tokens must **reference** core tokens (`{core.color.blue.600}`), never literal values.
- Themes may only **override** semantic tokens, never add or remove them.
- Generated files (`DO NOT EDIT` header) are committed so consumers never need Node.

## Setup

Node 22, Xcode 16+ (Swift 6), Flutter 3.47.4 (the version CI uses).

```sh
npm install
npm run build     # tokens → Swift, Dart, docs/TOKENS.md
npm run check     # rebuild; fails if generated files differ from git (CI runs this)
swift build && swift test
cd packages/flutter && flutter pub get && flutter analyze && flutter test
```

`npm run clean` deletes all generated sources — run `npm run build` afterwards or Swift/Flutter won't compile.

## Changing tokens

1. Edit `tokens/**/*.json` only (never files under `Generated/` or `lib/src/tokens/`).
2. `npm run build` and run the platform tests (contrast tests guard WCAG AA).
3. Commit tokens **and** generated files together; add a CHANGELOG entry under *Unreleased*.

Naming in code: the token path minus its category, camelCased, inside `DS<Category>`:
`spacing.stack.md` → `DSSpacing.stackMd`, `color.action.primary.pressed` → `actionPrimaryPressed`.

## Adding a platform

One new file in `build/platforms/` + one package folder. See [docs/ADDING_A_PLATFORM.md](docs/ADDING_A_PLATFORM.md).

## Releasing (maintainers)

| Change | Bump |
| --- | --- |
| Rename/remove a semantic token, change a type, raise min OS | MAJOR |
| Add a token, category, theme or helper | MINOR |
| Tweak a value, fix generator output without API change | PATCH |

```sh
npm run version:set -- 1.2.0              # package.json + packages/flutter/pubspec.yaml
# move CHANGELOG "Unreleased" to [1.2.0], commit
git tag v1.2.0 && git push --follow-tags  # CI verifies versions and creates the GitHub release
```

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/) (`feat(tokens): …`, `fix(swift): …`).
