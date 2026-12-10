import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// A realistic screen built only from semantic tokens – no literal colors, sizes or text styles.
class SampleScreen extends StatelessWidget {
  const SampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.dsColors;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: DSSpacing.screen, vertical: DSSpacing.lg),
      children: [
        Text('Good morning, Dara', style: DSTypography.titleLg.copyWith(color: c.textPrimary)),
        const SizedBox(height: DSSpacing.stackSm),
        Text("Here's your account overview.", style: DSTypography.bodyMd.copyWith(color: c.textSecondary)),
        const SizedBox(height: DSSpacing.section),
        const _BalanceCard(),
        const SizedBox(height: DSSpacing.section),
        const DSButton(label: 'Send money', kind: DSButtonKind.primary),
        const SizedBox(height: DSSpacing.stackSm),
        const Row(children: [
          Expanded(child: DSButton(label: 'Statements', kind: DSButtonKind.secondary)),
          SizedBox(width: DSSpacing.inlineMd),
          Expanded(child: DSButton(label: 'Freeze card', kind: DSButtonKind.danger)),
        ]),
        const SizedBox(height: DSSpacing.stackSm),
        const DSButton(label: 'Unavailable', kind: DSButtonKind.primary, enabled: false),
        const SizedBox(height: DSSpacing.section),
        _Banner(icon: Icons.check_circle, text: 'Transfer completed', color: c.feedbackSuccess),
        _Banner(icon: Icons.warning_rounded, text: 'Card expires next month', color: c.feedbackWarning),
        _Banner(icon: Icons.cancel, text: 'Payment declined', color: c.feedbackError),
        _Banner(icon: Icons.info, text: 'New statement available', color: c.feedbackInfo),
        const SizedBox(height: DSSpacing.section),
        Text('Email', style: DSTypography.label.copyWith(color: c.textSecondary)),
        const SizedBox(height: DSSpacing.stackSm),
        const TextField(decoration: InputDecoration(hintText: 'name@example.com')),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard();

  @override
  Widget build(BuildContext context) {
    final c = context.dsColors;
    return Container(
      padding: const EdgeInsets.all(DSSpacing.lg),
      decoration: BoxDecoration(
        color: c.bgSecondary,
        borderRadius: BorderRadius.circular(DSRadius.card),
        border: Border.all(color: c.borderSubtle, width: DSBorderWidth.hairline),
        boxShadow: DSElevation.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Available balance', style: DSTypography.label.copyWith(color: c.textSecondary)),
          const SizedBox(height: DSSpacing.stackSm),
          Text(r'$12,480.50', style: DSTypography.display.copyWith(color: c.textPrimary)),
          const SizedBox(height: DSSpacing.stackSm),
          Row(children: [
            Icon(Icons.north_east, size: DSSize.iconSm, color: c.feedbackSuccess),
            const SizedBox(width: DSSpacing.inlineMd),
            Text('+2.4% this month', style: DSTypography.bodySm.copyWith(color: c.feedbackSuccess)),
          ]),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.dsColors;
    return Container(
      margin: const EdgeInsets.only(bottom: DSSpacing.stackMd),
      decoration: BoxDecoration(
        color: c.bgSecondary,
        borderRadius: BorderRadius.circular(DSRadius.control),
        border: Border(left: BorderSide(color: color, width: DSBorderWidth.strong * 2)),
      ),
      padding: const EdgeInsets.all(DSSpacing.md),
      child: Row(children: [
        Icon(icon, size: DSSize.iconMd, color: color),
        const SizedBox(width: DSSpacing.inlineMd),
        Expanded(child: Text(text, style: DSTypography.bodyMd.copyWith(color: c.textPrimary))),
      ]),
    );
  }
}

enum DSButtonKind { primary, secondary, danger }

/// Example component built on tokens. Real apps would keep components like this in a shared package.
class DSButton extends StatelessWidget {
  const DSButton({super.key, required this.label, required this.kind, this.enabled = true});

  final String label;
  final DSButtonKind kind;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.dsColors;
    final (bg, pressed, disabled, fg) = switch (kind) {
      DSButtonKind.primary => (c.actionPrimaryDefault, c.actionPrimaryPressed, c.actionPrimaryDisabled, c.textOnAction),
      DSButtonKind.secondary => (c.actionSecondaryDefault, c.actionSecondaryPressed, c.actionSecondaryDisabled, c.textPrimary),
      DSButtonKind.danger => (c.actionDangerDefault, c.actionDangerPressed, c.actionDangerDisabled, c.textOnAction),
    };
    return FilledButton(
      onPressed: enabled ? () {} : null,
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.disabled)) return disabled;
          if (s.contains(WidgetState.pressed)) return pressed;
          return bg;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? c.textDisabled : fg),
        minimumSize: const WidgetStatePropertyAll(Size.fromHeight(DSSize.buttonHeightMd)),
      ),
      child: Text(label),
    );
  }
}
