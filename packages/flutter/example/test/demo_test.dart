import 'package:design_system/design_system.dart';
import 'package:design_system_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('toggles between light and dark tokens', (tester) async {
    await tester.pumpWidget(const DemoApp());
    Color bg() => tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor ??
        Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor;

    expect(bg(), DSColors.light.bgPrimary);
    await tester.tap(find.byIcon(Icons.brightness_6));
    await tester.pumpAndSettle();
    expect(bg(), DSColors.dark.bgPrimary);
  });
}
