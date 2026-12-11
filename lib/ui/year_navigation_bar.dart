import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/historical_event.dart';
import 'design/atlas_components.dart';

class YearNavigationBar extends StatelessWidget {
  const YearNavigationBar({
    super.key,
    required this.year,
    required this.kazakh,
    required this.onChanged,
    required this.onChoose,
    required this.onReset,
    this.onChangeEnd,
    this.periodLabel,
    this.playing = false,
    this.onPlay,
    this.onPeriod,
    this.english = false,
  });

  final int? year;
  final String? periodLabel;
  final bool kazakh, english, playing;
  final ValueChanged<int> onChanged;
  final VoidCallback onChoose, onReset;
  final VoidCallback? onChangeEnd, onPlay, onPeriod;

  String _label(String ru, String kk, String en) => english
      ? en
      : kazakh
      ? kk
      : ru;

  void _step(int value) {
    HapticFeedback.selectionClick();
    onChanged(value);
    onChangeEnd?.call();
  }

  @override
  Widget build(BuildContext context) {
    final value = (year ?? catalogueMinYear).clamp(
      catalogueMinYear,
      catalogueMaxYear,
    );
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final date =
        year?.toString() ??
        periodLabel ??
        _label('Все годы', 'Барлық жылдар', 'All years');
    final selector = TextButton(
      key: const Key('year-label'),
      onPressed: onChoose,
      style: TextButton.styleFrom(
        alignment: Alignment.centerLeft,
        foregroundColor: colors.onSurface,
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                Text(
                  '$catalogueMinYear – $catalogueMaxYear',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 16,
            color: colors.onSurfaceVariant,
          ),
        ],
      ),
    );
    final previous = IconButton(
      key: const Key('map-year-previous'),
      tooltip: _label('Предыдущий год', 'Алдыңғы жыл', 'Previous year'),
      onPressed: value > catalogueMinYear ? () => _step(value - 1) : null,
      icon: const Icon(Icons.chevron_left_rounded),
    );
    final next = IconButton(
      key: const Key('map-year-next'),
      tooltip: _label('Следующий год', 'Келесі жыл', 'Next year'),
      onPressed: value < catalogueMaxYear ? () => _step(value + 1) : null,
      icon: const Icon(Icons.chevron_right_rounded),
    );
    final play = IconButton.filled(
      key: const Key('map-year-play'),
      tooltip: playing
          ? _label('Пауза', 'Кідірту', 'Pause')
          : _label(
              'Показать ключевые годы',
              'Негізгі жылдарды көрсету',
              'Play key years',
            ),
      onPressed: onPlay,
      icon: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 160),
        child: Icon(
          playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
          key: ValueKey(playing),
          size: 20,
        ),
      ),
    );
    final reset = IconButton(
      key: const Key('map-year-reset'),
      tooltip: _label('Все годы', 'Барлық жылдар', 'All years'),
      onPressed: onReset,
      icon: const Icon(Icons.close_rounded, size: 18),
    );
    final period = IconButton(
      tooltip: _label('Выбрать период', 'Кезеңді таңдау', 'Choose period'),
      onPressed: onPeriod,
      icon: const Icon(Icons.date_range_outlined, size: 20),
    );
    final track = Semantics(
      label: _label('Год на карте', 'Картадағы жыл', 'Map year'),
      child: SliderTheme(
        data: theme.sliderTheme.copyWith(
          trackHeight: 3,
          tickMarkShape: SliderTickMarkShape.noTickMark,
          inactiveTrackColor: colors.outlineVariant,
        ),
        child: Slider(
          key: const Key('map-year-slider'),
          min: catalogueMinYear.toDouble(),
          max: catalogueMaxYear.toDouble(),
          divisions: catalogueMaxYear - catalogueMinYear,
          value: value.toDouble(),
          label: '$value',
          semanticFormatterCallback: (v) => v.round().toString(),
          onChanged: (v) => onChanged(v.round()),
          onChangeEnd: (_) {
            HapticFeedback.selectionClick();
            onChangeEnd?.call();
          },
        ),
      ),
    );
    final hasSelection = year != null || periodLabel != null;
    return AtlasGlassPanel(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: LayoutBuilder(
        builder: (context, box) {
          final large =
              box.maxWidth >=
              485 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.3);
          final actions = <Widget>[
            if (onPlay != null) play,
            large
                ? ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 160),
                    child: selector,
                  )
                : Expanded(child: selector),
            if (large) Expanded(child: track),
            previous,
            next,
            if (hasSelection) reset else if (onPeriod != null) period,
          ];
          if (large) return Row(children: actions);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: actions),
              SizedBox(height: 30, child: track),
            ],
          );
        },
      ),
    );
  }
}
