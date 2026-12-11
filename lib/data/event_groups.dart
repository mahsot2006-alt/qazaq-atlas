import 'historical_event.dart';

List<List<HistoricalEvent>> groupNearbyEvents(
  List<HistoricalEvent> events,
  int zoom,
) {
  final threshold =
      360 / (1 << zoom.clamp(3, 20)) * (zoom <= 5 ? 70 : 50) / 256;
  final groups = <List<HistoricalEvent>>[];
  for (final event in events) {
    final index = groups.indexWhere(
      (group) =>
          (group.first.latitude - event.latitude).abs() < threshold * .6 &&
          (group.first.longitude - event.longitude).abs() < threshold,
    );
    if (index < 0) {
      groups.add([event]);
    } else {
      groups[index].add(event);
    }
  }
  return groups;
}
