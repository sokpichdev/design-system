import { createContext, useContext, useMemo, type ReactNode } from 'react';
import { useColorScheme } from 'react-native';

import { DSColors, type DSColorSchemeName, type DSColorTheme } from './tokens';

/** Colors to replace per scheme. Anything left out keeps the built-in value. */
export interface DSColorOverrides {
  light?: Partial<DSColorTheme>;
  dark?: Partial<DSColorTheme>;
}

/** The active theme: which scheme is showing and its resolved colors. */
export interface DSTheme {
  scheme: DSColorSchemeName;
  colors: DSColorTheme;
}

export interface DSThemeProviderProps {
  /**
   * Your brand colors. Replaces the built-in values for every `useDSColors()` / `DSText` below.
   *
   * Pass a stable object (module constant or `useMemo`) to avoid recomputing on each render.
   */
  colors?: DSColorOverrides;
  /** Force a scheme. Defaults to `'system'` (follows the device setting). */
  colorScheme?: DSColorSchemeName | 'system';
  children?: ReactNode;
}

/** Built-in colors for `scheme` with `overrides` applied. Pure; usable outside React (e.g. navigation themes). */
export function resolveDSColors(scheme: DSColorSchemeName, overrides?: DSColorOverrides): DSColorTheme {
  const base = DSColors[scheme];
  const patch = overrides?.[scheme];
  return patch ? { ...base, ...patch } : base;
}

const toScheme = (s: string | null | undefined): DSColorSchemeName => (s === 'dark' ? 'dark' : 'light');

const DSThemeContext = createContext<DSTheme | null>(null);

/**
 * Provides the design-system theme. Optional: without it, components get the built-in colors for the
 * device's color scheme. Add it to override colors or force light/dark.
 *
 * ```tsx
 * <DSThemeProvider colors={{ light: { actionPrimaryDefault: '#7C3AED' } }}>
 *   <App />
 * </DSThemeProvider>
 * ```
 */
export function DSThemeProvider({ colors, colorScheme = 'system', children }: DSThemeProviderProps) {
  const system = useColorScheme();
  const scheme = colorScheme === 'system' ? toScheme(system) : colorScheme;
  const value = useMemo<DSTheme>(() => ({ scheme, colors: resolveDSColors(scheme, colors) }), [scheme, colors]);
  return <DSThemeContext.Provider value={value}>{children}</DSThemeContext.Provider>;
}

/** The active scheme and colors. Works with or without a `DSThemeProvider`. */
export function useDSTheme(): DSTheme {
  const fromProvider = useContext(DSThemeContext);
  const system = useColorScheme();
  const scheme = toScheme(system);
  return useMemo(() => fromProvider ?? { scheme, colors: DSColors[scheme] }, [fromProvider, scheme]);
}

/**
 * Semantic colors for the current light/dark scheme, including any `DSThemeProvider` overrides.
 *
 * ```tsx
 * const colors = useDSColors();
 * <View style={{ backgroundColor: colors.bgPrimary }} />
 * ```
 */
export function useDSColors(): DSColorTheme {
  return useDSTheme().colors;
}
