import 'package:flutter/material.dart';

import '../data/khan_reigns.dart';
import '../data/affiliated_lands.dart';

enum TerritoryLens { boundary, context, debate }

const relationColor = Color(0xff147d82);

typedef TerritoryRelation = ({double lat, double lng, String ru, String kk});

List<TerritoryRelation> relationsForYear(int year, TerritoryLens lens) => [
  if (lens == TerritoryLens.debate && year == 1579) ...[
    (
      lat: 43.3,
      lng: 68.25,
      ru: 'Ясы · пожалование в версии Sholu',
      kk: 'Ясы · Sholu нұсқасындағы иелік',
    ),
    (
      lat: 43.51,
      lng: 67.77,
      ru: 'Сауран · пожалование в версии Sholu',
      kk: 'Сауран · Sholu нұсқасындағы иелік',
    ),
  ],
];

class TerritorySources extends StatelessWidget {
  const TerritorySources({
    super.key,
    required this.year,
    required this.kazakh,
    required this.lens,
    required this.onChanged,
  });
  final int year;
  final bool kazakh;
  final TerritoryLens lens;
  final ValueChanged<TerritoryLens> onChanged;

  @override
  Widget build(BuildContext context) {
    String tr(String ru, String kk) => kazakh ? kk : ru;
    final rulers = reignsForYear(year).toList();
    final relations = relationsForYear(year, lens);
    final lands = affiliatedLandsForYear(year);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (rulers.isEmpty)
          Text(
            tr(
              'Для этого года в справочнике пока нет правителя.',
              'Бұл жылдың билеушісі анықтамалыққа әлі енгізілмеген.',
            ),
          ),
        for (final ruler in rulers)
          Card(
            child: ListTile(
              leading: const Icon(Icons.account_balance_outlined),
              title: Text('${kazakh ? ruler.kk : ruler.ru} · ${ruler.years}'),
              subtitle: Text(kazakh ? ruler.changeKk : ruler.changeRu),
            ),
          ),
        const SizedBox(height: 12),
        Text(
          tr('Сравнение источников', 'Дереккөздерді салыстыру'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final (mode, name) in [
              (TerritoryLens.boundary, tr('Границы', 'Шекара')),
              (
                TerritoryLens.context,
                tr('Политические связи', 'Саяси байланыстар'),
              ),
              (TerritoryLens.debate, tr('Спорные оценки', 'Даулы бағалар')),
            ])
              ChoiceChip(
                label: Text(name),
                selected: lens == mode,
                onSelected: (_) => onChanged(mode),
              ),
          ],
        ),
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 240),
          child: Padding(
            key: ValueKey(lens),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(switch (lens) {
              TerritoryLens.boundary => tr(
                'Золотым показан срез Cliopatria. Геометрия приблизительная и может охватывать несколько лет.',
                'Алтын түспен Cliopatria дерегі көрсетілген. Шекара шамамен берілген және бірнеше жылды қамтуы мүмкін.',
              ),
              TerritoryLens.context => tr(
                'Бирюзовым показана часть ногайских улусов под властью Хақназара, фиолетовым — пожалованный удел, охрой — спорные связи. Нажмите на зону, чтобы увидеть источник.',
                'Көгілдір түс Хақназар билігіндегі ноғай ұлыстарының бір бөлігін, күлгін түс — берілген иелік, қоңыр түс — даулы байланыс. Дереккөзді көру үшін аумақты басыңыз.',
              ),
              TerritoryLens.debate =>
                year >= 1538 && year <= 1580
                    ? tr(
                        'Начало правления Хақназара датируют по-разному: 1538 в E-history и 1551 в другой хронологии. Sholu отдельно отмечает спорные претензии и пожалования, например Ясы и Сауран в 1579 году.',
                        'Хақназар билігінің басталуы әртүрлі даталанады: E-history бойынша 1538, басқа хронология бойынша 1551. Sholu 1579 жылғы Ясы мен Сауран секілді даулы иеліктерді бөлек белгілейді.',
                      )
                    : tr(
                        'Для этого года отдельная спорная реконструкция пока отсутствует.',
                        'Бұл жылға арналған бөлек даулы реконструкция әлі жоқ.',
                      ),
            }),
          ),
        ),
        for (final relation in relations)
          Text(kazakh ? relation.kk : relation.ru),
        if (lens == TerritoryLens.context && lands.isNotEmpty)
          for (final land in lands) Text(land.name(kazakh)),
        if (lens == TerritoryLens.context && lands.isEmpty)
          Text(
            tr(
              'Для выбранного года цветные зоны связей пока отсутствуют.',
              'Таңдалған жылға арналған байланыс аумақтары әлі жоқ.',
            ),
          ),
        ExpansionTile(
          title: Text(tr('Ссылки на источники', 'Дереккөз сілтемелері')),
          children: [
            for (final url in [
              'https://github.com/Seshat-Global-History-Databank/cliopatria',
              khanateHistorySource,
              reignDatesSource,
              laterReignDatesSource,
              juniorReignDatesSource,
              'https://e-history.kz/ru/news/show/339019',
              'https://e-history.kz/ru/calendar/show/26880',
              'https://e-history.kz/kz/history-of-kazakhstan/show/8612',
              'https://e-history.kz/media/scorm/233/189/text/text.htm',
              'https://e-history.kz/ru/prominent-figures/show/12708',
              karibayevSource,
              regionalReconstructionSource,
              'https://www.vostlit.info/Texts/rus9/Buchari3/text1.phtml',
              'https://e-history.kz/storage/upload/library_ru_files/iblock/129/129316330b69485c7c5fbdf5f2193e2e.pdf#page=115',
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: SelectableText(url),
              ),
          ],
        ),
      ],
    );
  }
}
