import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';

import '../data/affiliated_lands.dart';

const dependentLandColor = Color(0xff137e80);
const grantedLandColor = Color(0xff8156a3);
const disputedLandColor = Color(0xffaa6336);

Color affiliatedLandColor(AffiliatedLand land) => land.grant
    ? grantedLandColor
    : land.disputed
    ? disputedLandColor
    : dependentLandColor;

Future<void> showAffiliatedLand(
  BuildContext context,
  AffiliatedLand land, {
  required bool kazakh,
  bool english = false,
}) {
  String tr(String ru, String kk, String en) => english
      ? en
      : kazakh
      ? kk
      : ru;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheet).height * .80,
        ),
        child: ListView(
          key: const Key('affiliated-land-details'),
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Text(
              land.name(kazakh, english: english),
              style: Theme.of(sheet).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              '${tr('Годы на карте', 'Картадағы жылдар', 'Years shown')} · ${land.years}',
            ),
            const SizedBox(height: 12),
            Text(land.relation(kazakh, english: english)),
            const SizedBox(height: 8),
            Text(
              tr(
                'Границы зоны условные.',
                'Аумақ шекарасы шартты.',
                'The outline is schematic.',
              ),
            ),
            const Divider(height: 28),
            Text(
              land.source.title,
              style: Theme.of(sheet).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            SelectableText(land.source.url),
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: land.source.url));
                if (sheet.mounted) {
                  ScaffoldMessenger.of(sheet).showSnackBar(
                    SnackBar(
                      content: Text(
                        tr(
                          'Ссылка скопирована',
                          'Сілтеме көшірілді',
                          'Link copied',
                        ),
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.copy_outlined),
              label: Text(
                tr('Скопировать ссылку', 'Сілтемені көшіру', 'Copy link'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class AffiliatedLandLayer extends StatefulWidget {
  const AffiliatedLandLayer({
    super.key,
    required this.lands,
    required this.kazakh,
    this.english = false,
  });
  final List<AffiliatedLand> lands;
  final bool kazakh, english;

  @override
  State<AffiliatedLandLayer> createState() => _AffiliatedLandLayerState();
}

class _AffiliatedLandLayerState extends State<AffiliatedLandLayer> {
  final _hits = LayerHitNotifier<AffiliatedLand>(null);

  @override
  void dispose() {
    _hits.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.deferToChild,
    onTap: () {
      final hits = _hits.value?.hitValues;
      if (hits == null || hits.isEmpty) return;
      showAffiliatedLand(
        context,
        hits.first,
        kazakh: widget.kazakh,
        english: widget.english,
      );
    },
    child: PolygonLayer<AffiliatedLand>(
      hitNotifier: _hits,
      polygons: [
        for (final land in widget.lands)
          Polygon(
            points: land.points,
            color: affiliatedLandColor(land).withValues(alpha: .50),
            borderColor: affiliatedLandColor(land),
            borderStrokeWidth: 2,
            pattern: const StrokePattern.dotted(),
            hitValue: land,
          ),
      ],
    ),
  );
}
