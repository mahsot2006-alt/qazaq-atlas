import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/chronology.dart';
import 'package:khanate_atlas/ui/battle_sketch.dart';
import 'package:khanate_atlas/ui/chronology_scene.dart';
import 'package:khanate_atlas/ui/major_story_scene.dart';
import 'package:khanate_atlas/ui/story_direction.dart';

void main() {
  test(
    'Every event has its own complete staging; tracks stay in the viewport',
    () {
      expect(storyShots.keys.toSet(), majorStoryActions.keys.toSet());
      final compositions = <String>{};
      for (final entry in storyShots.entries) {
        expect(
          entry.value.length,
          eventChronologies[entry.key]!.length,
          reason: entry.key,
        );
        compositions.add(
          entry.value
              .map((s) => '${s.setting}/${s.first}/${s.second}/${s.symbol}')
              .join('|'),
        );
        for (final shot in entry.value) {
          expect(storyTerrains.containsKey(shot.setting), isTrue);
          for (final t in [0.0, .2, .5, .8, 1.0]) {
            for (final track in [shot.first, shot.second]) {
              final at = shot.at(track, t);
              expect(at.dx, inInclusiveRange(0, 1));
              expect(at.dy, inInclusiveRange(0, 1));
            }
          }
        }
      }
      expect(
        compositions.length,
        storyShots.length,
        reason: 'No two events reuse an entire storyboard',
      );
      expect(storyTerrains['orbulak']!.form, Landform.gorge);
      expect(storyTerrains['bulanty']!.rivers.length, 2);
      expect(storyTerrains['naryn']!.form, Landform.dunes);
      expect(storyTerrains['tobolsk']!.sites.single.kind, 'woodfort');
      expect(storyTerrains['taukeLaw']!.form, Landform.interior);
    },
  );

  test(
    'Friendly gathering is not an encounter with the enemy; retreats differ',
    () {
      for (final id in ['bulanty', 'anyrakai']) {
        expect(shotFor(id, 1).supporting, isTrue);
        expect(StoryFrame.forEvent(id, 1, .5).showCouncil, isFalse);
      }
      final shaibani0 = StoryFrame.forEvent('shaibani-1510', 3, 0),
          shaibani1 = StoryFrame.forEvent('shaibani-1510', 3, 1);
      expect(shaibani1.first, shaibani0.first);
      expect(shaibani1.second.dx, greaterThan(shaibani0.second.dx));
      final tauekel0 = StoryFrame.forEvent('tauekel-1598', 3, 0),
          tauekel1 = StoryFrame.forEvent('tauekel-1598', 3, 1);
      expect(tauekel1.first.dx, lessThan(tauekel0.first.dx));
      for (final profile in ['tastobe-1837', 'akbulak-1838']) {
        expect(
          BattleFrame.at(8, 1, orbulak: false, profile: profile).defence.dx,
          lessThan(
            BattleFrame.at(8, 0, orbulak: false, profile: profile).defence.dx,
          ),
        );
      }
      expect(shotFor('envoy-1595', 0).setting, 'moscow');
      expect(shotFor('embassy-1594', 0).setting, 'letterRoad');
    },
  );

  testWidgets(
    'All chapter boundaries paint on a narrow screen, including zero-length traces',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final entry in eventChronologies.entries) {
        for (var stage = 0; stage < entry.value.length; stage++) {
          for (final t in [0.0, .999999]) {
            await tester.pumpWidget(
              MaterialApp(
                home: Scaffold(
                  body: Center(
                    child: SizedBox(
                      height: 240,
                      child: ChronologyScene(
                        eventId: entry.key,
                        stage: stage,
                        progress: (stage + t) / entry.value.length,
                        kazakh: true,
                        title: entry.value[stage].titleKk,
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pump();
            expect(
              tester.takeException(),
              isNull,
              reason: '${entry.key}/$stage/$t',
            );
          }
        }
      }
    },
  );

  testWidgets(
    'A new chapter reveals its own landscape and resets an old crop',
    (tester) async {
      Future<void> show(int stage) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 700,
              height: 330,
              child: MajorStoryScene(
                eventId: 'isatay-1836',
                stage: stage,
                progress: (stage + .5) / 6,
                kazakh: false,
              ),
            ),
          ),
        ),
      );
      await show(0);
      await tester.tap(find.byKey(const Key('story-zoom-in')));
      final viewer = tester.widget<InteractiveViewer>(
        find.byType(InteractiveViewer),
      );
      expect(
        viewer.transformationController!.value.getMaxScaleOnAxis(),
        greaterThan(1),
      );
      expect(find.textContaining('Нарынские пески'), findsOneWidget);
      await show(3);
      await tester.pump();
      expect(viewer.transformationController!.value.getMaxScaleOnAxis(), 1);
      expect(find.textContaining('декабре 1837'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
