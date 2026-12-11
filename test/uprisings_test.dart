import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/chronology.dart';
import 'package:khanate_atlas/data/historical_event.dart';
import 'package:khanate_atlas/ui/chronology_screen.dart';

void main() {
  test(
    'New events have readings, source-linked chapters and no fabricated pins',
    () {
      for (final event in uprisingEvents) {
        expect(event.details, isNotNull, reason: event.id);
        expect(event.showOnMap, isFalse, reason: event.id);
        final steps = eventChronologies[event.id]!;
        expect(steps.length, greaterThanOrEqualTo(2));
        for (final step in steps) {
          expect(step.date, isNotEmpty);
          expect(step.textRu, isNotEmpty);
          expect(step.textKk, isNotEmpty);
          expect(step.sources, isNotEmpty);
          expect(
            step.sources.every((s) => event.sources.any((e) => e.url == s.url)),
            isTrue,
          );
        }
      }
      expect(catalogueMaxYear, 1847);
      expect(
        historicalEvents
            .singleWhere((e) => e.id == 'isatay-1836')
            .matches('Махамбет'),
        isTrue,
      );
      expect(
        kenesaryChronology.last.areaRu,
        contains('вне нынешнего Казахстана'),
      );
      expect(
        kenesaryChronology[2].latitude,
        0,
        reason: 'No invented election site',
      );
    },
  );

  testWidgets(
    'Isatay chronology advances dates and keeps evidence in both languages',
    (tester) async {
      final kk = ValueNotifier(false);
      addTearDown(kk.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: ChronologyScreen(
            event: historicalEvents.singleWhere((e) => e.id == 'isatay-1836'),
            kazakh: kk,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('scene-date')), findsOneWidget);
      expect(find.text('1836'), findsWidgets);
      await tester.tap(find.byKey(const Key('story-sources')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Институт истории'), findsWidgets);
      await tester.tap(find.text('Понятно'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('next-stage')));
      await tester.pumpAndSettle();
      expect(find.text('1837'), findsWidgets);
      await tester.tap(find.byKey(const Key('next-stage')));
      await tester.pumpAndSettle();
      expect(find.text('Поражение у Тастобе'), findsWidgets);
      kk.value = true;
      await tester.pumpAndSettle();
      expect(find.text('Тастөбедегі жеңіліс'), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
