# Bundled fonts

Put `.ttf` / `.otf` files here (PostScript names must follow `<Family>-<Weight>`, e.g. `Inter-SemiBold`).
Then set `core.font.family.*` in `tokens/core/typography.json` to the family name and run `npm run build`.
Apps call `DSFonts.registerBundledFonts()` once at launch.

Empty = the platform system font is used.
