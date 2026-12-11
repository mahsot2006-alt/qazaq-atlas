import 'package:flutter/material.dart';

import 'design/atlas_contours.dart';

import '../data/historical_event.dart';
import '../data/regions.dart';
import 'feedback_screen.dart';

class RegionsScreen extends StatelessWidget {
  const RegionsScreen({super.key, required this.kazakh});
  final bool kazakh;

  @override
  Widget build(BuildContext context) {
    String tr(String ru, String kk) => kazakh ? kk : ru;
    final covered = kazakhstanRegions
        .where(
          (r) =>
              !r.city &&
              historicalEvents.any((e) => e.regionIds.contains(r.id)),
        )
        .length;
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        titleTextStyle: Theme.of(context).textTheme.titleLarge
            ?.copyWith(color: Colors.white),
        flexibleSpace: const AtlasContours(),
        title: Text(tr('Регионы Казахстана', 'Қазақстан өңірлері')),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xff203354),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$covered / 17',
                      key: const Key('regional-coverage'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: covered / 17,
                      color: const Color(0xffebc889),
                      backgroundColor: Colors.white24,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tr(
                        'Областей с историческими материалами',
                        'Тарихи материалдары бар облыстар',
                      ),
                      style: const TextStyle(
                        color: Color(0xffe7c38e),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                tr(
                  'Выберите область — карта и лента покажут связанные события. Современные области помогают ориентироваться и не обозначают границы ханства.',
                  'Облысты таңдасаңыз, сол өңірге қатысты оқиғалар карта мен тізімде көрсетіледі. Қазіргі облыстар бағдарлауға көмектеседі және хандық шекарасын білдірмейді.',
                ),
              ),
              const SizedBox(height: 20),
              for (final city in [false, true]) ...[
                Text(
                  city
                      ? tr(
                          'Города республиканского значения',
                          'Республикалық маңызы бар қалалар',
                        )
                      : tr('Области', 'Облыстар'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                for (final region in kazakhstanRegions.where(
                  (r) => r.city == city,
                ))
                  Builder(
                    builder: (context) {
                      final events = historicalEvents
                          .where((e) => e.regionIds.contains(region.id))
                          .toList();
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          key: Key('region-${region.id}'),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xffe4eafb),
                            child: Text(
                              '${events.length}',
                              style: const TextStyle(
                                color: Color(0xff203354),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            region.name(kazakh),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            events.isEmpty
                                ? tr(
                                    'Предложите событие эпохи ханства',
                                    'Хандық дәуірінің оқиғасын ұсыныңыз',
                                  )
                                : events.first.title(kazakh),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Icon(
                            events.isEmpty ? Icons.add : Icons.chevron_right,
                          ),
                          onTap: events.isEmpty
                              ? () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => FeedbackScreen(
                                      kazakh: kazakh,
                                      initialRegion: region.id,
                                    ),
                                  ),
                                )
                              : () => Navigator.pop(context, region.id),
                        ),
                      );
                    },
                  ),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => FeedbackScreen(kazakh: kazakh),
                  ),
                ),
                icon: const Icon(Icons.add_location_alt_outlined),
                label: Text(tr('Предложить своё событие', 'Оқиға ұсыну')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
