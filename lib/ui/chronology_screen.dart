import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'design/atlas_contours.dart';

import '../data/chronology.dart';
import '../data/historical_event.dart';
import 'chronology_scene.dart';
import 'chronology_theater.dart';
import 'battle_sketch.dart';

class ChronologyScreen extends StatefulWidget {
  const ChronologyScreen({
    super.key,
    required this.event,
    required this.kazakh,
    this.startPosition = 0,
    this.onSave,
  });
  final double startPosition;
  final ValueChanged<double>? onSave;
  final HistoricalEvent event;
  final ValueListenable<bool> kazakh;

  @override
  State<ChronologyScreen> createState() => _ChronologyScreenState();
}

class _ChronologyScreenState extends State<ChronologyScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _playback;
  double _speed = 1;
  List<ChronologyStep> get _steps => eventChronologies[widget.event.id]!;
  String tr(bool kk, String ru, String kz) => kk ? kz : ru;
  int get _durationMilliseconds =>
      _steps.length > 3 ? _steps.length * 8000 : 18000;
  int get _stage => chronologyStage(_playback.value, _steps.length);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _playback = AnimationController(
      vsync: this,
      value: widget.startPosition,
      duration: Duration(milliseconds: _durationMilliseconds),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      widget.onSave?.call(_playback.value);
    }
    if (state != AppLifecycleState.resumed && _playback.isAnimating) {
      setState(_playback.stop);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.onSave?.call(_playback.value);
    _playback.dispose();
    super.dispose();
  }

  void _jump(int stage) => setState(() {
    _playback.stop();
    _playback.value = stage / _steps.length;
  });

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.kazakh,
    builder: (context, kk, _) => Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        titleTextStyle: Theme.of(context).textTheme.titleLarge
            ?.copyWith(color: Colors.white),
        flexibleSpace: const AtlasContours(),
        title: Text(tr(kk, 'Хронология', 'Хронология')),
        actions: [
          IconButton(
            key: const Key('chronology-theater'),
            tooltip: tr(kk, 'Режим просмотра', 'Көру режимі'),
            icon: const Icon(Icons.fullscreen),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ChronologyTheater(
                  event: widget.event,
                  kazakh: widget.kazakh,
                  playback: _playback,
                ),
              ),
            ),
          ),
          PopupMenuButton<double>(
            key: const Key('playback-speed'),
            tooltip: tr(kk, 'Скорость просмотра', 'Көрсету жылдамдығы'),
            initialValue: _speed,
            onSelected: (speed) => setState(() {
              final playing = _playback.isAnimating;
              _playback.stop();
              _speed = speed;
              _playback.duration = Duration(
                milliseconds: (_durationMilliseconds / speed).round(),
              );
              if (playing) _playback.forward();
            }),
            itemBuilder: (_) => [
              for (final speed in [.5, 1.0, 1.5])
                CheckedPopupMenuItem(
                  value: speed,
                  checked: speed == _speed,
                  child: Text('$speed×'),
                ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Center(
                child: Text(
                  '$_speed×',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _playback,
        builder: (context, _) {
          final stage = _stage;
          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    key: const Key('chronology-scroll'),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      Text(
                        widget.event.title(kk),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tr(
                          kk,
                          'Иллюстрированная хронология · скорость воспроизведения условная.',
                          'Суретті хронология · көрсету жылдамдығы шартты.',
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: math.min(
                          260,
                          (MediaQuery.sizeOf(context).width - 40) * 9 / 16,
                        ),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: ChronologyScene(
                            eventId: widget.event.id,
                            stage: stage,
                            progress: MediaQuery.disableAnimationsOf(context)
                                ? stage / _steps.length
                                : _playback.value,
                            kazakh: kk,
                            title: _steps[stage].title(kk),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        (battleSketchFor(widget.event.id, stage) != null ||
                                majorStoryActions.containsKey(widget.event.id))
                            ? tr(
                                kk,
                                '≈ Учебная реконструкция. Числа, местность и движение могут быть приблизительными. Пояснения и источники — по кнопке «≈ Реконструкция» на схеме.',
                                '≈ Оқу реконструкциясы. Әскер саны, жер бедері мен қозғалыс шартты түрде көрсетілген. Түсіндірме мен дереккөздер сызбадағы «≈ Реконструкция» батырмасында.',
                              )
                            : tr(
                                kk,
                                'Карта показывает общий регион. Последовательность событий и источники приведены ниже.',
                                'Карта жалпы өңірді көрсетеді. Оқиғалардың реті мен дереккөздер төменде берілген.',
                              ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _steps[stage].title(kk),
                        key: const Key('stage-title'),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _steps[stage].text(kk),
                        style: const TextStyle(fontSize: 16, height: 1.5),
                      ),
                      if (_steps[stage].sources.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          tr(
                            kk,
                            'Источники этого этапа',
                            'Осы кезеңнің дереккөздері',
                          ),
                          key: const Key('stage-evidence'),
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        for (final source in _steps[stage].sources)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: SelectableText(
                              '${source.title}\n${source.url}',
                              style: const TextStyle(fontSize: 12, height: 1.4),
                            ),
                          ),
                      ],
                      const SizedBox(height: 24),
                      Text(
                        tr(kk, 'Перейти к этапу', 'Кезеңге өту'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      ..._steps.indexed.map(
                        (entry) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            radius: 15,
                            child: Text('${entry.$1 + 1}'),
                          ),
                          title: Text(entry.$2.title(kk)),
                          selected: entry.$1 == stage,
                          onTap: () => _jump(entry.$1),
                        ),
                      ),
                      const Divider(height: 32),
                      Text(
                        tr(kk, 'Источники сценария', 'Сценарий дереккөздері'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      ...widget.event.allSources.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: SelectableText(
                            '${s.title}\n${s.url}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _controls(kk, stage),
              ],
            ),
          );
        },
      ),
    ),
  );

  Widget _controls(bool kk, int stage) => Material(
    elevation: 4,
    color: Theme.of(context).colorScheme.surface,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                '${stage + 1} / ${_steps.length}',
                key: const Key('stage-number'),
              ),
              Expanded(
                child: Slider(
                  key: const Key('chronology-slider'),
                  value: _playback.value,
                  semanticFormatterCallback: (value) =>
                      '${math.min((value * _steps.length).floor() + 1, _steps.length)}/${_steps.length}',
                  onChanged: (value) => setState(() {
                    _playback.stop();
                    _playback.value = value;
                  }),
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                key: const Key('previous-stage'),
                tooltip: tr(kk, 'Предыдущий этап', 'Алдыңғы кезең'),
                onPressed: stage == 0 ? null : () => _jump(stage - 1),
                icon: const Icon(Icons.skip_previous),
              ),
              FilledButton.icon(
                key: const Key('play-chronology'),
                onPressed: () => setState(() {
                  if (_playback.isAnimating) {
                    _playback.stop();
                  } else {
                    if (_playback.isCompleted) _playback.value = 0;
                    _playback.forward();
                  }
                }),
                icon: Icon(
                  _playback.isAnimating ? Icons.pause : Icons.play_arrow,
                ),
                label: Text(
                  _playback.isAnimating
                      ? tr(kk, 'Пауза', 'Кідірту')
                      : tr(kk, 'Смотреть', 'Көру'),
                ),
              ),
              IconButton(
                key: const Key('next-stage'),
                tooltip: tr(kk, 'Следующий этап', 'Келесі кезең'),
                onPressed: stage == _steps.length - 1
                    ? null
                    : () => _jump(stage + 1),
                icon: const Icon(Icons.skip_next),
              ),
              IconButton(
                key: const Key('restart-chronology'),
                tooltip: tr(kk, 'Сначала', 'Басынан'),
                onPressed: () => _jump(0),
                icon: const Icon(Icons.replay),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
