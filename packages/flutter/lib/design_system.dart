/// Mobile design system: semantic tokens + Flutter theme.
///
/// ```dart
/// MaterialApp(theme: DSTheme.light(), darkTheme: DSTheme.dark());
/// Padding(padding: const EdgeInsets.all(DSSpacing.md), child: Text('Hi', style: DSTypography.bodyMd));
/// final colors = context.dsColors; // or Theme.of(context).extension<DSColors>()!
/// ```
library;

export 'src/theme/ds_theme.dart';
export 'src/tokens/tokens.dart';
