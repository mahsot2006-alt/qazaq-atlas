import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/chronology.dart';
import '../data/historical_event.dart';
import 'story_direction.dart';
import 'historical_terrain.dart';
import 'historical_symbols.dart';

const _teal = Color(0xff49c9bd),
    _gold = Color(0xffedc77d),
    _coral = Color(0xffef9270);

class MajorStoryScene extends StatefulWidget {
  const MajorStoryScene({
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
  State<MajorStoryScene> createState() => _MajorStorySceneState();
}

class _MajorStorySceneState extends State<MajorStoryScene> {
  final _transform = TransformationController();
  String tr(String ru, String kk) => widget.kazakh ? kk : ru;
  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant MajorStoryScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.eventId != widget.eventId ||
        oldWidget.stage != widget.stage) {
      _transform.value = Matrix4.identity();
    }
  }

  void _sources(HistoricalEvent event, ChronologyStep step) {
    final sources = {
      for (final s in [
        ...event.allSources,
        ...step.sources,
        ?storyTerrains[shotFor(widget.eventId, widget.stage).setting]!.source,
      ])
        s.url: s,
    };
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('Об этой реконструкции', 'Бұл реконструкция туралы')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(
                  'Последовательность основана на исторических материалах. Движение, рельеф, стоянки, взаимное положение участников и скорость — условная авторская иллюстрация, а не точная запись событий. Значки не обозначают численность. Стрелки на схеме не являются проверенными географическими маршрутами.',
                  'Оқиғалар реті тарихи материалдарға негізделген. Қозғалыс, жер бедері, қоныстар, қатысушылардың өзара орны және жылдамдық — оқиғалардың дәл жазбасы емес, автордың шартты көрнекілігі. Белгілер әскер санын білдірмейді. Сызбадағы бағыттар нақты анықталған тарихи жолдарды білдірмейді.',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                tr(
                  'Фон показывает приблизительный тип местности и историческую среду. Это не точный план того времени. Внутренние сцены и рукописные символы — иллюстрация; подлинная рукопись законов не воспроизводится.',
                  'Фон жер бедерінің шамамен түрі мен тарихи ортаны көрсетеді. Бұл сол кезеңнің дәл жоспары емес. Ішкі көріністер мен қолжазба белгілері — көрнекілік; заңдардың түпнұсқа қолжазбасы бейнеленбейді.',
                ),
              ),
              const SizedBox(height: 12),
              Text(event.note(widget.kazakh)),
              const SizedBox(height: 12),
              for (final s in sources.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SelectableText(
                    '${s.title}\n${s.url}',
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

  @override
  Widget build(BuildContext context) {
    final event = historicalEvents.singleWhere((e) => e.id == widget.eventId);
    final steps = eventChronologies[widget.eventId]!;
    final step = steps[widget.stage];
    final action = storyActionFor(widget.eventId, widget.stage);
    final phase = (widget.progress * steps.length - widget.stage).clamp(
      0.0,
      1.0,
    );
    final t = Curves.easeInOut.transform(phase);
    final frame = StoryFrame.forEvent(widget.eventId, widget.stage, t);
    // Frame the geography of each story while retaining manual pan and zoom.
    final camera = switch (widget.eventId) {
      'kenesary-1837' when widget.stage == 2 => (1 + .19 * t, Alignment.center),
      'kenesary-1837' when widget.stage == 4 => (
        1.12,
        Alignment(-.8 + 1.6 * t, .18),
      ),
      'isatay-1836' when widget.stage == 3 => (
        1.15,
        Alignment(-.75 + 1.5 * t, .3 - .55 * t),
      ),
      'anyrakai' when widget.stage == 0 => (
        1.16 - .16 * t,
        const Alignment(0, -.48),
      ),
      _ => (1.0, Alignment.center),
    };
    final originalCast = _cast(event, widget.kazakh, widget.stage);
    final supporting = shotFor(widget.eventId, widget.stage).supporting;
    final cast = (
      originalCast.$1,
      supporting
          ? tr('Подходящие отряды', 'Жақындаған жасақтар')
          : originalCast.$2,
    );
    final secondColor = supporting ? const Color(0xff7e9dca) : _coral;
    final military =
        action == StoryAction.clash || action == StoryAction.retreat;
    final icon = switch (action) {
      StoryAction.migrate || StoryAction.crisis => Icons.family_restroom,
      StoryAction.law || StoryAction.elect => Icons.groups_outlined,
      StoryAction.captive => Icons.lock_outline,
      StoryAction.release => Icons.person_outline,
      StoryAction.negotiate => Icons.mail_outline,
      StoryAction.memory => Icons.flag_outlined,
      _ => Icons.groups_outlined,
    };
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
                        key: const Key('story-sources'),
                        onPressed: () => _sources(event, step),
                        icon: const Icon(Icons.info_outline, size: 16),
                        label: Text(
                          tr('≈ Реконструкция', '≈ Реконструкция'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11),
                        ),
                        style: TextButton.styleFrom(foregroundColor: _gold),
                      ),
                    ),
                    if (box.maxWidth >= 420) ...[
                      IconButton(
                        key: const Key('story-zoom-out'),
                        tooltip: tr('Уменьшить', 'Кішірейту'),
                        color: Colors.white,
                        icon: const Icon(Icons.remove, size: 18),
                        onPressed: () => _zoom(1 / 1.3),
                      ),
                      IconButton(
                        key: const Key('story-zoom-in'),
                        tooltip: tr('Увеличить', 'Үлкейту'),
                        color: Colors.white,
                        icon: const Icon(Icons.add, size: 18),
                        onPressed: () => _zoom(1.3),
                      ),
                    ],
                    IconButton(
                      key: const Key('story-reset'),
                      tooltip: tr(
                        'Сбросить масштаб',
                        'Масштабты қалпына келтіру',
                      ),
                      color: Colors.white,
                      icon: const Icon(Icons.center_focus_strong, size: 18),
                      onPressed: () => _transform.value = Matrix4.identity(),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Flexible(
                    flex: 2,
                    child: Text(
                      step.date.isEmpty || step.date == event.displayDate(false)
                          ? event.displayDate(widget.kazakh)
                          : step.displayDate(widget.kazakh),
                      key: const Key('scene-date'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: _gold),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: Text(
                      step.title(widget.kazakh),
                      key: const Key('story-chapter'),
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
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 3, 12, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.kazakh
                      ? storyTerrains[shotFor(
                              widget.eventId,
                              widget.stage,
                            ).setting]!
                            .kk
                      : storyTerrains[shotFor(
                              widget.eventId,
                              widget.stage,
                            ).setting]!
                            .ru,
                  key: const Key('story-geography'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xffc0cbbd),
                  ),
                ),
              ),
            ),
            Expanded(
              child: InteractiveViewer(
                transformationController: _transform,
                minScale: 1,
                maxScale: 3,
                child: LayoutBuilder(
                  builder: (context, box) => ClipRect(
                    child: Transform.scale(
                      scale: camera.$1,
                      alignment: camera.$2,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CustomPaint(
                            painter: _StoryPainter(
                              action,
                              t,
                              frame,
                              widget.eventId,
                              widget.stage,
                              widget.kazakh,
                              Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.fontFamily,
                            ),
                          ),
                          if (widget.eventId == 'anyrakai' && widget.stage == 4)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: Align(
                                  alignment: const Alignment(0, -.6),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: const Color(0xf0213540),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 5,
                                      ),
                                      child: Text(
                                        tr('1729 или 1730', '1729 немесе 1730'),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          _actor(
                            box,
                            frame.first,
                            _teal,
                            icon,
                            cast.$1,
                            'story-first',
                            military,
                          ),
                          if (frame.showSecond)
                            _actor(
                              box,
                              frame.second,
                              secondColor,
                              military
                                  ? Icons.shield_outlined
                                  : Icons.groups_outlined,
                              cast.$2,
                              'story-second',
                              military,
                            ),
                          if (frame.showCouncil)
                            _actor(
                              box,
                              Offset(
                                shotFor(widget.eventId, widget.stage).centre.$1,
                                shotFor(widget.eventId, widget.stage).centre.$2,
                              ),
                              _gold,
                              action == StoryAction.law
                                  ? Icons.menu_book
                                  : action == StoryAction.elect
                                  ? Icons.workspace_premium_outlined
                                  : Icons.handshake_outlined,
                              tr('Совет / решение', 'Кеңес / шешім'),
                              'story-council',
                              false,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 29,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    _legend(cast.$1, _teal),
                    if (frame.showSecond) _legend(cast.$2, secondColor),
                    if (frame.showCouncil)
                      _legend(tr('Общее решение', 'Ортақ шешім'), _gold),
                    Text(
                      tr('Схема · позиции условные', 'Сызба · орындар шартты'),
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                      ),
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

  void _zoom(double ratio) {
    final scale = (_transform.value.getMaxScaleOnAxis() * ratio).clamp(
      1.0,
      3.0,
    );
    _transform.value = Matrix4.identity()..scaleByDouble(scale, scale, 1, 1);
  }

  Widget _legend(String label, Color color) => Padding(
    padding: const EdgeInsets.only(right: 14),
    child: Row(
      children: [
        Icon(Icons.circle, color: color, size: 7),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(fontSize: 10, color: color)),
      ],
    ),
  );

  String _symbolFor(String key) {
    final shot = shotFor(widget.eventId, widget.stage),
        action = storyActionFor(widget.eventId, widget.stage);
    if (key == 'story-council') {
      return action == StoryAction.law
          ? 'scroll'
          : action == StoryAction.elect
          ? 'felt'
          : 'council';
    }
    if (key == 'story-second') {
      return ['letter', 'scroll', 'felt', 'council'].contains(shot.symbol)
          ? 'delegate'
          : 'riders';
    }
    return ['scroll', 'felt'].contains(shot.symbol) ? 'delegate' : shot.symbol;
  }

  Widget _actor(
    BoxConstraints box,
    Offset at,
    Color color,
    IconData icon,
    String label,
    String key,
    bool military,
  ) => Positioned(
    left: (box.maxWidth * at.dx - 22).clamp(
      0.0,
      math.max(0, box.maxWidth - 44),
    ),
    top: (box.maxHeight * at.dy - 22).clamp(
      0.0,
      math.max(0, box.maxHeight - 44),
    ),
    width: 44,
    height: 44,
    child: Semantics(
      label: label,
      child: Tooltip(
        message: label,
        child: CustomPaint(
          key: Key(key),
          painter: HistoricalUnitPainter(
            _symbolFor(key),
            color,
            phase:
                (widget.progress * eventChronologies[widget.eventId]!.length -
                        widget.stage)
                    .clamp(0.0, 1.0),
            opposing:
                key == 'story-second' &&
                !shotFor(widget.eventId, widget.stage).supporting,
          ),
        ),
      ),
    ),
  );
}

(String, String) _cast(HistoricalEvent event, bool kk, int stage) {
  String tr(String ru, String kz) => kk ? kz : ru;
  if (event.id == 'foundation') {
    return switch (stage) {
      0 => (
        tr('Керей и Жанибек', 'Керей мен Жәнібек'),
        tr('Власть Абулхаира', 'Әбілқайыр билігі'),
      ),
      1 => (
        tr('Переселенцы', 'Қоныс аударушылар'),
        tr('Есен-Буга · Могулистан', 'Есенбұға · Моғолстан'),
      ),
      _ => (
        tr('Правители нового ханства', 'Жаңа хандық билеушілері'),
        tr('Казахские объединения', 'Қазақ бірлестіктері'),
      ),
    };
  }
  if (event.id == 'embassy-1594' && stage == 2) {
    return (
      tr('Ответное посольство', 'Жауап елшілігі'),
      tr('Тауекель', 'Тәуекел'),
    );
  }
  return switch (event.id) {
    'shaibani-1510' => (
      tr('Силы Касыма', 'Қасымның күштері'),
      tr('Силы Шайбани', 'Шайбанидің күштері'),
    ),
    'tauekel-1598' => (
      tr('Силы Тауекеля', 'Тәуекелдің күштері'),
      tr('Бухара', 'Бұхара'),
    ),
    'bulanty' || 'anyrakai' => (
      tr('Казахские силы', 'Қазақ күштері'),
      tr('Джунгарские силы', 'Жоңғар күштері'),
    ),
    'aqtaban' => (
      tr('Переселенцы', 'Қоныс аударушылар'),
      tr('Затронутые поселения', 'Зардап шеккен қоныстар'),
    ),
    'foundation' => (
      tr('Керей и Жанибек', 'Керей мен Жәнібек'),
      tr('Могулистан', 'Моғолстан'),
    ),
    'abylai-1743' => (
      tr('Абылай', 'Абылай'),
      tr('Джунгарская сторона', 'Жоңғар жағы'),
    ),
    'syrym-1783' => (
      tr('Участники движения', 'Қозғалыс қатысушылары'),
      tr('Ханская и имперская власть', 'Хандық және империялық билік'),
    ),
    'kenesary-1837' || 'akmola-1838' => (
      tr('Силы Кенесары', 'Кенесарының күштері'),
      tr('Противостоящие силы', 'Қарсы күштер'),
    ),
    'isatay-1836' => (
      tr('Исатай и Махамбет', 'Исатай мен Махамбет'),
      tr('Ханская администрация', 'Хан әкімшілігі'),
    ),
    'kasym-period' => (
      tr('Касым', 'Қасым'),
      tr('Родовые объединения', 'Рулық бірлестіктер'),
    ),
    'haknazar-period' => (
      tr('Хакназар', 'Хақназар'),
      tr('Соседние объединения', 'Көрші бірлестіктер'),
    ),
    'esim-1628' => (
      tr('Есим · память', 'Есім · тарихи жад'),
      tr('Наследие правления', 'Билік мұрасы'),
    ),
    'tauke-1680' => (
      tr('Тауке', 'Тәуке'),
      tr('Бии и султаны', 'Билер мен сұлтандар'),
    ),
    'abylai-1771' => (
      tr('Абылай', 'Абылай'),
      tr('Представители жузов', 'Жүз өкілдері'),
    ),
    'kasym-law' => (
      tr('Нормы при Касыме', 'Қасым тұсындағы нормалар'),
      tr('Общины', 'Қауымдар'),
    ),
    'esim-law' => (
      tr('Нормы при Есиме', 'Есім тұсындағы нормалар'),
      tr('Общины', 'Қауымдар'),
    ),
    'zheti-zhargy' => (
      tr('Бии', 'Билер'),
      tr('Тауке и представители родов', 'Тәуке және ру өкілдері'),
    ),
    'dzungar-1635' => (
      tr('Ойратские объединения', 'Ойрат бірлестіктері'),
      tr('Власть Джунгарии', 'Жоңғария билігі'),
    ),
    'embassy-1594' => (
      tr('Посольство Тауекеля', 'Тәуекел елшілігі'),
      tr('Московский двор', 'Мәскеу сарайы'),
    ),
    'envoy-1595' => (
      tr('Ответное посольство', 'Жауап елшілігі'),
      tr('Тауекель', 'Тәуекел'),
    ),
    'tauke-letter-1687' => (
      tr('Посланники Тауке', 'Тәуке елшілері'),
      tr('Пограничная администрация', 'Шекара әкімшілігі'),
    ),
    'tobolsk-1697' => (
      tr('Посольство Ташима', 'Тәшім елшілігі'),
      tr('Тобольская администрация', 'Тобыл әкімшілігі'),
    ),
    'abylai-1778' => (
      tr('Переписка об Абылае', 'Абылай туралы хат алмасу'),
      tr('Российская администрация', 'Ресей әкімшілігі'),
    ),
    'abulkhair-oath-1731' => (
      tr('Абулхаир и сторонники', 'Әбілқайыр мен жақтастары'),
      tr('Миссия Тевкелева', 'Тевкелев миссиясы'),
    ),
    'kenesary-khan-1841' => (
      tr('Кенесары', 'Кенесары'),
      tr('Участники съезда', 'Жиынға қатысушылар'),
    ),
    'sairam-1684' => (
      tr('Защитники Сайрама', 'Сайрам қорғаушылары'),
      tr('Джунгарские силы', 'Жоңғар күштері'),
    ),
    _ when event.kind == EventKind.diplomacy => (
      tr('Посланники', 'Елшілер'),
      tr('Принимающая сторона', 'Қабылдаушы жақ'),
    ),
    _ when event.kind == EventKind.society => (
      tr('Представители общин', 'Қауым өкілдері'),
      tr('Хан и совет', 'Хан мен кеңес'),
    ),
    _ when event.kind == EventKind.battle => (
      tr('Защитники', 'Қорғаушылар'),
      tr('Наступающие', 'Шабуылдаушылар'),
    ),
    _ => (
      tr('Участники события', 'Оқиға қатысушылары'),
      tr('Представители власти', 'Билік өкілдері'),
    ),
  };
}

class StoryFrame {
  const StoryFrame(
    this.first,
    this.second, {
    this.showSecond = true,
    this.showCouncil = false,
  });
  final Offset first, second;
  final bool showSecond, showCouncil;
  factory StoryFrame.forEvent(String eventId, int stage, double phase) {
    final shot = shotFor(eventId, stage),
        action = storyActionFor(eventId, stage);
    return StoryFrame(
      shot.at(shot.first, phase),
      shot.at(shot.second, phase),
      showSecond: ![StoryAction.migrate, StoryAction.memory].contains(action),
      showCouncil: [
        StoryAction.negotiate,
        StoryAction.council,
        StoryAction.law,
        StoryAction.elect,
      ].contains(action),
    );
  }
}

class _StoryPainter extends CustomPainter {
  const _StoryPainter(
    this.action,
    this.phase,
    this.frame,
    this.eventId,
    this.stage,
    this.kazakh,
    this.fontFamily,
  );
  final StoryAction action;
  final double phase;
  final StoryFrame frame;
  final String eventId;
  final int stage;
  final bool kazakh;
  final String? fontFamily;
  @override
  void paint(Canvas canvas, Size size) {
    final shot = shotFor(eventId, stage);
    HistoricalTerrain(
      shot.setting,
      kazakh: kazakh,
      fontFamily: fontFamily,
    ).paint(canvas, size);
    Offset p(Offset at) => Offset(at.dx * size.width, at.dy * size.height);
    void track(List<(double, double)> points, Color color) {
      if (points.length < 2) return;
      final path = Path()
        ..moveTo(points.first.$1 * size.width, points.first.$2 * size.height);
      for (var i = 1; i <= 60; i++) {
        final at = shot.at(points, phase * i / 60);
        path.lineTo(at.dx * size.width, at.dy * size.height);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xfff5e8b8).withValues(alpha: .65)
          ..strokeWidth = 6
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: .8)
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
      final a = p(shot.at(points, math.max(0, phase - .04))),
          b = p(shot.at(points, phase)),
          d = b - a;
      if (d.distance > 3 && action == StoryAction.clash) {
        final u = d / d.distance, n = Offset(-u.dy, u.dx);
        canvas.drawLine(
          b,
          b - u * 10 + n * 5,
          Paint()
            ..color = color
            ..strokeWidth = 2,
        );
        canvas.drawLine(
          b,
          b - u * 10 - n * 5,
          Paint()
            ..color = color
            ..strokeWidth = 2,
        );
      }
    }

    track(shot.first, const Color(0xff266d74));
    if (frame.showSecond) {
      track(
        shot.second,
        shot.supporting ? const Color(0xff4d7093) : const Color(0xffa6533c),
      );
    }
    if (shot.symbol == 'caravan' && action == StoryAction.migrate) {
      for (var i = 1; i < 3; i++) {
        final at =
            p(shot.at(shot.first, (phase - .13 * i).clamp(0.0, 1.0))) +
            Offset(0, i * 13);
        canvas.save();
        canvas.translate(at.dx - 19, at.dy - 16);
        HistoricalUnitPainter(
          'caravan',
          i.isEven ? const Color(0xff886846) : const Color(0xff4d7164),
          phase: phase,
        ).paint(canvas, const Size(38, 31));
        canvas.restore();
      }
    }
    if (action == StoryAction.clash && phase > .3) {
      final at = Offset.lerp(p(frame.first), p(frame.second), .5)!;
      for (var i = 0; i < 7; i++) {
        final t = (phase * 2 + i * .14) % 1;
        canvas.drawCircle(
          at + Offset(i * 5 - 15, -t * 28),
          3 + t * 8,
          Paint()
            ..color = const Color(0xffb49f7c).withValues(alpha: (1 - t) * .22),
        );
      }
    }
    if (action == StoryAction.crisis) {
      for (var i = 0; i < 4; i++) {
        final p = Offset(
          size.width * (.58 + i * .065),
          size.height * (.49 + .05 * math.sin(i)),
        );
        canvas.drawCircle(
          p,
          8 + phase * 9,
          Paint()..color = const Color(0xff665746).withValues(alpha: .14),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StoryPainter old) =>
      old.eventId != eventId ||
      old.stage != stage ||
      old.phase != phase ||
      old.kazakh != kazakh ||
      old.fontFamily != fontFamily;
}
