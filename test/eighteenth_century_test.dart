import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/historical_event.dart';
import 'package:khanate_atlas/main.dart';
import 'package:khanate_atlas/ui/chronology_screen.dart';

void main() {
  test('Alternative battle years remain searchable by period', () {
    for (final (id, first, last) in [
      ('bulanty', 1726, 1727),
      ('anyrakai', 1729, 1730),
    ]) {
      final event = historicalEvents.singleWhere((e) => e.id == id);
      expect(event.matchesPeriod(first, first), isTrue);
      expect(event.matchesPeriod(last, last), isTrue);
      expect(event.matchesPeriod(first - 1, first - 1), isFalse);
      expect(event.matchesPeriod(last + 1, last + 1), isFalse);
      expect(
        event.matchesPeriod(first, last, includeUncertain: false),
        isFalse,
      );
      expect(event.showOnMap, isFalse);
    }
  });

  testWidgets('Unlocated battle is available without a false map marker', (
    tester,
  ) async {
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('search')), 'Булантинская');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('event-bulanty')), findsOneWidget);
    expect(find.byKey(const Key('marker-bulanty')), findsNothing);
    await tester.tap(find.byKey(const Key('event-bulanty')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('раскопки погребений не подтвердили'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    '1731 diplomacy progresses through all stages in both languages',
    (tester) async {
      final language = ValueNotifier(false);
      addTearDown(language.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: ChronologyScreen(
            event: historicalEvents.singleWhere(
              (e) => e.id == 'abulkhair-oath-1731',
            ),
            kazakh: language,
          ),
        ),
      );
      final title = find.byKey(const Key('stage-title'));
      await tester.scrollUntilVisible(
        title,
        150,
        scrollable: find.descendant(
          of: find.byKey(const Key('chronology-scroll')),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Scrollable &&
                axisDirectionToAxis(w.axisDirection) == Axis.vertical,
          ),
        ),
      );
      expect(tester.widget<Text>(title).data, '1730 · Обращение Абулхаира');
      await tester.tap(find.byKey(const Key('next-stage')));
      await tester.pump();
      expect(tester.widget<Text>(title).data, '1731 · Грамота и посольство');
      language.value = true;
      await tester.pump();
      expect(tester.widget<Text>(title).data, '1731 · Грамота және елшілік');
      await tester.tap(find.byKey(const Key('next-stage')));
      await tester.pump();
      expect(
        tester.widget<Text>(title).data,
        '1731 · Ант беру және келіспеушіліктер',
      );
      expect(tester.takeException(), isNull);
    },
  );
}
