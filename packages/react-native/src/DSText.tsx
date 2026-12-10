import { Text, type TextProps } from 'react-native';

import { useDSColors } from './theme';
import { DSTypography, type DSColorName, type DSTypographyName } from './tokens';

export interface DSTextProps extends TextProps {
  /** Typography token. Default `bodyMd`. */
  variant?: DSTypographyName;
  /** Color token. Default `textPrimary`. */
  color?: DSColorName;
}

/**
 * `Text` with a typography token and a theme-aware color. Scales with the system font size like any `Text`.
 *
 * ```tsx
 * <DSText variant="titleLg">Welcome back</DSText>
 * <DSText variant="bodyMd" color="textSecondary">Here's what's new today.</DSText>
 * ```
 */
export function DSText({ variant = 'bodyMd', color = 'textPrimary', style, ...rest }: DSTextProps) {
  const colors = useDSColors();
  return <Text {...rest} style={[DSTypography[variant], { color: colors[color] }, style]} />;
}
