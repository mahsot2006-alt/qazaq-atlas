import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/historical_territories.dart';
import 'package:khanate_atlas/main.dart';
import 'package:khanate_atlas/ui/historical_territory_layer.dart';
import 'package:khanate_atlas/ui/kazakhstan_boundary_layer.dart';

void main() {
  test('Historical frames cover only their documented inclusive years', () {
    expect(territoryForYear(null), isNull);
    expect(territoryForYear(1465), isNull);
    expect(territoryForYear(1467), isNull);
    expect(territoryForYear(1783), isNotNull);
    expect(territoryForYear(1847), isNotNull);
    expect(territoryForYear(1848), isNull);
    for (var i = 0; i < historicalTerritories.length; i++) {
      final frame = historicalTerritories[i];
      expect(territoryForYear(frame.fromYear), same(frame));
      expect(territoryForYear(frame.toYear), same(frame));
      if (i > 0) {
        expect(frame.fromYear, historicalTerritories[i - 1].toYear + 1);
      }
      for (final polygon in frame.polygons) {
        for (final ring in polygon) {
          expect(ring.length, greaterThanOrEqualTo(4));
          expect(ring.first, ring.last);
          for (final point in ring) {
            expect(point.latitude, inInclusiveRange(30, 60));
            expect(point.longitude, inInclusiveRange(45, 95));
          }
        }
      }
    }
    expect(territoryForYear(1500)!.periodLabel, '1497–1501');
    expect(territoryForYear(1530)!.periodLabel, '1529–1555');
  });

  testWidgets(
    'Year slider changes territory, retains modern outline and handles missing reconstruction',
    (tester) async {
      await tester.pumpWidget(const AtlasApp(loadTiles: false));
      await tester.pumpAndSettle();
      void choose(int year) => tester
          .widget<Slider>(find.byKey(const Key('map-year-slider')))
          .onChanged!(year.toDouble());
      expect(find.byType(HistoricalTerritoryLayer), findsNothing);
      choose(1500);
      await tester.pumpAndSettle();
      final first = tester
          .widget<HistoricalTerritoryLayer>(
            find.byType(HistoricalTerritoryLayer),
          )
          .territory;
      expect(first.periodLabel, '1497–1501');
      expect(find.textContaining('срез 1497–1501'), findsOneWidget);
      expect(find.byType(KazakhstanBoundaryLayer), findsOneWidget);
      choose(1530);
      await tester.pumpAndSettle();
      final later = tester
          .widget<HistoricalTerritoryLayer>(
            find.byType(HistoricalTerritoryLayer),
          )
          .territory;
      expect(later.periodLabel, '1529–1555');
      expect(
        later.boundary.toList(),
        isNot(orderedEquals(first.boundary.toList())),
      );
      await tester.enterText(
        find.byKey(const Key('search')),
        'nothing-matches',
      );
      await tester.pumpAndSettle();
      expect(find.byType(HistoricalTerritoryLayer), findsOneWidget);
      await tester.tap(find.byKey(const Key('map-year-next')));
      await tester.pumpAndSettle();
      expect(find.text('1531'), findsOneWidget);
      expect(
        tester
            .widget<HistoricalTerritoryLayer>(
              find.byType(HistoricalTerritoryLayer),
            )
            .territory,
        same(later),
      );
      choose(1465);
      await tester.pumpAndSettle();
      expect(find.byType(HistoricalTerritoryLayer), findsNothing);
      expect(find.textContaining('1465 · нет реконструкции'), findsOneWidget);
      expect(find.byType(KazakhstanBoundaryLayer), findsOneWidget);
      await tester.tap(find.byKey(const Key('map-year-reset')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('territory-period-label')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('New map controls fit a small screen with enlarged Kazakh text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language')));
    await tester.pumpAndSettle();
    tester.widget<Slider>(find.byKey(const Key('map-year-slider'))).onChanged!(
      1519,
    );
    await tester.pumpAndSettle();
    expect(find.text('1519'), findsOneWidget);
    await tester.tap(find.byKey(const Key('filters-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('category-0')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
