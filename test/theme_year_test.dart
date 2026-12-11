import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/main.dart';
import 'package:khanate_atlas/data/historical_territories.dart';
import 'package:khanate_atlas/ui/atlas_theme.dart';
import 'package:khanate_atlas/ui/historical_territory_layer.dart';
import 'package:khanate_atlas/ui/year_navigation_bar.dart';

void main() {
  const preferences = MethodChannel('qazaq_atlas/preferences');
  testWidgets('Theme menu saves the choice and restores it on restart', (
    tester,
  ) async {
    String saved = 'system';
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      preferences,
      (call) async {
        if (call.method == 'getTheme') return saved;
        if (call.method == 'setTheme') saved = call.arguments as String;
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        preferences,
        null,
      ),
    );
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    for (final name in ['dark', 'light', 'system', 'dark']) {
      await tester.tap(find.byKey(const Key('atlas-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Тема оформления'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('theme-$name')));
      await tester.pumpAndSettle();
      expect(saved, name);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!.name,
        name,
      );
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
      Brightness.dark,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Late preference restore cannot override a manual theme choice', (
    tester,
  ) async {
    final stored = Completer<String>();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      preferences,
      (call) async {
        if (call.method == 'getTheme') return stored.future;
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        preferences,
        null,
      ),
    );
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pump();
    AtlasThemeChoice.maybeOf(tester.element(find.byType(Scaffold).first))!
        .onChanged(ThemeMode.dark);
    stored.complete('light');
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets(
    'Year playback pauses on manual changes, backgrounding and the last year',
    (tester) async {
      await tester.pumpWidget(const AtlasApp(loadTiles: false));
      await tester.pumpAndSettle();
      void choose(int year) => tester
          .widget<Slider>(find.byKey(const Key('map-year-slider')))
          .onChanged!(year.toDouble());
      await tester.tap(find.byKey(const Key('map-year-play')));
      await tester.pump(const Duration(milliseconds: 900));
      expect(
        tester.widget<YearNavigationBar>(find.byType(YearNavigationBar)).year,
        1468,
      );
      choose(1800);
      await tester.pump(const Duration(seconds: 2));
      expect(
        tester.widget<YearNavigationBar>(find.byType(YearNavigationBar)).year,
        1800,
      );
      expect(
        tester
            .widget<YearNavigationBar>(find.byType(YearNavigationBar))
            .playing,
        isFalse,
      );
      await tester.tap(find.byKey(const Key('map-year-play')));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 2));
      expect(
        tester.widget<YearNavigationBar>(find.byType(YearNavigationBar)).year,
        1800,
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      choose(1846);
      await tester.pump();
      await tester.tap(find.byKey(const Key('map-year-play')));
      await tester.pump(const Duration(milliseconds: 900));
      expect(
        tester.widget<YearNavigationBar>(find.byType(YearNavigationBar)).year,
        1847,
      );
      expect(
        tester
            .widget<YearNavigationBar>(find.byType(YearNavigationBar))
            .playing,
        isFalse,
      );
      expect(
        tester
            .widget<HistoricalTerritoryLayer>(
              find.byType(HistoricalTerritoryLayer),
            )
            .territory,
        same(territoryForYear(1847)),
      );
      choose(1465);
      await tester.pumpAndSettle();
      expect(find.byType(HistoricalTerritoryLayer), findsNothing);
      await tester.tap(find.byKey(const Key('nearest-territory-year')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<YearNavigationBar>(find.byType(YearNavigationBar)).year,
        1468,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Dark Kazakh year controls fit a narrow screen with larger text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        preferences,
        (call) async => call.method == 'getTheme' ? 'dark' : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          preferences,
          null,
        ),
      );
      await tester.pumpWidget(const AtlasApp(loadTiles: false));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('language')));
      await tester.pumpAndSettle();
      tester
          .widget<Slider>(find.byKey(const Key('map-year-slider')))
          .onChanged!(1847);
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
        Brightness.dark,
      );
      expect(find.text('1847'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
