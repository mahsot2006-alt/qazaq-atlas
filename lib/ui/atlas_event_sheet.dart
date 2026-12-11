import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/historical_event.dart';
import 'atlas_theme.dart';
import 'design/atlas_components.dart';

/// A floating, scrollable catalogue over the map. Give it the available
/// map area so the native sheet can calculate its three resting positions.
class AtlasEventSheet extends StatefulWidget {
  const AtlasEventSheet({
    super.key,
    required this.events,
    required this.kazakh,
    required this.colorFor,
    required this.iconFor,
    required this.onSelect,
    required this.onReset,
    this.english = false,
    this.showDiscovery = true,
    this.eventTitle,
    this.eventLocation,
    this.eventDate,
    this.onExtentChanged,
  });

  final List<HistoricalEvent> events;
  final bool kazakh, english, showDiscovery;
  final Color Function(HistoricalEvent) colorFor;
  final IconData Function(HistoricalEvent) iconFor;
  final ValueChanged<HistoricalEvent> onSelect;
  final VoidCallback onReset;
  final String Function(HistoricalEvent)? eventTitle, eventLocation, eventDate;
  final ValueChanged<double>? onExtentChanged;

  @override
  State<AtlasEventSheet> createState() => _AtlasEventSheetState();
}

class _AtlasEventSheetState extends State<AtlasEventSheet> {
  final _sheet = DraggableScrollableController();
  ScrollController? _list;

  @override
  void didUpdateWidget(covariant AtlasEventSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    final list = _list;
    if (list != null &&
        list.hasClients &&
        list.offset > 0 &&
        !listEquals(oldWidget.events, widget.events)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && list.hasClients) list.jumpTo(0);
      });
    }
  }

  @override
  void dispose() {
    _sheet.dispose();
    super.dispose();
  }

  String _label(String ru, String kk, String en) => widget.english
      ? en
      : widget.kazakh
      ? kk
      : ru;

  void _moveTo(double extent) {
    if (!_sheet.isAttached) return;
    HapticFeedback.selectionClick();
    final list = _list;
    if (list != null && list.hasClients && list.offset > 0) list.jumpTo(0);
    if (MediaQuery.disableAnimationsOf(context)) {
      _sheet.jumpTo(extent);
    } else {
      _sheet.animateTo(
        extent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: LayoutBuilder(builder: _layout),
        ),
      ),
    );
  }

  Widget _layout(BuildContext context, BoxConstraints space) {
    final height = space.maxHeight;
    if (height <= 0) return const SizedBox.shrink();
    final titleHeight = MediaQuery.textScalerOf(context).scale(21);
    final collapsed = math.min(1.0, (34 + titleHeight * 1.32) / height);
    final expanded = math.max(collapsed, .63);
    final preview = ((150 + (titleHeight - 21) * 2) / height).clamp(
      collapsed,
      expanded,
    );
    return NotificationListener<DraggableScrollableNotification>(
      onNotification: (notice) {
        widget.onExtentChanged?.call(notice.extent);
        return false;
      },
      child: DraggableScrollableSheet(
        controller: _sheet,
        minChildSize: collapsed,
        initialChildSize: preview,
        maxChildSize: expanded,
        snap: true,
        snapSizes: [if (preview > collapsed && preview < expanded) preview],
        shouldCloseOnMinExtent: false,
        builder: (context, scroll) {
          _list = scroll;
          return _surface(context, scroll, collapsed, expanded);
        },
      ),
    );
  }

  Widget _surface(
    BuildContext context,
    ScrollController scroll,
    double collapsed,
    double expanded,
  ) {
    final colors = Theme.of(context).colorScheme;
    final scrolling = ScrollConfiguration.of(context);
    return Material(
      key: const Key('atlas-sheet-surface'),
      color: colors.surface,
      elevation: 5,
      shadowColor: colors.shadow.withValues(alpha: .28),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AtlasRadii.lg),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: ScrollConfiguration(
        behavior: scrolling.copyWith(
          dragDevices: {...scrolling.dragDevices, PointerDeviceKind.mouse},
        ),
        child: CustomScrollView(
          key: const PageStorageKey('map-events'),
          controller: scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            PinnedHeaderSliver(
              child: ListenableBuilder(
                listenable: _sheet,
                builder: (context, _) => _header(context, collapsed, expanded),
              ),
            ),
            if (widget.showDiscovery && widget.events.length > 1)
              _discovery(context),
            widget.events.isEmpty ? _empty(context) : _events(),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, double collapsed, double expanded) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final closed = _sheet.isAttached && _sheet.size <= collapsed + .01;
    final action = closed
        ? _label('Развернуть список', 'Тізімді жаю', 'Expand events')
        : _label('Свернуть список', 'Тізімді жию', 'Collapse events');
    final count = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AtlasRadii.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
        child: Text(
          '${widget.events.length}',
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: colors.onPrimaryContainer,
          ),
        ),
      ),
    );
    return Material(
      color: colors.surface,
      child: Semantics(
        button: true,
        hint: action,
        onIncrease: () => _moveTo(expanded),
        onDecrease: () => _moveTo(collapsed),
        child: InkWell(
          key: const Key('toggle-event-list'),
          onTap: () => _moveTo(closed ? expanded : collapsed),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 7, 16, 7),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34,
                  height: 3,
                  decoration: BoxDecoration(
                    color: colors.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _label('События', 'Оқиғалар', 'Events'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    count,
                    const SizedBox(width: 8),
                    AnimatedRotation(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                      turns: closed ? .5 : 0,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _discovery(BuildContext context) {
    final today = DateTime.now();
    final day =
        DateTime.utc(
          today.year,
          today.month,
          today.day,
        ).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    final event = widget.events[day % widget.events.length];
    final colors = Theme.of(context).colorScheme;
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
        child: Material(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: Icon(
              Icons.explore_outlined,
              color: colors.onPrimaryContainer,
            ),
            title: Text(
              _label('Открытие дня', 'Күн оқиғасы', 'Daily discovery'),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            subtitle: Text(
              widget.eventTitle?.call(event) ?? event.title(widget.kazakh),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            textColor: colors.onPrimaryContainer,
            trailing: Icon(
              Icons.arrow_forward_rounded,
              color: colors.onPrimaryContainer,
            ),
            onTap: () => widget.onSelect(event),
          ),
        ),
      ),
    );
  }

  Widget _empty(BuildContext context) {
    final theme = Theme.of(context);
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          children: [
            Icon(
              Icons.travel_explore_outlined,
              color: theme.colorScheme.primary,
              size: 28,
            ),
            const SizedBox(height: 6),
            Text(
              _label(
                'Ничего не найдено. Измените поиск или фильтр.',
                'Ештеңе табылмады. Іздеуді немесе сүзгіні өзгертіңіз.',
                'No matching events. Try another search or filter.',
              ),
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            TextButton(
              onPressed: widget.onReset,
              child: Text(
                _label(
                  'Сбросить фильтры',
                  'Сүзгілерді тазарту',
                  'Clear filters',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _events() => SliverPadding(
    padding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
    sliver: SliverList.separated(
      itemCount: widget.events.length,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final event = widget.events[index];
        return _EventRow(
          key: Key('event-${event.id}'),
          date:
              widget.eventDate?.call(event) ?? event.displayDate(widget.kazakh),
          title: widget.eventTitle?.call(event) ?? event.title(widget.kazakh),
          location:
              widget.eventLocation?.call(event) ??
              event.locationLabel(widget.kazakh),
          color: widget.colorFor(event),
          icon: widget.iconFor(event),
          onTap: () => widget.onSelect(event),
        );
      },
    ),
  );
}

class _EventRow extends StatelessWidget {
  const _EventRow({
    super.key,
    required this.date,
    required this.title,
    required this.location,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  final String date, title, location;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = theme.brightness == Brightness.dark
        ? Color.lerp(color, colors.onSurface, .58)!
        : color;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withValues(alpha: .13),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Icon(icon, size: 17, color: accent),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  date,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  location,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.chevron_right_rounded,
            size: 19,
            color: colors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
