import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Every typography token with its specs. Try the text-size menu.
class TypographyScreen extends StatelessWidget {
  const TypographyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.dsColors;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: DSSpacing.screen, vertical: DSSpacing.md),
      children: [
        for (final MapEntry(key: name, value: style) in DSTypography.all.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: DSSpacing.lg),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('The quick brown fox', style: style.copyWith(color: c.textPrimary)),
              const SizedBox(height: DSSpacing.xs),
              Text(
                '$name · ${style.fontSize!.toInt()}/${(style.fontSize! * style.height!).round()} · w${style.fontWeight!.value}',
                style: DSTypography.caption.copyWith(color: c.textTertiary),
              ),
            ]),
          ),
      ],
    );
  }
}
