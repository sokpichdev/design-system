// Compile/behaviour check for the Flutter snippet in README.md. Keep in sync when the README changes.
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors; // = Theme.of(context).extension<DSColors>()!
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(DSSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome back', style: DSTypography.titleLg.copyWith(color: colors.textPrimary)),
            const SizedBox(height: DSSpacing.stackMd),
            Text("Here's what's new today.", style: DSTypography.bodyMd.copyWith(color: colors.textSecondary)),
            const SizedBox(height: DSSpacing.section),
            FilledButton(onPressed: () {}, child: const Text('Continue')),
          ],
        ),
      ),
    );
  }
}

void main() {
  testWidgets('README HomePage renders with both themes', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: DSTheme.light(), darkTheme: DSTheme.dark(), home: const HomePage()));
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);

    // Table entries
    final theme = ThemeData().copyWith(extensions: [DSColors.light]);
    expect(theme.extension<DSColors>(), DSColors.light);
    expect(DSElevation.sm, isA<List<BoxShadow>>());
    expect(DSDuration.normal, isA<Duration>());
    expect(DSBorderWidth.regular, isA<double>());
  });
}
