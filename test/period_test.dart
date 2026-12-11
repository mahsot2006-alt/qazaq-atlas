import 'support/map_markers.dart';
import 'support/filters.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/historical_event.dart';
import 'package:khanate_atlas/main.dart';

void main() {
  testWidgets(
    'Year picker applies one year, cancels edits and resets both views',
    (tester) async {
      await tester.pumpWidget(const AtlasApp(loadTiles: false));
      await tester.pumpAndSettle();
      await openFilters(tester);
      await tester.tap(find.byKey(const Key('period-filter')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('period-from')), '1643');
      await tester.enterText(find.byKey(const Key('period-to')), '1643');
      await tester.tap(find.byKey(const Key('period-apply')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('year-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('year-next')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('year-value'))).data,
        '1644',
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(mapMarkerFor('orbulak'), findsOneWidget);

      await tester.tap(find.byKey(const Key('year-filter')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('year-value'))).data,
        '1643',
      );
      await tester.tap(find.byKey(const Key('year-next')));
      await tester.tap(find.byKey(const Key('apply-year')));
      await tester.pumpAndSettle();
      expect(mapMarkerFor('orbulak'), findsNothing);
      expect(find.text('1644–1644'), findsOneWidget);
      await tester.tap(find.byKey(const Key('view-mode')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('timeline-orbulak')), findsNothing);
      await tester.tap(find.byKey(const Key('year-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('all-years')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('timeline-foundation')), findsOneWidget);
      expect(find.text('Период'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'Approximate dates can be excluded without losing known event intervals',
    () {
      final law = historicalEvents.singleWhere((e) => e.id == 'kasym-law');
      expect(law.matchesPeriod(1599, 1599), isTrue);
      expect(law.matchesPeriod(1599, 1599, includeUncertain: false), isFalse);
      expect(
        historicalEvents.first.matchesPeriod(
          1466,
          1466,
          includeUncertain: false,
        ),
        isTrue,
      );
    },
  );

  testWidgets('Approximate-date switch affects list and timeline together', (
    tester,
  ) async {
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('search')), 'Қасым ханның');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('event-kasym-law')), findsOneWidget);
    expect(mapMarkerFor('kasym-law'), findsNothing);
    await openFilters(tester);
    final approximate = find.byKey(const Key('uncertain-filter'));
    await tester.ensureVisible(approximate);
    await tester.tap(approximate);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('event-kasym-law')), findsNothing);
    await tester.tap(find.byKey(const Key('view-mode')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('timeline-kasym-law')), findsNothing);
    await tester.ensureVisible(approximate);
    await tester.tap(approximate);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('timeline-kasym-law')), findsOneWidget);
  });

  test('Period includes both ends of multi-year events', () {
    final foundation = historicalEvents.first;
    expect(foundation.overlaps(1466, 1466), isTrue);
    expect(foundation.overlaps(1467, null), isFalse);
    expect(foundation.overlaps(null, 1464), isFalse);
    expect(foundation.overlaps(null, null), isTrue);
    expect(
      historicalEvents
          .firstWhere((e) => e.id == 'orbulak')
          .overlaps(1643, 1643),
      isTrue,
    );
  });

  testWidgets('Period filters map and list, then resets', (tester) async {
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    await openFilters(tester);
    await tester.tap(find.byKey(const Key('period-filter')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('period-from')), '1466');
    await tester.enterText(find.byKey(const Key('period-to')), '1466');
    await tester.tap(find.byKey(const Key('period-apply')));
    await tester.pumpAndSettle();
    expect(find.text('1466–1466'), findsOneWidget);
    expect(mapMarkerFor('foundation'), findsOneWidget);
    expect(mapMarkerFor('orbulak'), findsNothing);
    expect(find.byKey(const Key('event-orbulak')), findsNothing);
    await openFilters(tester);
    await tester.tap(find.byKey(const Key('period-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('period-reset')));
    await tester.pumpAndSettle();
    expect(mapMarkerFor('orbulak'), findsOneWidget);
    expect(find.text('Период'), findsOneWidget);
  });

  testWidgets('Reversed period is rejected and cancel keeps prior filter', (
    tester,
  ) async {
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    await openFilters(tester);
    await tester.tap(find.byKey(const Key('period-filter')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('period-from')), '1700');
    await tester.enterText(find.byKey(const Key('period-to')), '1400');
    await tester.tap(find.byKey(const Key('period-apply')));
    await tester.pumpAndSettle();
    expect(find.text('Конец раньше начала'), findsOneWidget);
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(find.text('Период'), findsOneWidget);
    expect(mapMarkerFor('foundation'), findsOneWidget);
    expect(mapMarkerFor('orbulak'), findsOneWidget);
  });
}
