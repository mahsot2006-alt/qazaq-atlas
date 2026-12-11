import 'support/map_markers.dart';
import 'support/filters.dart';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:khanate_atlas/data/kazakhstan_boundary.dart';
import 'package:khanate_atlas/main.dart';
import 'package:khanate_atlas/ui/kazakhstan_boundary_layer.dart';

bool insideKazakhstan(LatLng point) => kazakhstanBoundary.any((ring) {
  var inside = false;
  for (int i = 0, j = ring.length - 1; i < ring.length; j = i++) {
    final a = ring[i], b = ring[j];
    if ((a.latitude > point.latitude) != (b.latitude > point.latitude) &&
        point.longitude <
            (b.longitude - a.longitude) *
                    (point.latitude - a.latitude) /
                    (b.latitude - a.latitude) +
                a.longitude) {
      inside = !inside;
    }
  }
  return inside;
});

void main() {
  test('Country geometry contains Kazakhstan cities and excludes nearby foreign cities', () {
    for (final ring in kazakhstanBoundary) {
      expect(ring.length, greaterThanOrEqualTo(4));
      expect(ring.first, ring.last);
      for (final point in ring) {
        expect(point.latitude, inInclusiveRange(40, 56));
        expect(point.longitude, inInclusiveRange(46, 88));
      }
    }
    for (final city in [
      const LatLng(51.17, 71.43),
      const LatLng(43.25, 76.9),
      const LatLng(43.3, 68.27),
    ]) {
      expect(insideKazakhstan(city), isTrue);
    }
    for (final city in [
      const LatLng(55.75, 37.62),
      const LatLng(42.87, 74.6),
      const LatLng(55.03, 82.92),
    ]) {
      expect(insideKazakhstan(city), isFalse);
    }
  });

  testWidgets(
    'Modern country outline survives empty results, year and outside filters without tiles',
    (tester) async {
      await tester.pumpWidget(const AtlasApp(loadTiles: false));
      await tester.pumpAndSettle();
      final initial = tester
          .widget<PolygonLayer>(
            find.descendant(
              of: find.byType(KazakhstanBoundaryLayer),
              matching: find.byType(PolygonLayer),
            ),
          )
          .polygons;
      expect(find.byType(KazakhstanBoundaryLayer), findsOneWidget);
      await tester.enterText(find.byKey(const Key('search')), '9999');
      await tester.pumpAndSettle();
      expect(find.byType(KazakhstanBoundaryLayer), findsOneWidget);
      expect(
        tester
            .widget<PolygonLayer>(
              find.descendant(
                of: find.byType(KazakhstanBoundaryLayer),
                matching: find.byType(PolygonLayer),
              ),
            )
            .polygons,
        same(initial),
      );

      await openFilters(tester);
      await tester.tap(find.byKey(const Key('period-filter')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('period-from')), '1643');
      await tester.enterText(find.byKey(const Key('period-to')), '1643');
      await tester.tap(find.byKey(const Key('period-apply')));
      await tester.pumpAndSettle();
      expect(find.byType(KazakhstanBoundaryLayer), findsOneWidget);
      await tester.tap(find.byTooltip('Очистить'));
      await tester.pumpAndSettle();
      expect(mapMarkerFor('orbulak'), findsOneWidget);
      await openFilters(tester);
      final outside = find.byKey(const Key('outside-filter'));
      await tester.ensureVisible(outside);
      await tester.pumpAndSettle();
      await tester.tap(outside);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<PolygonLayer>(
              find.descendant(
                of: find.byType(KazakhstanBoundaryLayer),
                matching: find.byType(PolygonLayer),
              ),
            )
            .polygons,
        same(initial),
      );
      await tester.tap(find.byKey(const Key('language')));
      await tester.pumpAndSettle();
      expect(
        find.text('Орындар шамамен берілген · өңірлерге шолу'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
