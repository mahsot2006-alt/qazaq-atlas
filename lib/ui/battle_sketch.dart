import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/chronology.dart';
import '../data/historical_event.dart';
import 'source_story_scene.dart';
import 'historical_terrain.dart';
import 'historical_symbols.dart';
import 'story_direction.dart';

String? battleSketchFor(String id, int stage) => switch (id) {
  'orbulak' || 'tastobe-1837' || 'akbulak-1838' => id,
  'isatay-1836' when stage == 2 => 'tastobe-1837',
  'isatay-1836' when stage == 5 => 'akbulak-1838',
  _ => null,
};

class BattleSketch extends StatefulWidget {
  const BattleSketch({
    super.key,
    required this.eventId,
    required this.stage,
    required this.progress,
    required this.kazakh,
  });
  final String eventId;
  final int stage;
  final double progress;
  final bool kazakh;
  @override
  State<BattleSketch> createState() => _BattleSketchState();
}

class _BattleSketchState extends State<BattleSketch> {
  final _transform = TransformationController();
  bool? _schematic;
  String tr(String ru, String kk) => widget.kazakh ? kk : ru;
  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _explanation(String profile) {
    final terrain =
        storyTerrains[profile == 'orbulak'
            ? 'orbulak'
            : profile == 'tastobe-1837'
            ? 'tastobe'
            : 'akbulak']!;
    final event = historicalEvents.singleWhere((e) => e.id == profile);
    final sources = {
      for (final s in [...event.allSources, ?terrain.source]) s.url: s,
    }.values;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          tr('Как читать реконструкцию', 'Реконструкцияны қалай оқу керек'),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tr(
                  'Это учебная модель, а не точная запись боя. Рельеф, положение групп, стрелки, освещение и длительность фаз условные. Знак ≈ означает приблизительную оценку. Значки не соответствуют числу воинов.',
                  'Бұл ұрыстың дәл жазбасы емес, оқу моделі. Жер бедері, топтардың орны, бағыттар, жарық және кезең ұзақтығы шартты. ≈ белгісі мәліметтің шамамен берілгенін білдіреді. Белгілер жауынгерлер санына сәйкес келмейді.',
                ),
              ),
              if (profile == 'orbulak') ...[
                const SizedBox(height: 12),
                Text(
                  tr(
                    'В распространённых изложениях: отряд Жангира ≈600, союзные силы ≈20 тыс. Оценки джунгарского войска расходятся: встречаются 10–15 тыс. и традиционные 50 тыс. Эти числа не установлены точно. Деление на три дня и точные потери здесь не утверждаются.',
                    'Кең тараған баяндауларда Жәңгір жасағы ≈600, одақтас күштер ≈20 мың деп көрсетіледі. Жоңғар әскері 10–15 мың немесе дәстүрлі 50 мың деп бағаланады. Бұл сандар нақты анықталмаған. Үш күнге бөлу және дәл шығындар мұнда бекітілмейді.',
                  ),
                ),
              ],
              const SizedBox(height: 16),
              for (final source in sources)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SelectableText(
                    '${source.title}\n${source.url}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr('Понятно', 'Түсінікті')),
          ),
        ],
      ),
    );
  }

  void _zoom(double factor) {
    final scale = (_transform.value.getMaxScaleOnAxis() * factor).clamp(
      1.0,
      3.0,
    );
    _transform.value = Matrix4.identity()..scaleByDouble(scale, scale, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final profile = battleSketchFor(widget.eventId, widget.stage)!;
    final orbulak = profile == 'orbulak';
    final count = eventChronologies[widget.eventId]!.length;
    final phase = (widget.progress * count - widget.stage).clamp(0.0, 1.0);
    final t = Curves.easeInOut.transform(phase);
    final field =
        _schematic ?? (!orbulak || (widget.stage >= 2 && widget.stage < 9));
    final combined = widget.eventId == 'isatay-1836';
    final battleStage = orbulak
        ? widget.stage
        : combined
        ? (phase < .75 ? 4 : 8)
        : profile == 'tastobe-1837'
        ? [3, 5, 4, 8, 9][widget.stage]
        : [3, 4, 5, 8][widget.stage];
    final motion = combined && battleStage == 8
        ? Curves.easeInOut.transform(((phase - .75) / .25).clamp(0.0, 1.0))
        : t;
    final frame = BattleFrame.at(
      battleStage,
      motion,
      orbulak: orbulak,
      profile: profile,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ColoredBox(
        color: const Color(0xff152c3c),
        child: Column(
          children: [
            SizedBox(
              height: 42,
              child: LayoutBuilder(
                builder: (context, box) => Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        key: const Key('reconstruction-info'),
                        onPressed: () => _explanation(profile),
                        icon: const Icon(Icons.info_outline, size: 16),
                        label: Text(
                          tr('≈ Реконструкция', '≈ Реконструкция'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xfff4d393),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                      ),
                    ),
                    IconButton(
                      key: const Key('battle-plan-toggle'),
                      onPressed: () => setState(() => _schematic = !field),
                      tooltip: field
                          ? tr('Общая карта', 'Жалпы карта')
                          : tr('Схема боя', 'Ұрыс сызбасы'),
                      icon: Icon(
                        field ? Icons.public : Icons.account_tree_outlined,
                        size: 20,
                      ),
                      color: Colors.white,
                    ),
                    if (field && box.maxWidth >= 360) ...[
                      IconButton(
                        key: const Key('battle-zoom-out'),
                        onPressed: () => _zoom(1 / 1.3),
                        tooltip: tr('Уменьшить схему', 'Сызбаны кішірейту'),
                        icon: const Icon(Icons.remove, size: 18),
                        color: Colors.white,
                      ),
                      IconButton(
                        key: const Key('battle-zoom-in'),
                        onPressed: () => _zoom(1.3),
                        tooltip: tr('Увеличить схему', 'Сызбаны үлкейту'),
                        icon: const Icon(Icons.add, size: 18),
                        color: Colors.white,
                      ),
                    ],
                    if (field)
                      IconButton(
                        key: const Key('battle-reset'),
                        onPressed: () => _transform.value = Matrix4.identity(),
                        tooltip: tr(
                          'Сбросить масштаб',
                          'Масштабты қалпына келтіру',
                        ),
                        icon: const Icon(Icons.center_focus_strong, size: 18),
                        color: Colors.white,
                      ),
                  ],
                ),
              ),
            ),
            if (field)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 5),
                child: Row(
                  children: [
                    Text(
                      eventChronologies[widget.eventId]![widget.stage]
                          .displayDate(widget.kazakh),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xffe7c470),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        eventChronologies[widget.eventId]![widget.stage].title(
                          widget.kazakh,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xffdce8ef),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (field)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    widget.kazakh
                        ? storyTerrains[profile == 'orbulak'
                                  ? 'orbulak'
                                  : profile == 'tastobe-1837'
                                  ? 'tastobe'
                                  : 'akbulak']!
                              .kk
                        : storyTerrains[profile == 'orbulak'
                                  ? 'orbulak'
                                  : profile == 'tastobe-1837'
                                  ? 'tastobe'
                                  : 'akbulak']!
                              .ru,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xffbacbbf),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: field
                  ? InteractiveViewer(
                      transformationController: _transform,
                      minScale: 1,
                      maxScale: 3,
                      boundaryMargin: const EdgeInsets.all(60),
                      child: LayoutBuilder(
                        builder: (context, box) => Transform.scale(
                          alignment: orbulak
                              ? const Alignment(-.26, .04)
                              : Alignment(
                                  profile == 'tastobe-1837' ? -.3 : .25,
                                  .4,
                                ),
                          scale: orbulak
                              ? frame.camera
                              : 1 + .09 * math.sin(math.pi * motion),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              RepaintBoundary(
                                child: CustomPaint(
                                  painter: _FieldPainter(
                                    frame: frame,
                                    stage: battleStage,
                                    phase: motion,
                                    mountain: orbulak,
                                    terrainKey: profile == 'orbulak'
                                        ? 'orbulak'
                                        : profile == 'tastobe-1837'
                                        ? 'tastobe'
                                        : 'akbulak',
                                    kazakh: widget.kazakh,
                                    fontFamily: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.fontFamily,
                                    profile: profile,
                                  ),
                                ),
                              ),
                              _force(
                                box,
                                frame.defence,
                                const Color(0xff49c9bd),
                                tr(
                                  orbulak ? 'Жангир · ≈600' : 'Повстанцы',
                                  orbulak ? 'Жәңгір · ≈600' : 'Көтерілісшілер',
                                ),
                                'battle-defence',
                                Icons.shield_outlined,
                              ),
                              _force(
                                box,
                                frame.attack,
                                const Color(0xffef9270),
                                tr(
                                  orbulak ? 'Силы Батура' : 'Правит. войска',
                                  orbulak ? 'Батыр күштері' : 'Үкімет әскері',
                                ),
                                'battle-attack',
                                Icons.flag_outlined,
                              ),
                              if (orbulak && battleStage >= 3)
                                _force(
                                  box,
                                  frame.mobile,
                                  const Color(0xff79a9e5),
                                  tr('Подвижная группа', 'Қозғалмалы топ'),
                                  'battle-mobile',
                                  Icons.navigation_outlined,
                                ),
                              if (orbulak && battleStage >= 7)
                                _force(
                                  box,
                                  frame.allies,
                                  const Color(0xffe7c470),
                                  tr(
                                    'Союзники · ≈20 тыс.',
                                    'Одақтастар · ≈20 мың',
                                  ),
                                  'battle-allies',
                                  Icons.groups_outlined,
                                ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : SourceStoryScene(
                      eventId: widget.eventId,
                      stage: widget.stage,
                      progress: widget.progress,
                      kazakh: widget.kazakh,
                    ),
            ),
            if (field)
              SizedBox(
                height: 26,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: [
                      _legend(
                        tr(
                          orbulak ? 'Жангир ≈600' : 'Повстанцы',
                          orbulak ? 'Жәңгір ≈600' : 'Көтерілісшілер',
                        ),
                        const Color(0xff49c9bd),
                      ),
                      _legend(
                        tr(
                          orbulak ? 'Батур' : 'Правит. войска',
                          orbulak ? 'Батыр' : 'Үкімет әскері',
                        ),
                        const Color(0xffef9270),
                      ),
                      if (orbulak && battleStage >= 3)
                        _legend(
                          tr('Манёвр', 'Маневр'),
                          const Color(0xff79a9e5),
                        ),
                      if (orbulak && battleStage >= 7)
                        _legend(
                          tr('Помощь ≈20 тыс.', 'Көмек ≈20 мың'),
                          const Color(0xffe7c470),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _force(
    BoxConstraints box,
    Offset point,
    Color color,
    String label,
    String key,
    IconData icon,
  ) {
    final mode =
        key == 'battle-attack' &&
            battleSketchFor(widget.eventId, widget.stage) == 'tastobe-1837' &&
            (widget.eventId == 'isatay-1836' || widget.stage >= 2)
        ? 'cannon'
        : 'riders';
    return Positioned(
      left: (point.dx * box.maxWidth - 24).clamp(
        0.0,
        math.max(0, box.maxWidth - 48),
      ),
      top: (point.dy * box.maxHeight - 21).clamp(
        3.0,
        math.max(3, box.maxHeight - 42),
      ),
      width: 48,
      height: 42,
      child: Semantics(
        label: label,
        child: Tooltip(
          message: label,
          child: CustomPaint(
            key: Key(key),
            painter: HistoricalUnitPainter(
              mode,
              color,
              phase: widget.progress,
              opposing: key == 'battle-defence' && widget.eventId == 'orbulak',
            ),
          ),
        ),
      ),
    );
  }

  Widget _legend(String title, Color color) => Padding(
    padding: const EdgeInsets.only(right: 14),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 7, color: color),
        const SizedBox(width: 5),
        Text(title, style: TextStyle(fontSize: 10, color: color)),
      ],
    ),
  );
}

class BattleFrame {
  const BattleFrame(
    this.defence,
    this.attack,
    this.mobile,
    this.allies,
    this.camera,
  );
  final Offset defence, attack, mobile, allies;
  final double camera;
  factory BattleFrame.at(
    int stage,
    double t, {
    required bool orbulak,
    String? profile,
  }) {
    if (!orbulak && profile != null) {
      final river = profile == 'akbulak-1838';
      if (stage >= 9) {
        return const BattleFrame(
          Offset(.13, .77),
          Offset(.44, .61),
          Offset(.75, .74),
          Offset(.18, .8),
          1,
        );
      }
      if (!river && stage == 5) {
        return BattleFrame(
          Offset(.35 + .11 * t, .6 - .08 * t),
          Offset(.76 - .05 * t, .4),
          const Offset(.75, .74),
          const Offset(.18, .8),
          1,
        );
      }
      final defence = stage == 8
          ? Offset((river ? .42 : .35) - .22 * t, .6 + .17 * t)
          : Offset(river ? .42 : .35, .6);
      final attack = stage < 4
          ? Offset(.84 - .08 * t, river ? .3 : .35)
          : stage < 8
          ? Offset(
              .76 - .20 * (stage == 4 ? t : 1),
              .35 + .14 * (stage == 4 ? t : 1),
            )
          : Offset(.56 - .12 * t, .49 + .12 * t);
      return BattleFrame(
        defence,
        attack,
        const Offset(.75, .74),
        const Offset(.18, .8),
        1,
      );
    }

    final defence = !orbulak && stage == 8
        ? Offset(.37 - .22 * t, .51 + .10 * t)
        : const Offset(.37, .51);
    final attack = stage < 4
        ? Offset(.83 - t * .07, .48)
        : stage == 4
        ? Offset(.76 - t * .22, .48)
        : stage < 8
        ? const Offset(.54, .48)
        : stage == 8
        ? Offset(.54 + t * (orbulak ? .32 : -.10), .48)
        : const Offset(.86, .48);
    Offset curve(Offset a, Offset b, Offset c) =>
        a * ((1 - t) * (1 - t)) + b * (2 * (1 - t) * t) + c * (t * t);
    final mobile = stage == 5
        ? curve(
            const Offset(.27, .73),
            const Offset(.58, .84),
            const Offset(.61, .46),
          )
        : stage == 6
        ? Offset(.61 - .34 * t, .46 + .27 * t)
        : const Offset(.27, .73);
    final allies = stage == 7
        ? curve(
            const Offset(.08, .88),
            const Offset(.10, .63),
            const Offset(.32, .62),
          )
        : const Offset(.32, .62);
    final zoom = stage == 2
        ? 1 + .10 * t
        : stage >= 3 && stage < 7
        ? 1.10
        : stage == 7
        ? 1.10 - .10 * t
        : 1.0;
    return BattleFrame(defence, attack, mobile, allies, orbulak ? zoom : 1);
  }
}

class _FieldPainter extends CustomPainter {
  const _FieldPainter({
    required this.frame,
    required this.stage,
    required this.phase,
    required this.mountain,
    required this.terrainKey,
    required this.kazakh,
    required this.fontFamily,
    required this.profile,
  });
  final BattleFrame frame;
  final int stage;
  final double phase;
  final bool mountain, kazakh;
  final String terrainKey, profile;
  final String? fontFamily;
  @override
  void paint(Canvas canvas, Size size) {
    final night = mountain && stage == 6
        ? .24 * math.sin(phase * math.pi)
        : 0.0;
    HistoricalTerrain(
      terrainKey,
      kazakh: kazakh,
      fontFamily: fontFamily,
      light: 1 - night,
    ).paint(canvas, size);
    Offset at(Offset p) => Offset(p.dx * size.width, p.dy * size.height);
    if (mountain && stage >= 3) {
      final defence = at(frame.defence);
      final cover = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: defence,
          width: math.max(30, size.width * .09),
          height: math.max(34, size.height * .25),
        ),
        const Radius.circular(8),
      );
      canvas.drawRRect(cover, Paint()..color = const Color(0x1f49c9bd));
      canvas.drawRRect(
        cover,
        Paint()
          ..color = const Color(0x9049c9bd)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
    if (!mountain && stage >= 4) {
      final first = BattleFrame.at(stage, 0, orbulak: false, profile: profile),
          end = stage == 8 || (profile == 'tastobe-1837' && stage == 5)
              ? frame.defence
              : frame.attack;
      final start = stage == 8 || (profile == 'tastobe-1837' && stage == 5)
          ? first.defence
          : first.attack;
      _arrow(
        canvas,
        at(start),
        at(Offset.lerp(start, end, .5)!),
        at(end),
        stage == 8 ? const Color(0xff286f70) : const Color(0xffad5238),
        1,
      );
    }
    if (!mountain && profile == 'tastobe-1837' && stage == 4) {
      final atGun = at(frame.attack),
          pulse = math.sin(phase * math.pi * 6).abs();
      canvas.drawCircle(
        atGun - const Offset(16, 5),
        3 + pulse * 6,
        Paint()..color = const Color(0xffffd989).withValues(alpha: pulse * .65),
      );
      canvas.drawCircle(
        atGun - Offset(20 + phase * 24, phase * 14),
        5 + phase * 10,
        Paint()..color = const Color(0xffeee4d1).withValues(alpha: .22),
      );
    }
    if (mountain && (stage == 4 || stage == 5)) {
      _arrow(
        canvas,
        at(const Offset(.84, .48)),
        at(const Offset(.60, .48)),
        at(const Offset(.46, .48)),
        const Color(0xffef9270),
        phase,
      );
      for (var i = 0; i < 5; i++) {
        final pulse = (phase * 2 + i * .18) % 1;
        final smoke = Offset(
          size.width * (.45 + .10 * pulse),
          size.height * (.46 - .07 * i),
        );
        canvas.drawCircle(
          smoke,
          3 + pulse * 8,
          Paint()..color = Colors.white.withValues(alpha: (1 - pulse) * .09),
        );
      }
    }
    if (mountain && stage == 5) {
      _arrow(
        canvas,
        at(const Offset(.27, .73)),
        at(const Offset(.58, .84)),
        at(const Offset(.61, .46)),
        const Color(0xff79a9e5),
        phase,
      );
    }
    if (mountain && stage == 7) {
      _arrow(
        canvas,
        at(const Offset(.08, .88)),
        at(const Offset(.10, .63)),
        at(const Offset(.32, .62)),
        const Color(0xffe7c470),
        phase,
      );
    }
    if (mountain && stage == 8) {
      _arrow(
        canvas,
        at(mountain ? const Offset(.54, .48) : const Offset(.37, .51)),
        at(mountain ? const Offset(.74, .50) : const Offset(.22, .65)),
        at(mountain ? const Offset(.90, .48) : const Offset(.13, .66)),
        mountain ? const Color(0xffef9270) : const Color(0xff49c9bd),
        phase,
      );
    }
  }

  void _arrow(
    Canvas canvas,
    Offset start,
    Offset bend,
    Offset end,
    Color color,
    double progress,
  ) {
    if ((end - start).distance < .1) return;
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(bend.dx, bend.dy, end.dx, end.dy);
    final metric = path.computeMetrics().first;
    final length = metric.length * (.2 + .8 * progress);
    final ink = Paint()
      ..color = color.withValues(alpha: .8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (double d = 0; d < length; d += 11) {
      canvas.drawPath(metric.extractPath(d, math.min(d + 6, length)), ink);
    }
    final tangent = metric.getTangentForOffset(length);
    if (tangent != null) {
      final angle = math.atan2(tangent.vector.dy, tangent.vector.dx),
          tip = tangent.position;
      canvas.drawPath(
        Path()
          ..moveTo(
            tip.dx - 8 * math.cos(angle - .5),
            tip.dy - 8 * math.sin(angle - .5),
          )
          ..lineTo(tip.dx, tip.dy)
          ..lineTo(
            tip.dx - 8 * math.cos(angle + .5),
            tip.dy - 8 * math.sin(angle + .5),
          ),
        ink,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FieldPainter old) =>
      old.stage != stage ||
      old.phase != phase ||
      old.mountain != mountain ||
      old.terrainKey != terrainKey ||
      old.kazakh != kazakh ||
      old.fontFamily != fontFamily;
}
