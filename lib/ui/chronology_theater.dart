import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/chronology.dart';
import '../data/historical_event.dart';
import 'chronology_scene.dart';

class ChronologyTheater extends StatefulWidget {
  const ChronologyTheater({
    super.key,
    required this.event,
    required this.kazakh,
    required this.playback,
  });
  final HistoricalEvent event;
  final ValueListenable<bool> kazakh;
  final AnimationController playback;
  @override
  State<ChronologyTheater> createState() => _ChronologyTheaterState();
}

class _ChronologyTheaterState extends State<ChronologyTheater> {
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.kazakh,
    builder: (context, kk, _) => AnimatedBuilder(
      animation: widget.playback,
      builder: (context, _) {
        final steps = eventChronologies[widget.event.id]!;
        final stage = chronologyStage(widget.playback.value, steps.length);
        String tr(String ru, String kz) => kk ? kz : ru;
        void jump(int at) => setState(() {
          widget.playback.stop();
          widget.playback.value = at / steps.length;
        });
        void play() => setState(() {
          if (widget.playback.isAnimating) {
            widget.playback.stop();
          } else {
            if (widget.playback.isCompleted) {
              widget.playback.value = 0;
            }
            widget.playback.forward();
          }
        });
        final illustration = ChronologyScene(
          eventId: widget.event.id,
          stage: stage,
          progress: MediaQuery.disableAnimationsOf(context)
              ? stage / steps.length
              : widget.playback.value,
          kazakh: kk,
          title: steps[stage].title(kk),
        );
        final scene = AspectRatio(aspectRatio: 16 / 9, child: illustration);
        final slider = Slider(
          key: const Key('theater-progress'),
          value: widget.playback.value,
          onChanged: (value) => setState(() {
            widget.playback.stop();
            widget.playback.value = value;
          }),
        );
        final previous = IconButton(
          key: const Key('theater-previous'),
          color: Colors.white,
          tooltip: tr('Предыдущий эпизод', 'Алдыңғы эпизод'),
          onPressed: stage > 0 ? () => jump(stage - 1) : null,
          icon: const Icon(Icons.skip_previous),
        );
        final next = IconButton(
          key: const Key('theater-next'),
          color: Colors.white,
          tooltip: tr('Следующий эпизод', 'Келесі эпизод'),
          onPressed: stage < steps.length - 1 ? () => jump(stage + 1) : null,
          icon: const Icon(Icons.skip_next),
        );
        final playButton = IconButton.filled(
          key: const Key('theater-play'),
          onPressed: play,
          tooltip: widget.playback.isAnimating
              ? tr('Пауза', 'Кідірту')
              : tr('Смотреть', 'Көру'),
          icon: Icon(
            widget.playback.isAnimating ? Icons.pause : Icons.play_arrow,
          ),
        );
        final language = TextButton(
          onPressed: widget.kazakh is ValueNotifier<bool>
              ? () => (widget.kazakh as ValueNotifier<bool>).value = !kk
              : null,
          child: Text(
            kk ? 'РУС' : 'ҚАЗ',
            style: const TextStyle(color: Colors.white),
          ),
        );
        return LayoutBuilder(
          builder: (context, frame) {
            final wide = frame.maxWidth > frame.maxHeight;
            return Scaffold(
              backgroundColor: const Color(0xff111b2d),
              appBar: wide
                  ? null
                  : AppBar(
                      backgroundColor: const Color(0xff111b2d),
                      foregroundColor: Colors.white,
                      title: Text(widget.event.displayDate(kk)),
                      actions: [language],
                    ),
              body: SafeArea(
                child: wide
                    ? Column(
                        children: [
                          Expanded(child: illustration),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              color: const Color(0xd5111b2d),
                              child: Text(
                                steps[stage].text(kk),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: SizedBox(
                              height: 56,
                              child: Material(
                                color: const Color(0xee111b2d),
                                child: Row(
                                  children: [
                                    IconButton(
                                      key: const Key('theater-close'),
                                      color: Colors.white,
                                      tooltip: tr('Вернуться', 'Қайту'),
                                      onPressed: () => Navigator.pop(context),
                                      icon: const Icon(Icons.arrow_back),
                                    ),
                                    previous,
                                    playButton,
                                    next,
                                    Expanded(child: slider),
                                    Text(
                                      '${stage + 1}/${steps.length}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                    language,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          scene,
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (steps[stage].area(kk).isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Text(
                                        steps[stage].area(kk),
                                        style: const TextStyle(
                                          color: Color(0xffb5cbbf),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  Text(
                                    '${stage + 1} / ${steps.length}',
                                    style: const TextStyle(
                                      color: Color(0xffe3bd79),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    steps[stage].title(kk),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    steps[stage].text(kk),
                                    style: const TextStyle(
                                      color: Color(0xffe5eaf2),
                                      fontSize: 17,
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    tr(
                                      'Поверните телефон для панорамного просмотра.',
                                      'Көріністі кеңінен көру үшін телефонды көлденең бұрыңыз.',
                                    ),
                                    style: const TextStyle(
                                      color: Color(0xffb5c2d6),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          slider,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [previous, playButton, next],
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
              ),
            );
          },
        );
      },
    ),
  );
}
