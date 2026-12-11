import 'support/map_markers.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/historical_event.dart';
import 'package:khanate_atlas/main.dart';
import 'package:khanate_atlas/ui/chronology_screen.dart';

void main() {
  testWidgets('Changing playback speed preserves position and paused state', (
    tester,
  ) async {
    final language = ValueNotifier(false);
    addTearDown(language.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ChronologyScreen(event: historicalEvents.first, kazakh: language),
      ),
    );
    await tester.tap(find.byKey(const Key('playback-speed')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckedPopupMenuItem<double>, '0.5×'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('playback-speed')),
        matching: find.text('0.5×'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('play-chronology')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 7));
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('play-chronology')));
    await tester.pump();
    final position = tester
        .widget<Slider>(find.byKey(const Key('chronology-slider')))
        .value;
    await tester.tap(find.byKey(const Key('playback-speed')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckedPopupMenuItem<double>, '1.5×'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('playback-speed')),
        matching: find.text('1.5×'),
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 7));
    expect(
      tester.widget<Slider>(find.byKey(const Key('chronology-slider'))).value,
      position,
    );
    await tester.tap(find.byKey(const Key('play-chronology')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('2 / 3'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('Card opens chronology and back returns to map', (tester) async {
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    await openMapEvent(tester, 'foundation');
    final button = find.byKey(const Key('open-chronology'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byType(ChronologyScreen), findsOneWidget);
    expect(find.byKey(const Key('stage-number')), findsOneWidget);
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('search')), findsOneWidget);
  });

  testWidgets('Playback advances, pauses, seeks, completes and restarts', (
    tester,
  ) async {
    final language = ValueNotifier(false);
    addTearDown(language.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ChronologyScreen(event: historicalEvents.first, kazakh: language),
      ),
    );
    expect(find.byKey(const Key('play-chronology')), findsOneWidget);
    await tester.tap(find.byKey(const Key('play-chronology')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 7));
    expect(find.text('2 / 3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('play-chronology')));
    await tester.pump();
    final paused = tester
        .widget<Slider>(find.byKey(const Key('chronology-slider')))
        .value;
    await tester.pump(const Duration(seconds: 7));
    expect(
      tester.widget<Slider>(find.byKey(const Key('chronology-slider'))).value,
      paused,
    );
    await tester.tap(find.byKey(const Key('next-stage')));
    await tester.pump();
    expect(find.text('3 / 3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('restart-chronology')));
    await tester.pump();
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('play-chronology')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 19));
    expect(find.text('3 / 3'), findsOneWidget);
    expect(find.text('Смотреть'), findsOneWidget);
    language.value = true;
    await tester.pump();
    expect(find.text('Көру'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Small screen chronology scrolls without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final language = ValueNotifier(true);
    addTearDown(language.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ChronologyScreen(event: historicalEvents.first, kazakh: language),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('next-stage')), findsOneWidget);
    await tester.tap(find.byKey(const Key('next-stage')));
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
