import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

void main() => runApp(const DemoApp());

class DemoApp extends StatefulWidget {
  const DemoApp({super.key});

  @override
  State<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<DemoApp> {
  ThemeMode _mode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Design System',
      theme: DSTheme.light(),
      darkTheme: DSTheme.dark(),
      themeMode: _mode,
      home: DemoScreen(
        onToggleTheme: () => setState(
          () => _mode = _mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light,
        ),
      ),
    );
  }
}

class DemoScreen extends StatelessWidget {
  const DemoScreen({super.key, required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Design System'),
        actions: [IconButton(icon: const Icon(Icons.brightness_6), onPressed: onToggleTheme)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(DSSpacing.screen),
        children: [
          Text('Display', style: DSTypography.display.copyWith(color: colors.textPrimary)),
          const SizedBox(height: DSSpacing.stackMd),
          Text('Title large', style: DSTypography.titleLg.copyWith(color: colors.textPrimary)),
          Text('Body medium – the quick brown fox.', style: DSTypography.bodyMd.copyWith(color: colors.textSecondary)),
          Text('Caption', style: DSTypography.caption.copyWith(color: colors.textTertiary)),
          const SizedBox(height: DSSpacing.section),
          FilledButton(onPressed: () {}, child: const Text('Primary action')),
          const SizedBox(height: DSSpacing.stackSm),
          OutlinedButton(onPressed: () {}, child: const Text('Secondary action')),
          const SizedBox(height: DSSpacing.section),
          Container(
            padding: const EdgeInsets.all(DSSpacing.md),
            decoration: BoxDecoration(
              color: colors.bgSecondary,
              borderRadius: BorderRadius.circular(DSRadius.card),
              border: Border.all(color: colors.borderDefault, width: DSBorderWidth.regular),
              boxShadow: DSElevation.sm,
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, size: DSSize.iconMd, color: colors.feedbackSuccess),
                const SizedBox(width: DSSpacing.inlineMd),
                Expanded(child: Text('Saved successfully', style: DSTypography.bodyMd.copyWith(color: colors.textPrimary))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
