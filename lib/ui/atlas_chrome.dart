import 'package:flutter/material.dart';

import 'design/atlas_contours.dart';

import 'package:flutter/services.dart';

import 'atlas_theme.dart';
import 'design/atlas_components.dart';

typedef AtlasLabel = String Function(String ru, String kk, String en);

class AtlasMasthead extends StatelessWidget {
  const AtlasMasthead({
    super.key,
    required this.label,
    required this.nextLanguage,
    required this.onLanguage,
    required this.onYear,
    required this.menu,
  });
  final AtlasLabel label;
  final String nextLanguage;
  final VoidCallback onLanguage, onYear;
  final Widget menu;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        color: AtlasPalette.ink,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            const Positioned.fill(child: AtlasContours()),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 5, 5, 5),
                child: Row(
                  children: [
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                        color: Color(0xff234449),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(7),
                        child: AtlasOrnament(
                          size: 28,
                          color: AtlasPalette.gold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'QAZAQ ATLAS',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type.titleLarge?.copyWith(
                              color: AtlasPalette.paper,
                              fontSize: 21,
                              letterSpacing: 1.2,
                            ),
                          ),
                          Text(
                            label(
                              'Ханство и народные движения',
                              'Хандық және халық қозғалыстары',
                              'The Khanate and popular movements',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type.labelSmall?.copyWith(
                              color: const Color(0xffd2c29e),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const Key('year-filter'),
                      tooltip: label(
                        'Карта по годам',
                        'Жылдар бойынша карта',
                        'Choose a year',
                      ),
                      color: AtlasPalette.paper,
                      icon: const Icon(Icons.calendar_month_outlined, size: 20),
                      onPressed: onYear,
                    ),
                    TextButton(
                      key: const Key('language'),
                      onPressed: onLanguage,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        foregroundColor: AtlasPalette.gold,
                      ),
                      child: Text(nextLanguage),
                    ),
                    menu,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AtlasSearchBar extends StatelessWidget {
  const AtlasSearchBar({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    required this.onSearch,
    required this.onClear,
    required this.onFilters,
    required this.filtersOpen,
  });
  final AtlasLabel label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onSearch, onClear, onFilters;
  final bool filtersOpen;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AtlasGlassPanel(
      radius: AtlasRadii.md,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const Key('search'),
              controller: controller,
              textInputAction: TextInputAction.search,
              onChanged: onChanged,
              onSubmitted: (_) => onSearch(),
              decoration: InputDecoration(
                filled: false,
                isDense: true,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                border: InputBorder.none,
                prefixIcon: Icon(Icons.search_rounded, color: colors.primary),
                suffixIcon: controller.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: label('Очистить', 'Тазалау', 'Clear'),
                        onPressed: onClear,
                        icon: const Icon(Icons.close, size: 18),
                      ),
                hintText: label(
                  'Событие, имя, место или год',
                  'Оқиға, есім, орын немесе жыл',
                  'Event, name, place or year',
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
          SizedBox(
            height: 24,
            child: VerticalDivider(width: 1, color: colors.outlineVariant),
          ),
          IconButton(
            key: const Key('filters-toggle'),
            tooltip: label('Фильтры', 'Сүзгілер', 'Filters'),
            isSelected: filtersOpen,
            color: colors.primary,
            onPressed: onFilters,
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
    );
  }
}

class AtlasMapPin extends StatelessWidget {
  const AtlasMapPin({
    super.key,
    required this.tooltip,
    required this.onTap,
    required this.color,
    required this.icon,
    required this.count,
    required this.selected,
  });
  final String tooltip;
  final VoidCallback onTap;
  final Color color;
  final IconData icon;
  final int count;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkResponse(
            onTap: onTap,
            radius: 24,
            child: Center(
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 160),
                width: selected ? 36 : 29,
                height: selected ? 36 : 29,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? AtlasPalette.gold
                        : const Color(0xfff8edd6),
                    width: selected ? 2.8 : 1.8,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x4d112b2e),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: count > 1
                      ? Text(
                          '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : Icon(icon, size: 15, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
