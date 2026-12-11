import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/historical_event.dart';
import 'package:khanate_atlas/ui/chronology_screen.dart';

void main() {
  testWidgets(
    'Embassy chronology advances from 1594 to 1595 in both languages',
    (tester) async {
      final language = ValueNotifier(false);
      addTearDown(language.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: ChronologyScreen(
            event: historicalEvents.singleWhere((e) => e.id == 'embassy-1594'),
            kazakh: language,
          ),
        ),
      );
      final stageTitle = find.byKey(const Key('stage-title'));
      await tester.scrollUntilVisible(
        stageTitle,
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
      expect(
        tester.widget<Text>(stageTitle).data,
        '1594 · Отправление посольства',
      );
      expect(find.text('Джунгарское наступление'), findsNothing);
      await tester.tap(find.byKey(const Key('next-stage')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('next-stage')));
      await tester.pump();
      expect(find.text('3 / 3'), findsOneWidget);
      expect(
        tester.widget<Text>(stageTitle).data,
        '1595 · Ответное посольство',
      );
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('next-stage')))
            .onPressed,
        isNull,
      );
      language.value = true;
      await tester.pump();
      expect(tester.widget<Text>(stageTitle).data, '1595 · Жауап елшілігі');
      await tester.tap(find.byKey(const Key('restart-chronology')));
      await tester.pump();
      expect(find.text('1 / 3'), findsOneWidget);
      expect(tester.widget<Text>(stageTitle).data, '1594 · Елшіліктің аттануы');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
