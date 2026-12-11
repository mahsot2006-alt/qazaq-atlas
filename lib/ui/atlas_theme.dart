import 'package:flutter/material.dart';

class AtlasThemeChoice extends InheritedWidget {
  const AtlasThemeChoice({
    super.key,
    required this.mode,
    required this.onChanged,
    required super.child,
  });
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;
  static AtlasThemeChoice? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AtlasThemeChoice>();
  @override
  bool updateShouldNotify(AtlasThemeChoice oldWidget) => mode != oldWidget.mode;
}

Future<void> showAtlasThemePicker(
  BuildContext context,
  bool kazakh, {
  bool english = false,
}) async {
  final choice = AtlasThemeChoice.maybeOf(context);
  if (choice == null) return;
  String label(String ru, String kk, String en) =>
      english ? en : (kazakh ? kk : ru);
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) {
      final theme = Theme.of(sheet);
      final scheme = theme.colorScheme;
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(
            AtlasSpacing.lg,
            0,
            AtlasSpacing.lg,
            AtlasSpacing.lg,
          ),
          children: [
            Semantics(
              header: true,
              child: Text(
                label('Тема оформления', 'Көрініс тақырыбы', 'Appearance'),
                style: theme.textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: AtlasSpacing.md),
            for (final (mode, name, icon, swatch) in [
              (
                ThemeMode.system,
                label('Как в системе', 'Жүйеге сәйкес', 'System default'),
                Icons.brightness_auto_outlined,
                scheme.surfaceContainerHigh,
              ),
              (
                ThemeMode.light,
                label('Светлая', 'Ашық', 'Light'),
                Icons.light_mode_outlined,
                AtlasPalette.paper,
              ),
              (
                ThemeMode.dark,
                label('Тёмная', 'Қараңғы', 'Dark'),
                Icons.dark_mode_outlined,
                AtlasPalette.night,
              ),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: AtlasSpacing.xs),
                child: ListTile(
                  key: Key('theme-${mode.name}'),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AtlasSpacing.md,
                  ),
                  selected: choice.mode == mode,
                  selectedTileColor: scheme.primaryContainer,
                  selectedColor: scheme.onPrimaryContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AtlasRadii.md),
                  ),
                  leading: DecoratedBox(
                    decoration: BoxDecoration(
                      color: swatch,
                      borderRadius: BorderRadius.circular(AtlasRadii.sm),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AtlasSpacing.sm),
                      child: Icon(
                        icon,
                        size: 20,
                        color: switch (mode) {
                          ThemeMode.light => AtlasPalette.jade,
                          ThemeMode.dark => AtlasPalette.gold,
                          ThemeMode.system => scheme.onSurface,
                        },
                      ),
                    ),
                  ),
                  title: Text(name),
                  trailing: choice.mode == mode
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () {
                    choice.onChanged(mode);
                    Navigator.pop(sheet);
                  },
                ),
              ),
          ],
        ),
      );
    },
  );
}

abstract final class AtlasPalette {
  static const ink = Color(0xff152b40);
  static const night = Color(0xff10232e);
  static const paper = Color(0xfff7f2e7);
  static const jade = Color(0xff086b66);
  static const gold = Color(0xffd8ad68);
  static const terracotta = Color(0xffb6573e);
}

abstract final class AtlasSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class AtlasRadii {
  static const double sm = 12;
  static const double md = 18;
  static const double lg = 24;
}

ThemeData atlasTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AtlasPalette.jade,
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xff86d9c8) : AtlasPalette.jade,
        onPrimary: dark ? const Color(0xff073832) : Colors.white,
        primaryContainer: dark
            ? const Color(0xff194742)
            : const Color(0xffcfe9df),
        onPrimaryContainer: dark
            ? const Color(0xffb1eddf)
            : const Color(0xff123d36),
        secondary: dark ? AtlasPalette.gold : const Color(0xff79501f),
        onSecondary: dark ? const Color(0xff3d2a0c) : Colors.white,
        secondaryContainer: dark
            ? const Color(0xff4e3e25)
            : const Color(0xfff2e2c4),
        onSecondaryContainer: dark
            ? const Color(0xfff7dfb3)
            : const Color(0xff493319),
        tertiary: dark ? const Color(0xfff2a890) : AtlasPalette.terracotta,
        onTertiary: dark ? const Color(0xff44271d) : Colors.white,
        tertiaryContainer: dark
            ? const Color(0xff57372e)
            : const Color(0xfff5dfd4),
        onTertiaryContainer: dark
            ? const Color(0xfff5c6b5)
            : const Color(0xff522d20),
        surface: dark ? AtlasPalette.night : AtlasPalette.paper,
        onSurface: dark ? const Color(0xfff2ede1) : AtlasPalette.ink,
        onSurfaceVariant: dark
            ? const Color(0xffb4c7c2)
            : const Color(0xff4e6260),
        surfaceContainerLowest: dark
            ? const Color(0xff0e2024)
            : const Color(0xfffffdf7),
        surfaceContainerLow: dark
            ? const Color(0xff1a3135)
            : const Color(0xfffaf6ed),
        surfaceContainer: dark
            ? const Color(0xff20383c)
            : const Color(0xfff0eade),
        surfaceContainerHigh: dark
            ? const Color(0xff283f42)
            : const Color(0xffe8e2d5),
        surfaceContainerHighest: dark
            ? const Color(0xff32484a)
            : const Color(0xffdfdacd),
        outline: dark ? const Color(0xff819793) : const Color(0xff657773),
        outlineVariant: dark
            ? const Color(0xff40575a)
            : const Color(0xffcfcfc2),
      );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  final type = base.textTheme.apply(
    bodyColor: scheme.onSurface,
    displayColor: scheme.onSurface,
  );
  TextStyle? editorial(TextStyle? style) => style?.copyWith(
    fontFamily: 'serif',
    fontFamilyFallback: const ['Noto Serif', 'Georgia', 'Times New Roman'],
    fontWeight: FontWeight.w600,
    letterSpacing: -.45,
    height: 1.15,
  );
  final textTheme = type.copyWith(
    displayLarge: editorial(type.displayLarge),
    displayMedium: editorial(type.displayMedium),
    displaySmall: editorial(type.displaySmall),
    headlineLarge: editorial(type.headlineLarge),
    headlineMedium: editorial(type.headlineMedium),
    headlineSmall: editorial(type.headlineSmall),
    titleLarge: editorial(type.titleLarge),
    titleMedium: type.titleMedium?.copyWith(fontWeight: FontWeight.w600),
  );
  final radius = BorderRadius.circular(AtlasRadii.md);
  final cardSurface = dark
      ? scheme.surfaceContainerLow
      : scheme.surfaceContainerLowest;
  return base.copyWith(
    textTheme: textTheme,
    scaffoldBackgroundColor: scheme.surface,
    listTileTheme: ListTileThemeData(
      iconColor: scheme.primary,
      horizontalTitleGap: 14,
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      titleTextStyle: textTheme.titleLarge,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AtlasRadii.lg),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 1),
    chipTheme: ChipThemeData(
      side: BorderSide(color: scheme.outlineVariant),
      shape: RoundedRectangleBorder(borderRadius: radius),
      selectedColor: scheme.primaryContainer,
      backgroundColor: cardSurface,
      labelStyle: type.labelLarge?.copyWith(color: scheme.onSurface),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: type.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: scheme.outline,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AtlasRadii.lg),
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: cardSurface,
      indicatorColor: scheme.primaryContainer,
      elevation: 0,
    ),
    sliderTheme: base.sliderTheme.copyWith(
      activeTrackColor: scheme.primary,
      inactiveTrackColor: scheme.outlineVariant,
      thumbColor: scheme.primary,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: cardSurface,
      border: OutlineInputBorder(borderRadius: radius),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
    ),
  );
}
