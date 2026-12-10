import type { ReactNode } from 'react';
import { ScrollView, View } from 'react-native';

import {
  DSBorderWidth,
  DSElevation,
  DSRadius,
  DSSize,
  DSSpacing,
  DSText,
  useDSColors,
  type DSElevationName,
  type DSRadiusName,
  type DSSizeName,
  type DSSpacingName,
} from '@sokpichdev/design-system-react-native';

const keys = <T extends object>(o: T) => Object.keys(o) as (keyof T)[];
const LABEL_WIDTH = 120;
const TILE = 64;

/** Spacing, radius, elevation and size tokens, drawn to scale. */
export function LayoutScreen() {
  const colors = useDSColors();
  return (
    <ScrollView contentContainerStyle={{ paddingHorizontal: DSSpacing.screen, paddingVertical: DSSpacing.md }}>
      <Section title="Spacing">
        {keys(DSSpacing).map((name: DSSpacingName) => (
          <Row key={name} label={`${name} · ${DSSpacing[name]}`}>
            <View style={{ width: Math.max(1, DSSpacing[name]), height: DSSize.iconSm, borderRadius: DSRadius.xs, backgroundColor: colors.actionPrimaryDefault }} />
          </Row>
        ))}
      </Section>

      <Section title="Radius">
        <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: DSSpacing.md }}>
          {keys(DSRadius).map((name: DSRadiusName) => (
            <View key={name} style={{ alignItems: 'center', gap: DSSpacing.xs }}>
              <View
                style={{
                  width: TILE,
                  height: TILE,
                  borderRadius: Math.min(DSRadius[name], TILE / 2),
                  backgroundColor: colors.bgTertiary,
                  borderWidth: DSBorderWidth.regular,
                  borderColor: colors.borderStrong,
                }}
              />
              <DSText variant="caption" color="textSecondary">
                {name}
              </DSText>
            </View>
          ))}
        </View>
      </Section>

      <Section title="Elevation">
        <View style={{ flexDirection: 'row', gap: DSSpacing.sm }}>
          {keys(DSElevation).map((name: DSElevationName) => (
            <View key={name} style={{ flex: 1, alignItems: 'center', gap: DSSpacing.xs }}>
              <View style={[{ alignSelf: 'stretch', height: TILE, borderRadius: DSRadius.card, backgroundColor: colors.bgPrimary }, DSElevation[name]]} />
              <DSText variant="caption" color="textSecondary">
                {name}
              </DSText>
            </View>
          ))}
        </View>
      </Section>

      <Section title="Size">
        {keys(DSSize).map((name: DSSizeName) => (
          <Row key={name} label={`${name} · ${DSSize[name]}`}>
            <View
              style={{
                width: DSSize[name],
                height: DSSize[name],
                borderRadius: DSRadius.sm,
                borderWidth: DSBorderWidth.regular,
                borderColor: colors.borderStrong,
                backgroundColor: colors.bgTertiary,
              }}
            />
          </Row>
        ))}
      </Section>
    </ScrollView>
  );
}

function Section({ title, children }: { title: string; children: ReactNode }) {
  return (
    <View style={{ marginBottom: DSSpacing.section, gap: DSSpacing.stackMd }}>
      <DSText variant="titleSm">{title}</DSText>
      <View style={{ gap: DSSpacing.xs }}>{children}</View>
    </View>
  );
}

function Row({ label, children }: { label: string; children: ReactNode }) {
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center' }}>
      <DSText variant="caption" color="textSecondary" style={{ width: LABEL_WIDTH }}>
        {label}
      </DSText>
      {children}
    </View>
  );
}
