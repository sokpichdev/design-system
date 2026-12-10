# @sokpichdev/design-system-react-native

Design tokens for React Native: colors (light/dark), spacing, sizes, radius, typography, elevation and motion.
Same token names and values as the SwiftUI, UIKit and Flutter packages in
[sokpichdev/design-system](https://github.com/sokpichdev/design-system).

## Install

```sh
npm install https://github.com/sokpichdev/design-system/releases/download/v1.2.0/design-system-react-native.tgz
```

Requires React Native 0.72+ and React 18+. Pure JS/TS, so no `pod install` and no native rebuild.

## Use

```tsx
import { DSRadius, DSSpacing, DSText, useDSColors } from '@sokpichdev/design-system-react-native';

function Card() {
  const colors = useDSColors(); // light/dark aware
  return (
    <View style={{ padding: DSSpacing.md, borderRadius: DSRadius.card, backgroundColor: colors.bgSecondary }}>
      <DSText variant="titleLg">Welcome back</DSText>
    </View>
  );
}
```

Brand colors / forcing a scheme (optional):

```tsx
<DSThemeProvider colors={{ light: { actionPrimaryDefault: '#7C3AED' } }} colorScheme="system">
  <App />
</DSThemeProvider>
```

Full docs: [README › React Native](https://github.com/sokpichdev/design-system#react-native) ·
token list: [docs/TOKENS.md](https://github.com/sokpichdev/design-system/blob/main/docs/TOKENS.md).

## Develop

`src/tokens/` is generated. Change `tokens/**/*.json` at the repo root and run `npm run build` there.

```sh
npm ci && npm run typecheck && npm test
```
