import 'package:flutter/material.dart';

import '../tokens/tokens.dart';

/// Builds Material [ThemeData] from design tokens.
///
/// Semantic colors are attached as a [ThemeExtension] ([DSColors]); Material's [ColorScheme] and
/// [TextTheme] are mapped from tokens so stock widgets look on-brand too.
abstract final class DSTheme {
  static ThemeData light() => fromColors(DSColors.light, Brightness.light);

  static ThemeData dark() => fromColors(DSColors.dark, Brightness.dark);

  /// Theme for any [DSColors] set (e.g. a future brand).
  static ThemeData fromColors(DSColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.actionPrimaryDefault,
      onPrimary: c.textOnAction,
      secondary: c.actionSecondaryDefault,
      onSecondary: c.textPrimary,
      error: c.feedbackError,
      onError: c.textOnAction,
      surface: c.bgPrimary,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerLowest: c.bgPrimary,
      surfaceContainerLow: c.bgSecondary,
      surfaceContainer: c.bgSecondary,
      surfaceContainerHigh: c.bgTertiary,
      surfaceContainerHighest: c.bgTertiary,
      outline: c.borderStrong,
      outlineVariant: c.borderDefault,
      inverseSurface: c.bgInverse,
      onInverseSurface: c.textInverse,
      scrim: c.bgOverlay,
    );

    final textTheme = const TextTheme(
      displayLarge: DSTypography.display,
      displayMedium: DSTypography.display,
      displaySmall: DSTypography.titleLg,
      headlineLarge: DSTypography.titleLg,
      headlineMedium: DSTypography.titleMd,
      headlineSmall: DSTypography.titleSm,
      titleLarge: DSTypography.titleMd,
      titleMedium: DSTypography.titleSm,
      titleSmall: DSTypography.label,
      bodyLarge: DSTypography.bodyLg,
      bodyMedium: DSTypography.bodyMd,
      bodySmall: DSTypography.bodySm,
      labelLarge: DSTypography.label,
      labelMedium: DSTypography.label,
      labelSmall: DSTypography.caption,
    ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

    final controlShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(DSRadius.control));
    const minButtonSize = Size(DSSize.touchTargetMin, DSSize.buttonHeightMd);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: c.bgPrimary,
      dividerColor: c.borderDefault,
      disabledColor: c.textDisabled,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      extensions: <ThemeExtension<dynamic>>[c],
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(minButtonSize),
          shape: WidgetStatePropertyAll(controlShape),
          textStyle: const WidgetStatePropertyAll(DSTypography.label),
          backgroundColor: WidgetStateProperty.resolveWith((s) {
            if (s.contains(WidgetState.disabled)) return c.actionPrimaryDisabled;
            if (s.contains(WidgetState.pressed)) return c.actionPrimaryPressed;
            return c.actionPrimaryDefault;
          }),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled) ? c.textDisabled : c.textOnAction,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minButtonSize,
          shape: controlShape,
          textStyle: DSTypography.label,
          foregroundColor: c.textPrimary,
          side: BorderSide(color: c.borderDefault, width: DSBorderWidth.regular),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DSRadius.control),
          borderSide: BorderSide(color: c.borderDefault, width: DSBorderWidth.regular),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DSRadius.control),
          borderSide: BorderSide(color: c.borderDefault, width: DSBorderWidth.regular),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DSRadius.control),
          borderSide: BorderSide(color: c.borderFocus, width: DSBorderWidth.focus),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: DSSpacing.md, vertical: DSSpacing.sm),
      ),
      cardTheme: CardThemeData(
        color: c.bgSecondary,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DSRadius.card)),
      ),
    );
  }
}

extension DSBuildContextX on BuildContext {
  /// Semantic colors of the closest theme.
  DSColors get dsColors => DSColors.of(this);
}
