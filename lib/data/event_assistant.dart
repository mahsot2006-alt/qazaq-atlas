import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../data/chronology.dart';
import '../data/historical_event.dart';

class EventAssistantFailure implements Exception {
  const EventAssistantFailure(this.code);
  final String code;
}

Future<String> askEventAssistant(
  HistoricalEvent event,
  String question,
  bool kazakh,
) async {
  const address = String.fromEnvironment(
    'ATLAS_ASSISTANT_URL',
    defaultValue: 'http://127.0.0.1:8765/ask',
  );
  final details = event.details;
  final passages = [
    event.title(kazakh),
    event.displayDate(kazakh),
    event.locationLabel(kazakh),
    event.summary(kazakh),
    event.note(kazakh),
    if (details != null) ...[
      details.context(kazakh),
      details.course(kazakh),
      details.impact(kazakh),
    ],
    for (final step in eventChronologies[event.id] ?? <ChronologyStep>[])
      '${step.displayDate(kazakh)} · ${step.title(kazakh)}\n${step.text(kazakh)}',
  ];
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
  try {
    final request = await client.postUrl(Uri.parse(address));
    request.headers.contentType = ContentType.json;
    request.followRedirects = false;
    final bodyBytes = utf8.encode(
      jsonEncode({
        'language': kazakh ? 'kk' : 'ru',
        'question': question,
        'material': passages.join('\n\n'),
      }),
    );
    request.contentLength = bodyBytes.length;
    request.add(bodyBytes);
    final response = await request.close().timeout(const Duration(seconds: 32));
    final text = await response
        .transform(utf8.decoder)
        .join()
        .timeout(const Duration(seconds: 5));
    final body = jsonDecode(text);
    if (body is Map<String, dynamic>) {
      if (response.statusCode == 200 && body['answer'] is String) {
        final answer = body['answer'] as String;
        if (answer.trim().isNotEmpty) return answer.trim();
      }
      if (body['error'] case final String code) {
        throw EventAssistantFailure(code);
      }
    }
    throw const EventAssistantFailure('service');
  } on TimeoutException {
    throw const EventAssistantFailure('timeout');
  } on IOException {
    throw const EventAssistantFailure('connection');
  } on FormatException {
    throw const EventAssistantFailure('service');
  } finally {
    client.close(force: true);
  }
}
