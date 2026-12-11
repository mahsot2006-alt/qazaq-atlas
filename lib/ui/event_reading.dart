import 'package:flutter/material.dart';

import '../data/historical_event.dart';

class EventReading extends StatelessWidget {
  const EventReading({super.key, required this.details, required this.kazakh});
  final EventDetails details;
  final bool kazakh;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (id, title, text) in [
        (
          'context',
          kazakh ? 'Алғышарттар мен қатысушылар' : 'Предпосылки и участники',
          details.context(kazakh),
        ),
        (
          'course',
          kazakh ? 'Оқиғалардың дамуы' : 'Как развивались события',
          details.course(kazakh),
        ),
        (
          'impact',
          kazakh ? 'Маңызы мен салдары' : 'Значение и последствия',
          details.impact(kazakh),
        ),
      ]) ...[
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        SelectableText(
          text,
          key: Key('reading-$id'),
          style: const TextStyle(fontSize: 16, height: 1.6),
        ),
        const SizedBox(height: 24),
      ],
    ],
  );
}
