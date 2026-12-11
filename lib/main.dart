import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ui/atlas_screen.dart';
import 'ui/atlas_theme.dart';

void main() => runApp(const AtlasApp());

class AtlasApp extends StatefulWidget {
  const AtlasApp({super.key, this.loadTiles = true});
  final bool loadTiles;
  @override
  State<AtlasApp> createState() => _AtlasAppState();
}

class _AtlasAppState extends State<AtlasApp> {
  static const _preferences = MethodChannel('qazaq_atlas/preferences');
  ThemeMode _mode = ThemeMode.system;
  bool _chosen = false;
  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    try {
      final saved = await _preferences.invokeMethod<String>('getTheme');
      final modes = ThemeMode.values.where((m) => m.name == saved);
      if (mounted && !_chosen && modes.isNotEmpty) {
        setState(() => _mode = modes.first);
      }
    } on MissingPluginException {
      // The system theme remains available without an Android host.
    } on PlatformException {
      // Keep the working theme when native preference storage is unavailable.
    }
  }

  Future<void> _choose(ThemeMode mode) async {
    setState(() {
      _mode = mode;
      _chosen = true;
    });
    try {
      await _preferences.invokeMethod<void>('setTheme', mode.name);
    } on MissingPluginException {
      // The system theme remains available without an Android host.
    } on PlatformException {
      // Keep the working theme when native preference storage is unavailable.
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'QAZAQ ATLAS',
    theme: atlasTheme(Brightness.light),
    darkTheme: atlasTheme(Brightness.dark),
    themeMode: _mode,
    builder: (context, child) =>
        AtlasThemeChoice(mode: _mode, onChanged: _choose, child: child!),
    home: AtlasScreen(loadTiles: widget.loadTiles),
  );
}
