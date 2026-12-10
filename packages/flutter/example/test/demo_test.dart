import 'package:design_system/design_system.dart';
import 'package:design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Color scaffoldBg(WidgetTester tester) => Theme.of(tester.element(find.byType(Scaffold).first)).scaffoldBackgroundColor;

  testWidgets('every catalog tab renders', (tester) async {
    await tester.pumpWidget(const CatalogApp(initialMode: ThemeMode.light));
    expect(find.text('Good morning, Dara'), findsOneWidget);
    for (final (tab, expected) in [('Colors', 'bgPrimary'), ('Type', 'display · 34/40 · w700'), ('Layout', 'Spacing')]) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(find.text(expected), findsWidgets, reason: tab);
    }
  });

  testWidgets('theme menu switches light -> dark tokens', (tester) async {
    await tester.pumpWidget(const CatalogApp(initialMode: ThemeMode.light));
    expect(scaffoldBg(tester), DSColors.light.bgPrimary);
    await tester.tap(find.byKey(const Key('settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(scaffoldBg(tester), DSColors.dark.bgPrimary);
  });

  testWidgets('initial tab and mode can be preset (screenshots)', (tester) async {
    await tester.pumpWidget(const CatalogApp(initialTab: 'colors', initialMode: ThemeMode.dark));
    expect(find.text('textPrimary'), findsOneWidget);
    expect(scaffoldBg(tester), DSColors.dark.bgPrimary);
  });
}
