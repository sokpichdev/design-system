import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Every semantic color: current swatch, light and dark values.
class ColorsScreen extends StatelessWidget {
  const ColorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.dsColors;
    final light = DSColors.light.toMap();
    final dark = DSColors.dark.toMap();
    final current = c.toMap();
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: DSSpacing.screen, vertical: DSSpacing.md),
      children: [
        Row(children: [
          const Spacer(),
          for (final t in ['Light', 'Dark'])
            SizedBox(width: 88, child: Center(child: Text(t, style: DSTypography.caption.copyWith(color: c.textTertiary)))),
        ]),
        for (final name in light.keys)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: DSSpacing.xs),
            child: Row(children: [
              Container(
                width: DSSize.iconMd,
                height: DSSize.iconMd,
                decoration: BoxDecoration(
                  color: current[name],
                  shape: BoxShape.circle,
                  border: Border.all(color: c.borderDefault, width: DSBorderWidth.hairline),
                ),
              ),
              const SizedBox(width: DSSpacing.inlineMd),
              Expanded(child: Text(name, style: DSTypography.bodySm.copyWith(color: c.textPrimary), overflow: TextOverflow.ellipsis)),
              _Swatch(light[name]!),
              const SizedBox(width: DSSpacing.xs),
              _Swatch(dark[name]!),
            ]),
          ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) {
    final argb = color.toARGB32();
    final hex = (argb >>> 24) == 0xFF
        ? '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}'
        : '#${((argb << 8 | argb >>> 24) & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0').toUpperCase()}';
    final onLight = color.computeLuminance() > 0.4 || color.a < 0.5;
    return Container(
      width: 84,
      height: DSSize.buttonHeightSm,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(DSRadius.sm),
        border: Border.all(color: context.dsColors.borderDefault, width: DSBorderWidth.hairline),
      ),
      child: Text(hex,
          style: DSTypography.caption.copyWith(
            fontFamily: 'monospace',
            fontSize: 10,
            color: onLight ? DSCore.colorNeutral900 : DSCore.colorWhite,
          )),
    );
  }
}
