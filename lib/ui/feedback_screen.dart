import 'package:flutter/material.dart';

import 'design/atlas_contours.dart';

import 'package:flutter/services.dart';

import '../data/historical_event.dart';
import '../data/regions.dart';

const atlasAuthorEmail = 'mahsot.2006@gmail.com';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({
    super.key,
    required this.kazakh,
    this.event,
    this.initialRegion,
    this.correction = false,
  });
  final bool kazakh, correction;
  final HistoricalEvent? event;
  final String? initialRegion;

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _date = TextEditingController();
  final _place = TextEditingController();
  final _source = TextEditingController();
  final _reply = TextEditingController();
  late bool _correction;
  String? _region;
  bool _opening = false;
  String tr(String ru, String kk) => widget.kazakh ? kk : ru;

  @override
  void initState() {
    super.initState();
    _correction = widget.correction || widget.event != null;
    _region = widget.initialRegion ?? widget.event?.regionIds.firstOrNull;
    _title.text = widget.event?.title(widget.kazakh) ?? '';
    _date.text = widget.event?.displayDate(widget.kazakh) ?? '';
    _place.text = widget.event?.place(widget.kazakh) ?? '';
  }

  @override
  void dispose() {
    for (final control in [
      _title,
      _description,
      _date,
      _place,
      _source,
      _reply,
    ]) {
      control.dispose();
    }
    super.dispose();
  }

  String get _draft => [
    'QAZAQ ATLAS · ${_correction ? "Исправление / Түзету" : "Предложение события / Оқиға ұсынысы"}',
    'Событие / Оқиға: ${_title.text.trim()}',
    if (widget.event != null) 'ID: ${widget.event!.id}',
    if (_region != null)
      'Регион / Өңір: ${kazakhstanRegions.singleWhere((r) => r.id == _region).nameRu}',
    if (_date.text.trim().isNotEmpty) 'Дата / Мерзім: ${_date.text.trim()}',
    if (_place.text.trim().isNotEmpty) 'Место / Орын: ${_place.text.trim()}',
    '',
    _description.text.trim(),
    '',
    if (_source.text.trim().isNotEmpty)
      'Источники / Дереккөздер: ${_source.text.trim()}',
    if (_reply.text.trim().isNotEmpty)
      'Ответить / Жауап: ${_reply.text.trim()}',
  ].join('\n');

  Future<void> _copy() async {
    if (!_form.currentState!.validate()) return;
    await Clipboard.setData(ClipboardData(text: _draft));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          showCloseIcon: true,
          content: Text(
            tr(
              'Обращение скопировано. Отправьте его на $atlasAuthorEmail.',
              'Өтініш көшірілді. Оны $atlasAuthorEmail мекенжайына жіберіңіз.',
            ),
          ),
        ),
      );
  }

  Future<void> _email() async {
    if (!_form.currentState!.validate() || _opening) return;
    setState(() => _opening = true);
    final subject =
        'QAZAQ ATLAS: ${_correction ? "исправление" : "новое событие"} — ${_title.text.trim()}';
    final uri = Uri(
      scheme: 'mailto',
      path: atlasAuthorEmail,
      query:
          'subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(_draft)}',
    );
    bool opened = false;
    try {
      opened =
          await const MethodChannel('qazaq_atlas/contact')
              .invokeMethod<bool>('openEmail', uri.toString()) ??
          false;
    } on PlatformException {
      opened = false;
    } on MissingPluginException {
      opened = false;
    }
    if (!mounted) return;
    setState(() => _opening = false);
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          showCloseIcon: true,
          content: Text(
            opened
                ? tr(
                    'Письмо подготовлено. Проверьте и отправьте его в почтовом приложении.',
                    'Хаттың нобайы дайын. Оны пошта қолданбасында тексеріп, жіберіңіз.',
                  )
                : tr(
                    'Почтовое приложение не найдено. Скопируйте обращение и отправьте его автору.',
                    'Пошта қолданбасы табылмады. Өтінішті көшіріп, авторға жіберіңіз.',
                  ),
          ),
        ),
      );
  }

  Widget _field(
    TextEditingController controller,
    String ru,
    String kk, {
    int lines = 1,
    bool required = false,
    int limit = 200,
    String? id,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      key: id == null ? null : Key('feedback-$id'),
      controller: controller,
      minLines: lines,
      maxLines: lines + 2,
      maxLength: limit,
      decoration: InputDecoration(
        labelText: tr(ru, kk),
        border: const OutlineInputBorder(),
        alignLabelWithHint: true,
      ),
      validator: required
          ? (value) => value == null || value.trim().isEmpty
                ? tr('Заполните это поле', 'Бұл өрісті толтырыңыз')
                : null
          : null,
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      foregroundColor: Colors.white,
      titleTextStyle: Theme.of(context).textTheme.titleLarge
          ?.copyWith(color: Colors.white),
      flexibleSpace: const AtlasContours(),
      title: Text(tr('Связаться с автором', 'Авторға хабарласу')),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                tr(
                  'Помогите сделать атлас точнее',
                  'Атласты нақтылауға көмектесіңіз',
                ),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              const SelectableText(atlasAuthorEmail),
              const SizedBox(height: 12),
              Text(
                tr(
                  'Предложите событие или опишите неточность. По возможности укажите книгу, страницу или ссылку. Изменения добавляются после проверки.',
                  'Оқиға ұсыныңыз немесе дәлсіздікті сипаттаңыз. Мүмкін болса, кітапты, бетті немесе сілтемені көрсетіңіз. Өзгерістер тексерілгеннен кейін қосылады.',
                ),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<bool>(
                initialValue: _correction,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: tr('Тип обращения', 'Өтініш түрі'),
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                    value: false,
                    child: Text(tr('Предложить событие', 'Оқиға ұсыну')),
                  ),
                  DropdownMenuItem(
                    value: true,
                    child: Text(
                      tr('Исправить неточность', 'Дәлсіздікті түзету'),
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => _correction = value!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _region,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: tr('Область или город', 'Облыс немесе қала'),
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final region in kazakhstanRegions)
                    DropdownMenuItem(
                      value: region.id,
                      child: Text(
                        region.name(widget.kazakh),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _region = value),
              ),
              const SizedBox(height: 20),
              _field(
                _title,
                'Название события',
                'Оқиға атауы',
                id: 'title',
                required: true,
                limit: 120,
              ),
              _field(
                _date,
                'Год или период (если известен)',
                'Жыл немесе кезең (белгілі болса)',
              ),
              _field(_place, 'Где произошло', 'Қай жерде болды'),
              _field(
                _description,
                'Что добавить или исправить',
                'Не қосу немесе түзету керек',
                id: 'description',
                required: true,
                lines: 5,
                limit: 4000,
              ),
              _field(
                _source,
                'Книга, страница или ссылка',
                'Кітап, бет немесе сілтеме',
                lines: 2,
                limit: 1000,
              ),
              _field(
                _reply,
                'Как ответить вам (необязательно)',
                'Жауап алуға арналған байланыс дерегі (міндетті емес)',
              ),
              Text(
                tr(
                  'Приложение откроет черновик письма. Отправку подтверждаете вы. Можно также скопировать текст и отправить его самостоятельно.',
                  'Қолданба хаттың нобайын ашады. Жіберуді өзіңіз растайсыз. Мәтінді көшіріп, өзіңіз де жібере аласыз.',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('feedback-email'),
                onPressed: _opening ? null : _email,
                icon: const Icon(Icons.mail_outline),
                label: Text(tr('Открыть письмо', 'Хатты ашу')),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('feedback-copy'),
                onPressed: _copy,
                icon: const Icon(Icons.copy_outlined),
                label: Text(tr('Скопировать обращение', 'Өтінішті көшіру')),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
