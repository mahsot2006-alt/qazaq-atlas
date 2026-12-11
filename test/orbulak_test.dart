import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/historical_event.dart';
import 'package:khanate_atlas/ui/chronology_screen.dart';
import 'package:khanate_atlas/ui/source_story_scene.dart';
import 'package:khanate_atlas/ui/chronology_theater.dart';

void main() {
  testWidgets(
    'Theater uses the field view in landscape and preserves playback controls',
    (tester) async {
      tester.view.physicalSize = const Size(640, 360);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final language = ValueNotifier(false);
      final playback = AnimationController(
        vsync: tester,
        duration: const Duration(seconds: 48),
      );
      final event = historicalEvents.singleWhere((e) => e.id == 'orbulak');
      await tester.pumpWidget(
        MaterialApp(
          home: ChronologyTheater(
            event: event,
            kazakh: language,
            playback: playback,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('theater-close')), findsOneWidget);
      expect(find.byKey(const Key('scene-area')), findsOneWidget);
      expect(
        tester.getBottomRight(find.byType(SourceStoryScene)).dy,
        lessThan(
          tester.getTopLeft(find.byKey(const Key('theater-progress'))).dy,
        ),
        reason: 'The whole timeline must remain above playback controls',
      );
      expect(
        tester.getRect(find.byKey(const Key('theater-progress'))).top,
        greaterThan(280),
        reason: 'Playback controls must stay below the battlefield',
      );
      await tester.tap(find.byKey(const Key('theater-next')));
      await tester.pumpAndSettle();
      expect(playback.value, closeTo(1 / 10, .0001));
      await tester.tap(find.byKey(const Key('theater-play')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(playback.value, greaterThan(1 / 10));
      await tester.tap(find.byKey(const Key('theater-play')));
      await tester.pump();
      final stopped = playback.value;
      await tester.pump(const Duration(seconds: 1));
      expect(playback.value, stopped);
      language.value = true;
      await tester.pumpAndSettle();
      expect(find.text('Жетісу · Орбұлақтың жалпы өңірі'), findsOneWidget);
      tester.view.physicalSize = const Size(320, 568);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('theater-play')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      playback.dispose();
      language.dispose();
    },
  );

  testWidgets(
    'Orbulak shows sourced regions and chapters without invented troop positions',
    (tester) async {
      Future<void> showScene(
        int stage,
        double progress, {
        bool kazakh = false,
      }) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                height: 240,
                child: SourceStoryScene(
                  eventId: 'orbulak',
                  stage: stage,
                  progress: progress,
                  kazakh: kazakh,
                ),
              ),
            ),
          ),
        ),
      );
      await showScene(0, 0);
      expect(find.text('1643'), findsOneWidget);
      expect(find.textContaining('Archaeology.kz'), findsOneWidget);
      expect(find.byKey(const Key('orbulak-advance')), findsNothing);
      await showScene(0, .3);
      expect(find.text('Джунгарское наступление'), findsOneWidget);
      await showScene(1, .5);
      expect(find.text('Связь с союзниками'), findsOneWidget);
      await showScene(9, 1, kazakh: true);
      expect(find.text('Нәтиже және тарихи жад'), findsOneWidget);
      expect(find.text('Жетісу · Орбұлақтың жалпы өңірі'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Orbulak uses its own scenario rather than the foundation scenario',
    (tester) async {
      final language = ValueNotifier(false);
      addTearDown(language.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: ChronologyScreen(
            event: historicalEvents.firstWhere(
              (event) => event.id == 'orbulak',
            ),
            kazakh: language,
          ),
        ),
      );
      expect(find.text('Джунгарское наступление'), findsWidgets);
      expect(find.text('Противостояние Абулхаиру'), findsNothing);
      await tester.tap(find.byKey(const Key('next-stage')));
      await tester.pump();
      expect(find.text('2 / 10'), findsOneWidget);
      await tester.tap(find.byKey(const Key('next-stage')));
      await tester.pump();
      expect(find.text('3 / 10'), findsOneWidget);
      language.value = true;
      await tester.pump();
      expect(find.text('Көру'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
