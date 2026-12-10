import { Pressable } from 'react-native';

import { DSRadius, DSSize, DSSpacing, DSText, useDSColors, type DSColorName } from '@sokpichdev/design-system-react-native';

export type DSButtonKind = 'primary' | 'secondary' | 'danger';

const TOKENS: Record<DSButtonKind, { bg: DSColorName; pressed: DSColorName; disabled: DSColorName; fg: DSColorName }> = {
  primary: { bg: 'actionPrimaryDefault', pressed: 'actionPrimaryPressed', disabled: 'actionPrimaryDisabled', fg: 'textOnAction' },
  secondary: { bg: 'actionSecondaryDefault', pressed: 'actionSecondaryPressed', disabled: 'actionSecondaryDisabled', fg: 'textPrimary' },
  danger: { bg: 'actionDangerDefault', pressed: 'actionDangerPressed', disabled: 'actionDangerDisabled', fg: 'textOnAction' },
};

/** Example component built on tokens. Real apps would keep components like this in a shared package. */
export function DSButton({ label, kind, disabled = false, onPress }: { label: string; kind: DSButtonKind; disabled?: boolean; onPress?: () => void }) {
  const colors = useDSColors();
  const t = TOKENS[kind];
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityState={{ disabled }}
      disabled={disabled}
      onPress={onPress}
      style={({ pressed }) => ({
        flexGrow: 1,
        minHeight: DSSize.buttonHeightMd,
        paddingHorizontal: DSSpacing.md,
        borderRadius: DSRadius.control,
        alignItems: 'center',
        justifyContent: 'center',
        backgroundColor: colors[disabled ? t.disabled : pressed ? t.pressed : t.bg],
      })}
    >
      <DSText variant="label" color={disabled ? 'textDisabled' : t.fg}>
        {label}
      </DSText>
    </Pressable>
  );
}
