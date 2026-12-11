import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PeriodDialog extends StatefulWidget {
  const PeriodDialog({
    super.key,
    required this.kazakh,
    this.english = false,
    this.from,
    this.to,
  });
  final bool kazakh, english;
  final int? from, to;

  @override
  State<PeriodDialog> createState() => _PeriodDialogState();
}

class _PeriodDialogState extends State<PeriodDialog> {
  late final TextEditingController _from;
  late final TextEditingController _to;
  final _form = GlobalKey<FormState>();
  String label(String ru, String kk, String en) => widget.english
      ? en
      : widget.kazakh
      ? kk
      : ru;

  @override
  void initState() {
    super.initState();
    _from = TextEditingController(text: widget.from?.toString() ?? '');
    _to = TextEditingController(text: widget.to?.toString() ?? '');
  }

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  String? _validate(String? text) {
    if (text == null || text.isEmpty) return null;
    final year = int.tryParse(text);
    return year == null || year < 1 || year > 9999
        ? label(
            'Год от 1 до 9999',
            'Жыл: 1–9999',
            'Enter a year from 1 to 9999',
          )
        : null;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(label('Период событий', 'Оқиғалар кезеңі', 'Event period')),
    content: SingleChildScrollView(
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label(
                'Границы включены. Пустое поле — без ограничения. ≈ — приблизительная или спорная дата: совпадение с годом возможно, но не доказано.',
                'Шеткі жылдар есепке алынады. Бос өріс — шектеусіз. ≈ — шамамен берілген немесе даулы мерзім: жылмен сәйкестік болуы мүмкін, бірақ дәлелденбеген.',
                'Both years are inclusive. Leave either field blank for an open range. The ≈ symbol marks an approximate or disputed date.',
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 6,
              children: [
                for (final century in [16, 17, 18, 19])
                  ActionChip(
                    label: Text(['XVI', 'XVII', 'XVIII', 'XIX'][century - 16]),
                    onPressed: () {
                      _from.text = '${(century - 1) * 100 + 1}';
                      _to.text = '${century * 100}';
                    },
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: const Key('period-from'),
              controller: _from,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: label('С года', 'Басталу жылы', 'From year'),
                hintText: '1465',
              ),
              validator: _validate,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('period-to'),
              controller: _to,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              decoration: InputDecoration(
                labelText: label('По год', 'Аяқталу жылы', 'To year'),
                hintText: '1643',
              ),
              validator: (text) {
                final invalid = _validate(text);
                if (invalid != null) return invalid;
                final from = int.tryParse(_from.text),
                    to = int.tryParse(_to.text);
                return from != null && to != null && from > to
                    ? label(
                        'Конец раньше начала',
                        'Аяқталу жылы басталу жылынан ерте болмауы керек',
                        'End year precedes start year',
                      )
                    : null;
              },
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        key: const Key('period-reset'),
        onPressed: () => Navigator.pop(context, (null, null)),
        child: Text(label('Сбросить', 'Тазалау', 'Reset')),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(label('Отмена', 'Бас тарту', 'Cancel')),
      ),
      FilledButton(
        key: const Key('period-apply'),
        onPressed: () {
          if (_form.currentState!.validate()) {
            Navigator.pop(context, (
              int.tryParse(_from.text),
              int.tryParse(_to.text),
            ));
          }
        },
        child: Text(label('Применить', 'Қолдану', 'Apply')),
      ),
    ],
  );
}
