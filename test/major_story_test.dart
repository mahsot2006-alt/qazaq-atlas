import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/chronology.dart';
import 'package:khanate_atlas/data/historical_event.dart';
import 'package:khanate_atlas/ui/chronology_scene.dart';
import 'package:khanate_atlas/ui/major_story_scene.dart';

void main() {
  test(
    'All non-regional events and two major regional battles have chronologies',
    () {
      final regionalIds = regionalEvents.map((e) => e.id).toSet();
      for (final event in historicalEvents.where(
        (e) =>
            !regionalIds.contains(e.id) ||
            e.id == 'sairam-1684' ||
            e.id == 'akmola-1838',
      )) {
        final steps = eventChronologies[event.id];
        expect(steps, isNotNull, reason: event.id);
        expect(steps!.length, greaterThanOrEqualTo(2));
        for (final step in steps) {
          expect(step.titleRu, isNotEmpty);
          expect(step.titleKk, isNotEmpty);
          expect(step.textRu, isNotEmpty);
          expect(step.textKk, isNotEmpty);
          expect({...event.allSources, ...step.sources}, isNotEmpty);
        }
      }
      for (final id in majorStoryActions.keys) {
        expect(
          majorStoryActions[id]!.length,
          eventChronologies[id]!.length,
          reason: id,
        );
      }
      expect(eventChronologies.length, 31);
    },
  );

  test('Different scenes move the documented side and preserve a stationary opponent', () {
    final start = StoryFrame.forEvent('shaibani-1510', 3, 0);
    final end = StoryFrame.forEvent('shaibani-1510', 3, 1);
    expect(end.first, start.first);
    expect(end.second.dx, greaterThan(start.second.dx));
    final tauekel = StoryFrame.forEvent('tauekel-1598', 3, 1);
    expect(tauekel.first.dx, lessThan(start.first.dx));
    expect(tauekel.second, StoryFrame.forEvent('tauekel-1598', 3, 0).second);
    expect(StoryFrame.forEvent('abylai-1771', 1, 1).showCouncil, isTrue);
    expect(
      StoryFrame.forEvent('abylai-1743', 1, 0).first,
      StoryFrame.forEvent('abylai-1743', 1, 1).first,
    );
    expect(
      StoryFrame.forEvent('abylai-1743', 3, 1).first.dx,
      lessThan(StoryFrame.forEvent('abylai-1743', 3, 0).first.dx),
    );
  });

  testWidgets('Every chapter renders in both languages on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final entry in majorStoryActions.entries) {
      final steps = eventChronologies[entry.key]!;
      for (var stage = 0; stage < steps.length; stage++) {
        for (final kk in [false, true]) {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    height: 230,
                    child: ChronologyScene(
                      eventId: entry.key,
                      stage: stage,
                      progress: (stage + .8) / steps.length,
                      kazakh: kk,
                      title: steps[stage].title(kk),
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
            reason: '${entry.key}/$stage/$kk',
          );
        }
      }
    }
  });

  testWidgets('Sources, warning, scale and reset remain usable', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 700,
            height: 350,
            child: MajorStoryScene(
              eventId: 'anyrakai',
              stage: 2,
              progress: .55,
              kazakh: false,
            ),
          ),
        ),
      ),
    );
    final viewer = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    await tester.tap(find.byKey(const Key('story-zoom-in')));
    expect(
      viewer.transformationController!.value.getMaxScaleOnAxis(),
      greaterThan(1),
    );
    await tester.tap(find.byKey(const Key('story-reset')));
    expect(viewer.transformationController!.value.getMaxScaleOnAxis(), 1);
    await tester.tap(find.byKey(const Key('story-sources')));
    await tester.pumpAndSettle();
    expect(find.text('Об этой реконструкции'), findsOneWidget);
    expect(find.textContaining('не обозначают численность'), findsOneWidget);
    expect(
      find.textContaining('https://e-history.kz/media/scorm/100/text/text.htm'),
      findsOneWidget,
    );
  });
}
