import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/affiliated_lands.dart';
import 'package:khanate_atlas/ui/affiliated_land_layer.dart';
import 'package:latlong2/latlong.dart';

void main() {
  testWidgets(
    'Tapping a filled zone opens its dates, relationship and source',
    (tester) async {
      final land = affiliatedLandsForYear(1575).single;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FlutterMap(
              options: const MapOptions(
                initialCenter: LatLng(48.8, 53.6),
                initialZoom: 6,
              ),
              children: [
                AffiliatedLandLayer(lands: [land], kazakh: false),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final map = find.byType(FlutterMap);
      await tester.tapAt(tester.getTopLeft(map) + const Offset(8, 8));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('affiliated-land-details')), findsNothing);
      await tester.dragFrom(tester.getCenter(map), const Offset(25, 0));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('affiliated-land-details')), findsNothing);
      await tester.tapAt(tester.getCenter(map) + const Offset(25, 0));
      await tester.pumpAndSettle();
      expect(find.text(land.nameRu), findsOneWidget);
      expect(find.textContaining('1570–1580'), findsOneWidget);
      expect(find.text(land.relationRu), findsOneWidget);
      expect(find.text(land.source.title), findsOneWidget);
      expect(find.text(land.source.url), findsOneWidget);
    },
  );
}
