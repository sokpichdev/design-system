import { ScrollView, View } from 'react-native';

import { DSSpacing, DSText, DSTypography, type DSTypographyName } from '@sokpichdev/design-system-react-native';

/** Every typography token with its specs. Change the device text size to see them scale. */
export function TypographyScreen() {
  return (
    <ScrollView contentContainerStyle={{ paddingHorizontal: DSSpacing.screen, paddingVertical: DSSpacing.md }}>
      {(Object.keys(DSTypography) as DSTypographyName[]).map((name) => {
        const s = DSTypography[name];
        return (
          <View key={name} style={{ marginBottom: DSSpacing.lg, gap: DSSpacing.xs }}>
            <DSText variant={name}>The quick brown fox</DSText>
            <DSText variant="caption" color="textTertiary">
              {name} · {s.fontSize}/{s.lineHeight} · w{s.fontWeight}
            </DSText>
          </View>
        );
      })}
    </ScrollView>
  );
}
