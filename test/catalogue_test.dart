import 'support/map_markers.dart';
import 'support/filters.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/historical_event.dart';
import 'package:khanate_atlas/main.dart';

void main() {
  test('Search finds participants and details across both languages', () {
    final foundation = historicalEvents.singleWhere(
      (e) => e.id == 'foundation',
    );
    expect(foundation.matches('ЖАНИБЕК 1465'), isTrue);
    expect(foundation.matches(' 1465  ЖАНИБЕК '), isTrue);
    expect(foundation.matches('Жәнібек'), isTrue);
    expect(foundation.matches('1465 несуществующееимя'), isFalse);
    expect(foundation.matches('   '), isTrue);

    final embassy = historicalEvents.singleWhere((e) => e.id == 'embassy-1594');
    expect(embassy.matches('огнестрельном'), isTrue);
    expect(embassy.matches('оқ-дәрілі'), isTrue);
    expect(embassy.matches('1594 огнестрельном'), isTrue);
    final aqtaban = historicalEvents.singleWhere((e) => e.id == 'aqtaban');
    expect(aqtaban.matches('разобщённостью'), isTrue);
    expect(aqtaban.matches('разобщенностью'), isTrue);
  });

  test(
    'Disputed dates match possible years and unknown places have no marker',
    () {
      final tauke = historicalEvents.singleWhere((e) => e.id == 'tauke-1680');
      expect(tauke.overlaps(1662, 1662), isTrue);
      expect(tauke.overlaps(1680, 1680), isTrue);
      expect(tauke.overlaps(1700, 1700), isFalse);
      expect(tauke.showOnMap, isFalse);
      expect(tauke.displayDate(false), startsWith('≈'));
    },
  );

  test('Event catalogue has stable identifiers, dates and sources', () {
    expect(
      historicalEvents.map((e) => e.id).toSet().length,
      historicalEvents.length,
    );
    for (final event in historicalEvents) {
      expect(event.endYear ?? event.year, greaterThanOrEqualTo(event.year));
      expect(event.sources, isNotEmpty);
      expect(event.titleRu, isNotEmpty);
      expect(event.titleKk, isNotEmpty);
      for (final source in event.sources) {
        expect(Uri.parse(source.url).scheme, 'https');
      }
    }
  });

  testWidgets('Related events outside Kazakhstan are hidden by default', (
    tester,
  ) async {
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('search')), '1594');
    await tester.pumpAndSettle();
    expect(mapMarkerFor('embassy-1594'), findsNothing);
    await openFilters(tester);
    final toggle = find.byKey(const Key('outside-filter'));
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(mapMarkerFor('embassy-1594'), findsOneWidget);
    expect(find.byKey(const Key('event-embassy-1594')), findsOneWidget);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(mapMarkerFor('embassy-1594'), findsNothing);
  });

  testWidgets('Tragic events have their own category', (tester) async {
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    await openFilters(tester);
    final category = find.byKey(const Key('category-4'));
    await tester.ensureVisible(category);
    await tester.tap(category);
    await tester.pumpAndSettle();
    expect(mapMarkerFor('aqtaban'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('event-aqtaban')),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.byKey(const Key('event-aqtaban')), findsOneWidget);
    expect(mapMarkerFor('orbulak'), findsNothing);
    expect(mapMarkerFor('foundation'), findsNothing);
  });
}
