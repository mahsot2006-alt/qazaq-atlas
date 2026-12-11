import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/chronology.dart';
import 'package:khanate_atlas/ui/battle_sketch.dart';

void main() {
  test(
    'Every chapter can be selected without floating point boundary skips',
    () {
      for (final count in [2, 3, 6, 10]) {
        for (var i = 0; i < count; i++) {
          expect(chronologyStage(i / count, count), i);
        }
        expect(chronologyStage(1, count), count - 1);
      }
      expect(battleSketchFor('isatay-1836', 2), 'tastobe-1837');
      expect(battleSketchFor('isatay-1836', 5), 'akbulak-1838');
      expect(battleSketchFor('syrym-1783', 0), isNull);
      expect(
        BattleFrame.at(8, 1, orbulak: false).defence.dx,
        lessThan(BattleFrame.at(8, 0, orbulak: false).defence.dx),
        reason: 'At Tastobe and Akbulak the rebels withdraw',
      );
      expect(
        BattleFrame.at(8, 1, orbulak: true).attack.dx,
        greaterThan(BattleFrame.at(8, 0, orbulak: true).attack.dx),
        reason: 'The Orbulak model has the attackers withdraw',
      );
    },
  );

  testWidgets('Attack and flank groups move; estimates remain explained', (
    tester,
  ) async {
    Future<void> show(int stage, double progress) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 640,
              height: 280,
              child: BattleSketch(
                eventId: 'orbulak',
                stage: stage,
                progress: progress,
                kazakh: false,
              ),
            ),
          ),
        ),
      ),
    );
    await show(4, .4);
    final start = tester.getTopLeft(find.byKey(const Key('battle-attack')));
    final defence = tester.getTopLeft(find.byKey(const Key('battle-defence')));
    await show(4, .48);
    expect(
      tester.getTopLeft(find.byKey(const Key('battle-attack'))).dx,
      lessThan(start.dx),
    );
    expect(tester.getTopLeft(find.byKey(const Key('battle-defence'))), defence);
    await show(5, .5);
    final flank = tester.getTopLeft(find.byKey(const Key('battle-mobile')));
    await show(5, .58);
    expect(
      (tester.getTopLeft(find.byKey(const Key('battle-mobile'))) - flank)
          .distance,
      greaterThan(30),
    );
    await show(7, .72);
    expect(find.byKey(const Key('battle-allies')), findsOneWidget);
    await tester.tap(find.byKey(const Key('reconstruction-info')));
    await tester.pumpAndSettle();
    expect(find.textContaining('10–15 тыс.'), findsOneWidget);
    expect(
      find.textContaining('Значки не соответствуют числу воинов'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Map toggle, zoom and reset work on small screens in both languages',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 640,
                height: 280,
                child: BattleSketch(
                  eventId: 'orbulak',
                  stage: 4,
                  progress: .45,
                  kazakh: false,
                ),
              ),
            ),
          ),
        ),
      );
      final before = tester
          .getSize(find.byKey(const Key('battle-defence')))
          .width;
      // Transformations change visual bounds rather than the layout dimensions.
      final initial = tester.getTopLeft(find.byKey(const Key('battle-attack')));
      await tester.tap(find.byKey(const Key('battle-zoom-in')));
      await tester.pump();
      expect(
        tester.getTopLeft(find.byKey(const Key('battle-attack'))),
        isNot(initial),
      );
      await tester.tap(find.byKey(const Key('battle-reset')));
      await tester.pump();
      expect(
        tester.getTopLeft(find.byKey(const Key('battle-attack'))),
        initial,
      );
      expect(
        tester.getSize(find.byKey(const Key('battle-defence'))).width,
        before,
      );
      await tester.tap(find.byKey(const Key('battle-plan-toggle')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('scene-area')), findsOneWidget);
      await tester.tap(find.byKey(const Key('battle-plan-toggle')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('battle-attack')), findsOneWidget);
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                height: 220,
                child: BattleSketch(
                  eventId: 'akbulak-1838',
                  stage: 1,
                  progress: .8,
                  kazakh: true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('battle-defence')), findsOneWidget);
      expect(find.byKey(const Key('reconstruction-info')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
