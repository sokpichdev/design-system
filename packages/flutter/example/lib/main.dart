import 'dart:io' show Platform;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'screens/colors_screen.dart';
import 'screens/layout_screen.dart';
import 'screens/sample_screen.dart';
import 'screens/typography_screen.dart';

/// Catalog of every semantic token – the Flutter twin of examples/ios.
///
/// Launch environment (used by scripts/screenshots-flutter.sh):
///   DS_TAB    = sample | colors | typography | layout
///   DS_SCHEME = light | dark
void main() => runApp(const CatalogApp());

const _tabs = ['sample', 'colors', 'typography', 'layout'];

String? _env(String key) {
  try {
    return Platform.environment[key];
  } catch (_) {
    return null; // web / tests
  }
}

class CatalogApp extends StatefulWidget {
  const CatalogApp({super.key, this.initialTab, this.initialMode});

  final String? initialTab;
  final ThemeMode? initialMode;

  @override
  State<CatalogApp> createState() => _CatalogAppState();
}

class _CatalogAppState extends State<CatalogApp> {
  late ThemeMode _mode = widget.initialMode ??
      switch (_env('DS_SCHEME')) {
        'dark' => ThemeMode.dark,
        'light' => ThemeMode.light,
        _ => ThemeMode.system,
      };
  double _textScale = 1;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DS Catalog',
      debugShowCheckedModeBanner: false,
      theme: DSTheme.light(),
      darkTheme: DSTheme.dark(),
      themeMode: _mode,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(_textScale)),
        child: child!,
      ),
      home: CatalogHome(
        initialIndex: _tabs.indexOf(widget.initialTab ?? _env('DS_TAB') ?? 'sample').clamp(0, _tabs.length - 1),
        mode: _mode,
        onMode: (m) => setState(() => _mode = m),
        textScale: _textScale,
        onTextScale: (s) => setState(() => _textScale = s),
      ),
    );
  }
}

class CatalogHome extends StatefulWidget {
  const CatalogHome({
    super.key,
    required this.initialIndex,
    required this.mode,
    required this.onMode,
    required this.textScale,
    required this.onTextScale,
  });

  final int initialIndex;
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onMode;
  final double textScale;
  final ValueChanged<double> onTextScale;

  @override
  State<CatalogHome> createState() => _CatalogHomeState();
}

class _CatalogHomeState extends State<CatalogHome> {
  late int _index = widget.initialIndex;

  static const _titles = ['Sample', 'Colors', 'Typography', 'Layout'];
  static const _screens = [SampleScreen(), ColorsScreen(), TypographyScreen(), LayoutScreen()];

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index], style: DSTypography.titleMd.copyWith(color: colors.textPrimary)),
        backgroundColor: colors.bgPrimary,
        surfaceTintColor: Colors.transparent,
        actions: [
          PopupMenuButton<Object>(
            key: const Key('settings'),
            icon: Icon(Icons.tune, color: colors.actionPrimaryDefault),
            onSelected: (v) => v is ThemeMode ? widget.onMode(v) : widget.onTextScale(v as double),
            itemBuilder: (_) => [
              for (final (label, mode) in [('System', ThemeMode.system), ('Light', ThemeMode.light), ('Dark', ThemeMode.dark)])
                CheckedPopupMenuItem<Object>(value: mode, checked: widget.mode == mode, child: Text(label)),
              const PopupMenuDivider(),
              for (final (label, scale) in [('Text 100%', 1.0), ('Text 135%', 1.35), ('Text 200%', 2.0)])
                CheckedPopupMenuItem<Object>(value: scale, checked: widget.textScale == scale, child: Text(label)),
            ],
          ),
        ],
      ),
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        backgroundColor: colors.bgSecondary,
        indicatorColor: colors.actionSecondaryDefault,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.view_agenda_outlined), label: 'Sample'),
          NavigationDestination(icon: Icon(Icons.palette_outlined), label: 'Colors'),
          NavigationDestination(icon: Icon(Icons.text_fields), label: 'Type'),
          NavigationDestination(icon: Icon(Icons.grid_view), label: 'Layout'),
        ],
      ),
    );
  }
}
