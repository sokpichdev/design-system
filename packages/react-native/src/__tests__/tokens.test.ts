import { DSColorNames, DSColors, DSElevation, DSRadius, DSSize, DSSpacing, DSTypography, type DSColorTheme } from '..';

describe('tokens', () => {
  it('matches the shared values', () => {
    expect(DSSpacing.md).toBe(16);
    expect(DSSize.touchTargetMin).toBeGreaterThanOrEqual(44);
    expect(DSRadius.card).toBe(12);
    expect(DSTypography.bodyMd).toEqual({ fontSize: 16, fontWeight: '400', lineHeight: 24, letterSpacing: 0 });
  });

  it('uses system font when the token says System', () => {
    for (const style of Object.values(DSTypography)) expect(style).not.toHaveProperty('fontFamily');
  });

  it('spacing is on the 4pt grid (except xxs)', () => {
    for (const [name, v] of Object.entries(DSSpacing)) {
      if (name !== 'xxs') expect(v % 4).toBe(0);
    }
  });

  it('elevation works on iOS and Android', () => {
    expect(DSElevation.none.elevation).toBe(0);
    expect(DSElevation.md.shadowOpacity).toBeGreaterThan(0);
    expect(DSElevation.lg.elevation).toBeGreaterThan(DSElevation.sm.elevation);
  });

  it('every theme has every color as a valid hex string', () => {
    for (const theme of Object.values(DSColors) as DSColorTheme[]) {
      expect(Object.keys(theme)).toEqual(DSColorNames);
      for (const v of Object.values(theme)) expect(v).toMatch(/^#([0-9A-F]{6}|[0-9A-F]{8})$/);
    }
    expect(DSColors.light.bgPrimary).not.toBe(DSColors.dark.bgPrimary);
  });
});

describe('WCAG AA contrast (4.5:1 for text)', () => {
  const lum = (hex: string) => {
    const ch = (i: number) => {
      const v = parseInt(hex.slice(i, i + 2), 16) / 255;
      return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4;
    };
    return 0.2126 * ch(1) + 0.7152 * ch(3) + 0.0722 * ch(5);
  };
  const ratio = (a: string, b: string) => {
    const [l1, l2] = [lum(a), lum(b)];
    return (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05);
  };
  const pairs: [keyof DSColorTheme, keyof DSColorTheme][] = [
    ['textPrimary', 'bgPrimary'],
    ['textSecondary', 'bgPrimary'],
    ['textLink', 'bgPrimary'],
    ['textOnAction', 'actionPrimaryDefault'],
    ['textOnAction', 'actionDangerDefault'],
    ['feedbackError', 'bgPrimary'],
  ];
  it.each(['light', 'dark'] as const)('%s theme', (scheme) => {
    const t = DSColors[scheme];
    for (const [fg, bg] of pairs) expect(ratio(t[fg], t[bg])).toBeGreaterThanOrEqual(4.5);
  });
});
