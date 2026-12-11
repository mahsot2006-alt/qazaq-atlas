import 'package:flutter/material.dart';

import '../data/historical_event.dart';
import 'atlas_english.dart';

class EventTimeline extends StatelessWidget {
  const EventTimeline({
    super.key,
    required this.events,
    required this.kazakh,
    this.english = false,
    required this.onSelect,
  });
  final List<HistoricalEvent> events;
  final bool kazakh, english;
  final ValueChanged<HistoricalEvent> onSelect;
  String label(String ru, String kk, String en) => english
      ? en
      : kazakh
      ? kk
      : ru;

  String _century(int year) {
    final century = (year - 1) ~/ 100 + 1;
    if (english) return '${century}th century';
    final roman = {15: 'XV', 16: 'XVI', 17: 'XVII', 18: 'XVIII', 19: 'XIX'};
    return '${roman[century] ?? century} ${label('век', 'ғасыр', 'century')}';
  }

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            label(
              'В выбранном периоде событий нет. Измените поиск или фильтры.',
              'Таңдалған кезеңде оқиғалар жоқ. Іздеуді немесе сүзгілерді өзгертіңіз.',
              'No events match this period. Change your search or filters.',
            ),
          ),
        ),
      );
    }
    final sorted = [...events]..sort((a, b) => a.year.compareTo(b.year));
    return ListView.builder(
      key: const PageStorageKey('event-timeline'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: sorted.length,
      itemBuilder: (context, index) {
        final event = sorted[index];
        final century = _century(event.year);
        final showCentury =
            index == 0 || _century(sorted[index - 1].year) != century;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showCentury)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  century,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 24,
                    child: Column(
                      children: [
                        const SizedBox(height: 24),
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: Color(0xffa5793c),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Expanded(
                          child: Container(
                            width: 1,
                            color: const Color(0xffcec4ae),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        key: Key('timeline-${event.id}'),
                        onTap: () => onSelect(event),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                english
                                    ? atlasEnglishDate(event)
                                    : event.displayDate(kazakh),
                                style: const TextStyle(
                                  color: Color(0xffa5793c),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                english
                                    ? atlasEnglishTitle(event)
                                    : event.title(kazakh),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              if (event.uncertainDate)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    label(
                                      'Дата приблизительная или спорная',
                                      'Мерзімі шамамен берілген немесе даулы',
                                      'Approximate or disputed date',
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Text(
                                english
                                    ? atlasEnglishLocation(event)
                                    : event.locationLabel(kazakh),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 12),
                              if (!english)
                                Text(
                                  event.summary(kazakh),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              if (event.outsideKazakhstan)
                                Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Text(
                                    label(
                                      'Связанное событие вне Казахстана',
                                      'Қазақстаннан тыс байланысты оқиға',
                                      'Related event outside Kazakhstan',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Text(
                                    label(
                                      'Подробнее',
                                      'Толығырақ',
                                      'Read article',
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.arrow_forward, size: 16),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
