# React Native catalog

An Expo app that shows every semantic token and a sample screen built only from tokens. It is the twin of
[`examples/ios`](../../../examples/ios) and [`packages/flutter/example`](../../flutter/example).

It uses the package source in `../src` directly (see `metro.config.js`), so it always reflects the current tokens.

```sh
cd packages/react-native/example
npm ci
npm run ios        # or: npm run android, npm start (then scan the QR code with Expo Go)
```

| Tab | Shows |
| --- | --- |
| Sample | A realistic screen built only from tokens |
| Colors | Every semantic color: active swatch plus light and dark values |
| Type | Every typography token with its specs (try the device text size) |
| Layout | Spacing, radius, elevation and size, drawn to scale |

Header buttons: **brand colors** (applies an example palette through `DSThemeProvider colors={…}`) and
**color scheme** (System → Light → Dark).

Open it in a given state with a link (used by `scripts/screenshots-react-native.sh`):
`exp://127.0.0.1:8081/--/?tab=colors&scheme=dark&brand=1`.

If Expo Go shows "network connection was lost" on a simulator, start with `npx expo start --localhost`.

```sh
npm run typecheck && npm test   # what CI runs, plus `npm run bundle` (Metro build for iOS + Android)
```
