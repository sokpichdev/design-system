import { render, renderHook, screen } from '@testing-library/react-native';
import type { ReactNode } from 'react';
import { StyleSheet, useColorScheme } from 'react-native';

import { DSColors, DSText, DSThemeProvider, DSTypography, resolveDSColors, useDSColors, useDSTheme, type DSColorOverrides } from '..';

jest.mock('react-native/Libraries/Utilities/useColorScheme', () => ({ __esModule: true, default: jest.fn(() => 'light') }));
const mockScheme = useColorScheme as jest.MockedFunction<typeof useColorScheme>;

const BRAND: DSColorOverrides = {
  light: { actionPrimaryDefault: '#7C3AED' },
  dark: { actionPrimaryDefault: '#A78BFA' },
};

const withProvider = (props: Omit<Parameters<typeof DSThemeProvider>[0], 'children'>) =>
  ({ children }: { children: ReactNode }) => <DSThemeProvider {...props}>{children}</DSThemeProvider>;

beforeEach(() => mockScheme.mockReturnValue('light'));

describe('resolveDSColors', () => {
  it('returns the built-in theme without overrides', () => {
    expect(resolveDSColors('dark')).toBe(DSColors.dark);
  });

  it('replaces only the given colors', () => {
    const c = resolveDSColors('light', BRAND);
    expect(c.actionPrimaryDefault).toBe('#7C3AED');
    expect(c.textPrimary).toBe(DSColors.light.textPrimary);
    expect(DSColors.light.actionPrimaryDefault).not.toBe('#7C3AED'); // built-ins untouched
  });
});

describe('useDSColors', () => {
  it('follows the system scheme without a provider', async () => {
    mockScheme.mockReturnValue('dark');
    const { result } = await renderHook(() => useDSTheme());
    expect(result.current.scheme).toBe('dark');
    expect(result.current.colors).toBe(DSColors.dark);
  });

  it('treats an unknown scheme as light', async () => {
    mockScheme.mockReturnValue(null);
    expect((await renderHook(() => useDSColors())).result.current).toBe(DSColors.light);
  });

  it('applies provider overrides for the active scheme', async () => {
    mockScheme.mockReturnValue('dark');
    const { result } = await renderHook(() => useDSColors(), { wrapper: withProvider({ colors: BRAND }) });
    expect(result.current.actionPrimaryDefault).toBe('#A78BFA');
    expect(result.current.bgPrimary).toBe(DSColors.dark.bgPrimary);
  });

  it('lets the provider force a scheme', async () => {
    mockScheme.mockReturnValue('light');
    const { result } = await renderHook(() => useDSTheme(), { wrapper: withProvider({ colorScheme: 'dark' }) });
    expect(result.current.scheme).toBe('dark');
    expect(result.current.colors).toBe(DSColors.dark);
  });
});

describe('DSText', () => {
  it('applies typography and the themed color', async () => {
    await render(<DSText variant="titleLg" color="actionPrimaryDefault">Hi</DSText>, { wrapper: withProvider({ colors: BRAND }) });
    const style = StyleSheet.flatten(screen.getByText('Hi').props.style);
    expect(style).toMatchObject({ ...DSTypography.titleLg, color: '#7C3AED' });
  });

  it('defaults to bodyMd / textPrimary and lets style win', async () => {
    await render(<DSText style={{ marginTop: 4 }}>Body</DSText>);
    const style = StyleSheet.flatten(screen.getByText('Body').props.style);
    expect(style).toMatchObject({ ...DSTypography.bodyMd, color: DSColors.light.textPrimary, marginTop: 4 });
  });
});
