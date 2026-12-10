import { FlatList, View } from 'react-native';

import {
  DSBorderWidth,
  DSColorNames,
  DSColors,
  DSRadius,
  DSSize,
  DSSpacing,
  DSText,
  useDSColors,
  useDSTheme,
} from '@sokpichdev/design-system-react-native';

/** Every semantic color: the active swatch (incl. brand overrides) plus the built-in light and dark values. */
export function ColorsScreen() {
  const colors = useDSColors();
  return (
    <FlatList
      data={DSColorNames}
      keyExtractor={(name) => name}
      contentContainerStyle={{ paddingHorizontal: DSSpacing.screen, paddingVertical: DSSpacing.md }}
      ListHeaderComponent={<Header />}
      renderItem={({ item: name }) => (
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: DSSpacing.inlineMd, paddingVertical: DSSpacing.xs }}>
          <View
            style={{
              width: DSSize.iconMd,
              height: DSSize.iconMd,
              borderRadius: DSRadius.full,
              backgroundColor: colors[name],
              borderWidth: DSBorderWidth.hairline,
              borderColor: colors.borderDefault,
            }}
          />
          <DSText variant="bodySm" numberOfLines={1} style={{ flex: 1 }}>
            {name}
          </DSText>
          <Swatch hex={DSColors.light[name]} />
          <Swatch hex={DSColors.dark[name]} />
        </View>
      )}
    />
  );
}

function Header() {
  const { scheme } = useDSTheme();
  return (
    <View style={{ flexDirection: 'row', gap: DSSpacing.inlineMd, marginBottom: DSSpacing.xs }}>
      <DSText variant="caption" color="textTertiary" style={{ flex: 1 }}>
        Active: {scheme}
      </DSText>
      {['Light', 'Dark'].map((t) => (
        <DSText key={t} variant="caption" color="textTertiary" style={{ width: SWATCH_WIDTH, textAlign: 'center' }}>
          {t}
        </DSText>
      ))}
    </View>
  );
}

const SWATCH_WIDTH = 84;

/** Relative luminance (WCAG) so the hex label stays readable on any swatch. */
const luminance = (hex: string) => {
  const ch = (i: number) => {
    const v = parseInt(hex.slice(i, i + 2), 16) / 255;
    return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4;
  };
  return 0.2126 * ch(1) + 0.7152 * ch(3) + 0.0722 * ch(5);
};

function Swatch({ hex }: { hex: string }) {
  const colors = useDSColors();
  const translucent = hex.length === 9 && parseInt(hex.slice(7), 16) < 128;
  const onLight = translucent || luminance(hex) > 0.4;
  return (
    <View
      style={{
        width: SWATCH_WIDTH,
        height: DSSize.buttonHeightSm,
        alignItems: 'center',
        justifyContent: 'center',
        borderRadius: DSRadius.sm,
        backgroundColor: hex,
        borderWidth: DSBorderWidth.hairline,
        borderColor: colors.borderDefault,
      }}
    >
      {/* Fixed label colors: the swatch shows BOTH themes, so the active theme's text colors wouldn't fit. */}
      <DSText variant="caption" style={{ fontSize: 10, fontVariant: ['tabular-nums'], color: onLight ? DSColors.light.textPrimary : DSColors.dark.textPrimary }}>
        {hex}
      </DSText>
    </View>
  );
}
