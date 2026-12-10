import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('tokens', () {
    test('semantic spacing resolves from core', () {
      expect(DSSpacing.md, DSCore.space16);
      expect(DSSpacing.md, 16);
      expect(DSSpacing.screen, 16);
    });

    test('spacing is on the 4-pt grid (except xxs)', () {
      for (final v in [DSSpacing.xs, DSSpacing.sm, DSSpacing.md, DSSpacing.lg, DSSpacing.xl, DSSpacing.xxl, DSSpacing.xxxl]) {
        expect(v % 4, 0, reason: '$v');
      }
    });

    test('semantic color resolves from core', () {
      expect(DSColors.light.actionPrimaryDefault, DSCore.colorBlue600);
      expect(DSColors.light.textPrimary, DSCore.colorNeutral900);
      expect(DSColors.dark.textPrimary, DSCore.colorNeutral50);
    });

    test('dark theme differs where expected', () {
      expect(DSColors.dark.bgPrimary, isNot(DSColors.light.bgPrimary));
      expect(DSColors.dark.textPrimary, isNot(DSColors.light.textPrimary));
      expect(DSColors.dark.actionPrimaryDefault, DSColors.light.actionPrimaryDefault);
    });

    test('typography resolves from core', () {
      expect(DSTypography.bodyMd.fontSize, DSCore.fontSize300);
      expect(DSTypography.bodyMd.fontWeight, DSCore.fontWeightRegular);
      expect(DSTypography.bodyMd.height! * DSTypography.bodyMd.fontSize!, closeTo(DSCore.fontLineHeight300, 0.01));
    });

    test('touch target >= 44', () {
      expect(DSSize.touchTargetMin, greaterThanOrEqualTo(44));
    });

    test('durations', () {
      expect(DSDuration.normal, const Duration(milliseconds: 200));
    });
  });

  group('DSColors ThemeExtension', () {
    test('lerp endpoints', () {
      expect(DSColors.light.lerp(DSColors.dark, 0).bgPrimary, DSColors.light.bgPrimary);
      expect(DSColors.light.lerp(DSColors.dark, 1).bgPrimary, DSColors.dark.bgPrimary);
    });

    test('toMap lists every color by token name', () {
      final m = DSColors.light.toMap();
      expect(m['bgPrimary'], DSColors.light.bgPrimary);
      expect(m.keys, DSColors.dark.toMap().keys);
    });

    test('category classes expose all', () {
      expect(DSSpacing.all['md'], DSSpacing.md);
      expect(DSTypography.all.keys.first, 'display');
      expect(DSElevation.all['sm'], DSElevation.sm);
    });

    test('copyWith overrides one field', () {
      final c = DSColors.light.copyWith(bgPrimary: const Color(0xFF123456));
      expect(c.bgPrimary, const Color(0xFF123456));
      expect(c.textPrimary, DSColors.light.textPrimary);
    });
  });

  group('DSTheme', () {
    test('light/dark ThemeData carry the extension', () {
      expect(DSTheme.light().extension<DSColors>(), DSColors.light);
      expect(DSTheme.dark().extension<DSColors>(), DSColors.dark);
      expect(DSTheme.dark().brightness, Brightness.dark);
      expect(DSTheme.light().colorScheme.primary, DSColors.light.actionPrimaryDefault);
    });

    testWidgets('context.dsColors follows the active theme', (tester) async {
      late DSColors seen;
      await tester.pumpWidget(MaterialApp(
        theme: DSTheme.light(),
        darkTheme: DSTheme.dark(),
        themeMode: ThemeMode.dark,
        home: Builder(builder: (context) {
          seen = context.dsColors;
          return const SizedBox();
        }),
      ));
      expect(seen.bgPrimary, DSColors.dark.bgPrimary);
    });
  });
}
