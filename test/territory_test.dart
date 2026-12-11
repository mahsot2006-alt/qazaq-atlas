import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/ui/territory_screen.dart';
import 'package:khanate_atlas/main.dart';
import 'package:khanate_atlas/ui/territory_reference_map.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:khanate_atlas/ui/period_event_map.dart';
import 'package:khanate_atlas/data/historical_event.dart';
import 'package:khanate_atlas/ui/kazakhstan_boundary_layer.dart';

void main() {
  testWidgets(
    'Period map opens located events and does not invent missing places',
    (tester) async {
      HistoricalEvent? selected;
      final events = historicalEvents
          .where((e) => !e.outsideKazakhstan && e.overlaps(1458, 1500))
          .toList();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: PeriodEventMap(
                events: events,
                kazakh: false,
                loadTiles: false,
                onSelect: (event) => selected = event,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('period-marker-foundation')), findsOneWidget);
      expect(find.byType(KazakhstanBoundaryLayer), findsOneWidget);
      expect(find.byType(PolygonLayer), findsOneWidget);
      await tester.tap(find.byKey(const Key('period-marker-foundation')));
      expect(selected?.id, 'foundation');
      final unlocated = historicalEvents
          .where((e) => !e.showOnMap)
          .take(2)
          .toList();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: PeriodEventMap(
                key: const ValueKey('unlocated'),
                events: unlocated,
                kazakh: true,
                loadTiles: false,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('орны әлі анықталмаған'), findsOneWidget);
      expect(
        tester.widget<MarkerLayer>(find.byType(MarkerLayer)).markers,
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Reference map shows landmarks and the modern Kazakhstan outline',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: TerritoryReferenceMap(kazakh: false, loadTiles: false),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.byType(KazakhstanBoundaryLayer), findsOneWidget);
      expect(find.byType(PolygonLayer), findsOneWidget);
      expect(find.text('Улытау'), findsOneWidget);
      expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Opening a period clears old search and shows its events', (
    tester,
  ) async {
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('search')), '9999');
    await tester.tap(find.byKey(const Key('territory-mode')));
    await tester.pumpAndSettle();
    final open = find.byKey(const Key('explore-territory-period'));
    await tester.scrollUntilVisible(
      open,
      300,
      scrollable: find
          .descendant(
            of: find.byType(TerritoryScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(open);
    await tester.pumpAndSettle();
    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(find.text('1458–1500'), findsOneWidget);
    expect(find.byKey(const Key('timeline-foundation')), findsOneWidget);
    expect(find.byKey(const Key('timeline-orbulak')), findsNothing);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('search')))
          .controller!
          .text,
      isEmpty,
    );
  });

  testWidgets('Territory periods keep their source page and follow language', (
    tester,
  ) async {
    final language = ValueNotifier(false);
    addTearDown(language.dispose);
    await tester.pumpWidget(
      MaterialApp(home: TerritoryScreen(kazakh: language, loadTiles: false)),
    );
    await tester.tap(find.byKey(const Key('territory-period-2')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Ослабление ханства'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(TerritoryScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Ослабление ханства'), findsOneWidget);
    expect(find.text('Рисунок 7 · страница 53'), findsOneWidget);
    language.value = true;
    await tester.pumpAndSettle();
    expect(find.text('Хандықтың әлсіреуі'), findsOneWidget);
    expect(find.text('Сурет 7 · 53-бет'), findsOneWidget);
  });
}
