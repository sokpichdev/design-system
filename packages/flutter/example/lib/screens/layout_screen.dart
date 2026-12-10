import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Spacing, radius, elevation and size tokens, drawn to scale.
class LayoutScreen extends StatelessWidget {
  const LayoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.dsColors;
    Widget label(String name, double v) => SizedBox(
          width: 120,
          child: Text('$name · ${v.toInt()}', style: DSTypography.caption.copyWith(color: c.textSecondary)),
        );
    Widget section(String title, List<Widget> children) => Padding(
          padding: const EdgeInsets.only(bottom: DSSpacing.section),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: DSTypography.titleSm.copyWith(color: c.textPrimary)),
            const SizedBox(height: DSSpacing.stackMd),
            ...children,
          ]),
        );

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: DSSpacing.screen, vertical: DSSpacing.md),
      children: [
        section('Spacing', [
          for (final MapEntry(key: name, value: v) in DSSpacing.all.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: DSSpacing.xs),
              child: Row(children: [
                label(name, v),
                Container(
                  width: v < 1 ? 1 : v,
                  height: DSSize.iconSm,
                  decoration: BoxDecoration(color: c.actionPrimaryDefault, borderRadius: BorderRadius.circular(DSRadius.xs)),
                ),
              ]),
            ),
        ]),
        section('Radius', [
          Wrap(spacing: DSSpacing.md, runSpacing: DSSpacing.md, children: [
            for (final MapEntry(key: name, value: v) in DSRadius.all.entries)
              Column(children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: c.bgTertiary,
                    borderRadius: BorderRadius.circular(v > 32 ? 32 : v),
                    border: Border.all(color: c.borderStrong, width: DSBorderWidth.regular),
                  ),
                ),
                const SizedBox(height: DSSpacing.xs),
                Text(name, style: DSTypography.caption.copyWith(color: c.textSecondary)),
              ]),
          ]),
        ]),
        section('Elevation', [
          Row(children: [
            for (final MapEntry(key: name, value: shadows) in DSElevation.all.entries)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: DSSpacing.xs),
                  child: Column(children: [
                    Container(
                      height: 64,
                      decoration: BoxDecoration(
                        color: c.bgPrimary,
                        borderRadius: BorderRadius.circular(DSRadius.card),
                        boxShadow: shadows,
                      ),
                    ),
                    const SizedBox(height: DSSpacing.xs),
                    Text(name, style: DSTypography.caption.copyWith(color: c.textSecondary)),
                  ]),
                ),
              ),
          ]),
        ]),
        section('Size', [
          for (final MapEntry(key: name, value: v) in DSSize.all.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: DSSpacing.xs),
              child: Row(children: [
                label(name, v),
                Container(
                  width: v,
                  height: v,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(DSRadius.sm),
                    border: Border.all(color: c.borderFocus, width: DSBorderWidth.regular),
                  ),
                ),
              ]),
            ),
        ]),
      ],
    );
  }
}
