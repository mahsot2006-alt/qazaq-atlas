import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/historical_event.dart';
import 'package:khanate_atlas/main.dart';

void main() {
  test('Every catalogue event has bilingual detailed reading and valid combined sources', () {
    expect(
      eventDetails.keys.toSet(),
      historicalEvents.map((e) => e.id).toSet(),
    );
    for (final event in historicalEvents) {
      final details = event.details!;
      for (final (ru, kk) in [
        (details.contextRu, details.contextKk),
        (details.courseRu, details.courseKk),
        (details.impactRu, details.impactKk),
      ]) {
        expect(ru.trim(), isNotEmpty, reason: event.id);
        expect(kk.trim(), isNotEmpty, reason: event.id);
        expect(ru, isNot(kk), reason: '${event.id}: untranslated section');
      }
      expect(
        event.allSources.map((s) => s.url).toSet().length,
        event.allSources.length,
      );
      for (final source in event.allSources) {
        expect(Uri.parse(source.url).scheme, 'https', reason: event.id);
      }
    }
    final esim = historicalEvents.singleWhere((e) => e.id == 'esim-1628');
    expect(esim.matchesPeriod(1628, 1628), isTrue);
    expect(esim.matchesPeriod(1645, 1645), isTrue);
    expect(esim.matchesPeriod(1630, 1630), isFalse);
    expect(esim.matchesPeriod(1646, 1646), isFalse);
    expect(esim.matchesPeriod(1645, 1645, includeUncertain: false), isFalse);
  });

  testWidgets(
    'Long event card scrolls and translates detailed sections on a small screen',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(const AtlasApp(loadTiles: false));
      await tester.pumpAndSettle();
      // Large type puts event browsing in the timeline to preserve map space.
      await tester.tap(find.byKey(const Key('view-mode')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('timeline-foundation')));
      await tester.pumpAndSettle();
      final contextText = find.byKey(const Key('reading-context'));
      final initialTop = tester.getTopLeft(contextText).dy;
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -220),
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(contextText).dy, lessThan(initialTop));
      final impact = find.byKey(const Key('reading-impact'));
      await tester.ensureVisible(impact);
      await tester.pumpAndSettle();
      expect(
        tester.widget<SelectableText>(impact).data,
        historicalEvents.first.details!.impactRu,
      );
      await tester.ensureVisible(find.text('Қазақша'));
      await tester.tap(find.text('Қазақша'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('reading-context')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SelectableText>(find.byKey(const Key('reading-context')))
            .data,
        historicalEvents.first.details!.contextKk,
      );
      expect(find.text('Алғышарттар мен қатысушылар'), findsOneWidget);
      expect(find.text('Маңызы мен салдары'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
