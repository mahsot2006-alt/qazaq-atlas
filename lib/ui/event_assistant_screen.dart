import 'package:flutter/material.dart';

import 'design/atlas_contours.dart';

import 'package:flutter/services.dart';

import '../data/event_assistant.dart';
import '../data/historical_event.dart';

class EventAssistantScreen extends StatefulWidget {
  const EventAssistantScreen({
    super.key,
    required this.event,
    required this.kazakh,
  });

  final HistoricalEvent event;
  final bool kazakh;

  @override
  State<EventAssistantScreen> createState() => _EventAssistantScreenState();
}

class _EventAssistantScreenState extends State<EventAssistantScreen> {
  final _input = TextEditingController();
  String? _question, _answer, _error;
  bool _loading = false;

  String tr(String ru, String kk) => widget.kazakh ? kk : ru;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _ask(String value) async {
    final question = value.trim();
    if (_loading || question.isEmpty || question.length > 400) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _question = question;
      _loading = true;
      _answer = _error = null;
    });
    try {
      final answer = await askEventAssistant(
        widget.event,
        question,
        widget.kazakh,
      );
      if (mounted) setState(() => _answer = answer);
    } on EventAssistantFailure catch (error) {
      if (mounted) setState(() => _error = error.code);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _message(String code) => switch (code) {
    'quota' => tr(
      'Достигнут лимит Gemini. Попробуйте позже.',
      'Gemini сұрау шегіне жетті. Кейінірек қайталап көріңіз.',
    ),
    'config' => tr(
      'На сервере нужно настроить ключ Gemini.',
      'Серверде Gemini кілтін баптау қажет.',
    ),
    'connection' => tr(
      'Нет связи с сервером атласа. Проверьте подключение.',
      'Атлас серверіне қосылу мүмкін болмады. Байланысты тексеріңіз.',
    ),
    'timeout' => tr(
      'Ответ занял слишком много времени. Попробуйте ещё раз.',
      'Жауап кешікті. Қайталап көріңіз.',
    ),
    _ => tr(
      'Ответ пока недоступен. Попробуйте ещё раз.',
      'Жауап әзірше қолжетімсіз. Қайталап көріңіз.',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final event = widget.event;
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        titleTextStyle: Theme.of(context).textTheme.titleLarge
            ?.copyWith(color: Colors.white),
        flexibleSpace: const AtlasContours(),
        title: Text(tr('Помощник атласа', 'Атлас көмекшісі')),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.auto_awesome, color: colors.onSecondaryContainer),
                  const SizedBox(height: 12),
                  Text(
                    event.title(widget.kazakh),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.displayDate(widget.kazakh),
                    style: TextStyle(color: colors.onSecondaryContainer),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              tr(
                'Вопрос и текст карточки отправляются Gemini. Сверяйте ответ с источниками атласа.',
                'Сұрақ пен оқиға мәтіні Gemini қызметіне жіберіледі. Жауапты атлас дереккөздерімен салыстырыңыз.',
              ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final prompt in [
                  tr('Объясни проще', 'Қарапайым тілмен түсіндір'),
                  tr('Почему это важно?', 'Бұл неліктен маңызды?'),
                  tr('Что известно точно?', 'Нақты не белгілі?'),
                ])
                  ActionChip(
                    label: Text(prompt),
                    onPressed: _loading ? null : () => _ask(prompt),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _input,
              enabled: !_loading,
              minLines: 1,
              maxLines: 3,
              maxLength: 400,
              textInputAction: TextInputAction.send,
              onSubmitted: _ask,
              decoration: InputDecoration(
                hintText: tr(
                  'Ваш вопрос об этом событии',
                  'Осы оқиға туралы сұрағыңыз',
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: _loading ? null : () => _ask(_input.text),
                icon: const Icon(Icons.arrow_upward),
                label: Text(tr('Спросить', 'Сұрау')),
              ),
            ),
            if (_question != null) ...[
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(4),
                    ),
                  ),
                  child: Text(
                    _question!,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (_loading) const LinearProgressIndicator(),
              if (_error case final error?) ...[
                Text(_message(error)),
                TextButton(
                  onPressed: () => _ask(_question!),
                  child: Text(tr('Повторить', 'Қайталау')),
                ),
              ],
              if (_answer case final answer?)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SelectableText(
                      answer,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                    ),
                  ),
                ),
            ],
            if (event.allSources.isNotEmpty)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                leading: const Icon(Icons.menu_book_outlined),
                title: Text(tr('Источники карточки', 'Оқиға дереккөздері')),
                children: [
                  for (final source in event.allSources)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(source.title),
                      trailing: IconButton(
                        tooltip: tr('Скопировать ссылку', 'Сілтемені көшіру'),
                        icon: const Icon(Icons.copy_outlined),
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: source.url),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  tr('Ссылка скопирована', 'Сілтеме көшірілді'),
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
