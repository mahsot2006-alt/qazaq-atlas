import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'design/atlas_contours.dart';

class TerritorySketch extends StatefulWidget {
  const TerritorySketch({super.key, required this.period, required this.kazakh})
    : fullScreen = false,
      initialCompare = false;

  const TerritorySketch._fullscreen({
    required this.period,
    required this.kazakh,
    required this.initialCompare,
  }) : fullScreen = true;

  final int period;
  final bool kazakh;
  final bool fullScreen, initialCompare;

  @override
  State<TerritorySketch> createState() => _TerritorySketchState();
}

class _TerritorySketchState extends State<TerritorySketch> {
  final _transform = TransformationController();
  late bool _compare = widget.initialCompare;
  String tr(String ru, String kk) => widget.kazakh ? kk : ru;

  void _zoom(double factor, Size viewport) {
    final current = _transform.value.getMaxScaleOnAxis();
    final target = (current * factor).clamp(1.0, 4.0);
    final center = viewport.center(Offset.zero);
    final scene = _transform.toScene(center);
    _transform.value = Matrix4.identity()
      ..translateByDouble(
        center.dx - scene.dx * target,
        center.dy - scene.dy * target,
        0,
        1,
      )
      ..scaleByDouble(target, target, 1, 1);
  }

  @override
  void didUpdateWidget(covariant TerritorySketch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period) {
      _transform.value = Matrix4.identity();
    }
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.fullScreen
      ? _fullScreenView(context)
      : Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('Территория ханства · схема', 'Хандық аумағы · сызба'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  tr(
                    'Упрощённая перерисовка учебной карты. Увеличивайте двумя пальцами и перемещайте схему.',
                    'Оқу картасының жеңілдетілген сызбасы. Екі саусақпен үлкейтіп, сызбаны жылжытыңыз.',
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: const Key('sketch-fullscreen'),
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => TerritorySketch._fullscreen(
                          period: widget.period,
                          kazakh: widget.kazakh,
                          initialCompare: _compare,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.fullscreen),
                    label: Text(tr('На весь экран', 'Толық экран')),
                  ),
                ),
                _viewport(),
                const SizedBox(height: 12),
                ..._comparisonControls(),
                const SizedBox(height: 12),
                Text(
                  tr(
                    'Очертания условные и относятся к целому периоду. Схема не показывает точное положение границ и не предназначена для определения мест на современной карте.',
                    'Кескін шартты және тұтас кезеңге қатысты. Сызба шекаралардың дәл орнын көрсетпейді және қазіргі картадағы орындарды анықтауға арналмаған.',
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Text(
                  tr(
                    'По учебной карте: Национальная академия образования им. И. Алтынсарина, методические рекомендации, 2024, с. 134.',
                    'Оқу картасы бойынша: Ы. Алтынсарин атындағы Ұлттық білім академиясы, әдістемелік ұсынымдар, 2024, 134-бет.',
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                const SelectableText(
                  'https://uba.edu.kz/storage/app/media/23%2023%2023%20%20KZ%20%20KZ.pdf#page=134',
                  style: TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
        );

  Widget _viewport() => LayoutBuilder(
    builder: (context, constraints) {
      final viewport = Size(
        constraints.maxWidth,
        widget.fullScreen ? constraints.maxHeight : 260,
      );
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: viewport.height,
          child: Stack(
            children: [
              Positioned.fill(
                child: Semantics(
                  label: tr(
                    'Условные очертания ханства: ${_compare
                        ? '1458–1500 и 1500–1521'
                        : widget.period == 0
                        ? '1458–1500'
                        : '1500–1521'} годы. Каспийское и Аральское моря слева, Балхаш справа.',
                    'Хандықтың шартты кескіні: ${_compare
                        ? '1458–1500 және 1500–1521'
                        : widget.period == 0
                        ? '1458–1500'
                        : '1500–1521'} жылдар. Каспий мен Арал сол жақта, Балқаш оң жақта.',
                  ),
                  child: InteractiveViewer(
                    key: const Key('territory-sketch-viewer'),
                    transformationController: _transform,
                    minScale: 1,
                    maxScale: 4,
                    child: CustomPaint(
                      painter: TerritorySketchPainter(
                        period: widget.period,
                        compare: _compare,
                        kazakh: widget.kazakh,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 8,
                bottom: 8,
                child: Row(
                  children: [
                    IconButton.filledTonal(
                      key: const Key('sketch-zoom-in'),
                      tooltip: tr('Увеличить схему', 'Сызбаны үлкейту'),
                      onPressed: () => _zoom(1.5, viewport),
                      icon: const Icon(Icons.add),
                    ),
                    const SizedBox(width: 4),
                    IconButton.filledTonal(
                      key: const Key('sketch-zoom-out'),
                      tooltip: tr('Уменьшить схему', 'Сызбаны кішірейту'),
                      onPressed: () => _zoom(1 / 1.5, viewport),
                      icon: const Icon(Icons.remove),
                    ),
                    const SizedBox(width: 4),
                    IconButton.filledTonal(
                      key: const Key('sketch-reset'),
                      tooltip: tr('Обзор схемы', 'Сызбаға шолу'),
                      onPressed: () => _transform.value = Matrix4.identity(),
                      icon: const Icon(Icons.fit_screen),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  List<Widget> _comparisonControls() => [
    FilterChip(
      key: const Key('compare-territories'),
      label: Text(tr('Сравнить два периода', 'Екі кезеңді салыстыру')),
      selected: _compare,
      onSelected: (value) => setState(() => _compare = value),
    ),
    const SizedBox(height: 8),
    if (_compare || widget.period == 0)
      _legend(const Color(0xffa5793c), '1458–1500', dashed: true),
    if (_compare || widget.period == 1)
      _legend(const Color(0xff23786a), '1500–1521'),
  ];

  Widget _fullScreenView(BuildContext context) => Scaffold(
    key: const Key('territory-sketch-fullscreen'),
    appBar: AppBar(
      foregroundColor: Colors.white,
      titleTextStyle: Theme.of(context).textTheme.titleLarge
          ?.copyWith(color: Colors.white),
      flexibleSpace: const AtlasContours(),
      title: Text(tr('Схема территории', 'Аумақ сызбасы')),
    ),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _viewport(),
            ),
          ),
          Flexible(
            flex: 0,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .4,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ..._comparisonControls(),
                    const SizedBox(height: 8),
                    Text(
                      tr(
                        'Учебная схема · границы условные. Увеличивайте двумя пальцами; кнопка обзора возвращает всю схему.',
                        'Оқу сызбасы · шекаралар шартты. Екі саусақпен үлкейтіңіз; шолу түймесі сызбаны толық көрсетеді.',
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _legend(Color color, String period, {bool dashed = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Text(
          dashed ? '┄┄' : '━━',
          style: TextStyle(color: color, fontSize: 20),
        ),
        const SizedBox(width: 8),
        Text(period),
      ],
    ),
  );
}

class TerritorySketchPainter extends CustomPainter {
  const TerritorySketchPainter({
    required this.period,
    required this.compare,
    required this.kazakh,
  });
  final int period;
  final bool compare, kazakh;

  // Coordinates are traced in the source illustration's 1010×484 pixel space.
  // They are not latitude/longitude and must never be used as an OSM overlay.
  static const _early = [
    Offset(375, 194),
    Offset(408, 190),
    Offset(449, 180),
    Offset(487, 174),
    Offset(522, 182),
    Offset(548, 188),
    Offset(580, 192),
    Offset(611, 209),
    Offset(643, 227),
    Offset(667, 239),
    Offset(698, 257),
    Offset(725, 277),
    Offset(746, 294),
    Offset(754, 320),
    Offset(752, 337),
    Offset(729, 340),
    Offset(692, 340),
    Offset(660, 341),
    Offset(624, 345),
    Offset(588, 347),
    Offset(556, 348),
    Offset(523, 348),
    Offset(503, 345),
    Offset(494, 333),
    Offset(474, 332),
    Offset(449, 327),
    Offset(430, 316),
    Offset(414, 302),
    Offset(409, 285),
    Offset(408, 268),
    Offset(402, 249),
    Offset(397, 229),
    Offset(390, 215),
  ];
  static const _later = [
    Offset(136, 180),
    Offset(150, 152),
    Offset(178, 121),
    Offset(209, 111),
    Offset(245, 112),
    Offset(282, 113),
    Offset(313, 111),
    Offset(343, 91),
    Offset(370, 88),
    Offset(399, 99),
    Offset(433, 106),
    Offset(475, 104),
    Offset(501, 94),
    Offset(528, 91),
    Offset(566, 98),
    Offset(603, 100),
    Offset(631, 103),
    Offset(643, 119),
    Offset(653, 128),
    Offset(660, 152),
    Offset(675, 178),
    Offset(692, 188),
    Offset(746, 191),
    Offset(786, 191),
    Offset(812, 200),
    Offset(844, 219),
    Offset(851, 227),
    Offset(842, 243),
    Offset(827, 266),
    Offset(814, 280),
    Offset(788, 289),
    Offset(766, 298),
    Offset(751, 305),
    Offset(755, 323),
    Offset(754, 337),
    Offset(730, 340),
    Offset(693, 341),
    Offset(659, 343),
    Offset(624, 347),
    Offset(588, 348),
    Offset(556, 348),
    Offset(524, 347),
    Offset(501, 346),
    Offset(493, 336),
    Offset(473, 333),
    Offset(449, 327),
    Offset(431, 317),
    Offset(419, 306),
    Offset(396, 300),
    Offset(373, 290),
    Offset(348, 281),
    Offset(323, 275),
    Offset(314, 274),
    Offset(316, 263),
    Offset(307, 257),
    Offset(300, 249),
    Offset(280, 245),
    Offset(257, 250),
    Offset(237, 245),
    Offset(217, 239),
    Offset(191, 239),
    Offset(167, 229),
    Offset(144, 217),
    Offset(148, 202),
    Offset(162, 191),
    Offset(150, 186),
  ];

  Path _path(List<Offset> points) => Path()..addPolygon(points, true);

  void _territory(
    Canvas canvas,
    List<Offset> points,
    Color color,
    bool dashed,
  ) {
    final path = _path(points);
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: .2));
    final border = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    if (!dashed) {
      canvas.drawPath(path, border);
      return;
    }
    for (final metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 18) {
        canvas.drawPath(
          metric.extractPath(d, math.min(d + 10, metric.length)),
          border,
        );
      }
    }
  }

  void _label(Canvas canvas, String label, Offset at, {bool water = false}) {
    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontSize: water ? 28 : 32,
          fontWeight: FontWeight.w600,
          color: water ? const Color(0xff47768d) : const Color(0xff173f38),
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    text.paint(canvas, at - Offset(text.width / 2, text.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xfff4efdf),
    );
    final scale = math.min(size.width / 1010, size.height / 484);
    canvas.save();
    canvas.translate(
      (size.width - 1010 * scale) / 2,
      (size.height - 484 * scale) / 2 - 12,
    );
    canvas.scale(scale);
    if (compare || period == 1) {
      _territory(canvas, _later, const Color(0xff23786a), false);
    }
    if (compare || period == 0) {
      _territory(canvas, _early, const Color(0xffa5793c), true);
    }
    final water = Paint()..color = const Color(0xffb9d9df);
    canvas.drawPath(
      _path(const [
        Offset(10, 209),
        Offset(54, 188),
        Offset(132, 185),
        Offset(168, 199),
        Offset(145, 220),
        Offset(111, 214),
        Offset(98, 241),
        Offset(133, 257),
        Offset(136, 294),
        Offset(104, 314),
        Offset(82, 309),
        Offset(75, 338),
        Offset(35, 329),
        Offset(10, 348),
      ]),
      water,
    );
    canvas.drawOval(const Rect.fromLTWH(250, 237, 80, 56), water);
    canvas.drawPath(
      _path(const [
        Offset(595, 275),
        Offset(624, 271),
        Offset(651, 282),
        Offset(690, 279),
        Offset(714, 268),
        Offset(733, 271),
        Offset(714, 288),
        Offset(673, 295),
        Offset(645, 293),
        Offset(610, 286),
      ]),
      water,
    );
    _label(canvas, 'КАСПИЙ', const Offset(78, 262), water: true);
    _label(canvas, 'АРАЛ', const Offset(290, 318), water: true);
    _label(
      canvas,
      kazakh ? 'БАЛҚАШ' : 'БАЛХАШ',
      const Offset(665, 250),
      water: true,
    );
    _label(canvas, kazakh ? 'ЖЕТІСУ' : 'ЖЕТЫСУ', const Offset(705, 326));
    _label(
      canvas,
      kazakh ? 'ҚАЗАҚ ХАНДЫҒЫ' : 'КАЗАХСКОЕ ХАНСТВО',
      const Offset(550, 205),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant TerritorySketchPainter oldDelegate) =>
      oldDelegate.period != period ||
      oldDelegate.compare != compare ||
      oldDelegate.kazakh != kazakh;
}
