import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/historical_event.dart';
import 'package:khanate_atlas/data/historical_territories.dart';
import 'package:khanate_atlas/main.dart';
import 'package:khanate_atlas/ui/period_event_map.dart';
import 'package:khanate_atlas/ui/territory_screen.dart';

void main() {
  testWidgets(
    'Period years use sourced territory frames in all eight periods',
    (tester) async {
      final language = ValueNotifier(false);
      addTearDown(language.dispose);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (var period = 0; period < 8; period++) {
        tester.view.physicalSize = period.isEven
            ? const Size(320, 568)
            : const Size(640, 360);
        await tester.pumpWidget(
          MaterialApp(
            home: TerritoryScreen(
              key: ValueKey(period),
              kazakh: language,
              loadTiles: false,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final chip = find.byKey(Key('territory-period-$period'));
        await tester.scrollUntilVisible(
          chip,
          180,
          scrollable: find
              .descendant(
                of: find.byType(ListView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pumpAndSettle();
        await tester.tap(chip);
        await tester.pumpAndSettle();
        final map = find.byType(PeriodEventMap);
        await tester.scrollUntilVisible(
          map,
          220,
          scrollable: find
              .descendant(
                of: find.byType(ListView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pumpAndSettle();
        final expectedYear = [
          1468,
          1500,
          1522,
          1530,
          1582,
          1655,
          1723,
          1783,
        ][period];
        expect(
          tester.widget<PeriodEventMap>(map).territory,
          same(territoryForYear(expectedYear)),
        );
        expect(tester.takeException(), isNull);
      }
      // The source has no frame for the first years: never backfill a later border.
      await tester.pumpWidget(
        MaterialApp(
          home: TerritoryScreen(
            key: const ValueKey('missing'),
            kazakh: language,
            loadTiles: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final previous = find.byKey(const Key('period-year-previous'));
      await tester.scrollUntilVisible(
        previous,
        180,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(previous);
      await tester.pumpAndSettle();
      expect(find.text('Год: 1467'), findsOneWidget);
      expect(
        find.text('Для этого года реконструкция отсутствует.'),
        findsOneWidget,
      );
      language.value = true;
      await tester.pumpAndSettle();
      expect(
        find.text('Бұл жылға арналған аумақтық дерек жоқ.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Reading toolbar stays reachable at sources and copies bibliography',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.pumpWidget(const AtlasApp(loadTiles: false));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('view-mode')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('timeline-foundation')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('reading-to-sources')));
      await tester.pumpAndSettle();
      final scroll = find.byKey(const Key('event-reading-scroll'));
      expect(
        tester.getRect(scroll).overlaps(tester.getRect(find.text('Источники'))),
        isTrue,
      );
      await tester.ensureVisible(find.byKey(const Key('copy-event-sources')));
      await tester.tap(find.byKey(const Key('copy-event-sources')));
      await tester.pumpAndSettle();
      for (final source in historicalEvents.first.allSources) {
        expect(copied, contains(source.url));
      }
      // No scrolling back to the top is needed to change language or close.
      await tester.tap(find.text('Қазақша'));
      await tester.pumpAndSettle();
      expect(find.text('Оқиға туралы'), findsOneWidget);
      await tester.tap(find.byKey(const Key('reading-to-start')));
      await tester.pumpAndSettle();
      expect(
        tester
            .getRect(scroll)
            .overlaps(
              tester.getRect(
                find.descendant(of: scroll, matching: find.text('1465–1466')),
              ),
            ),
        isTrue,
      );
      await tester.tap(find.byTooltip('Жабу'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('event-reading-scroll')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
