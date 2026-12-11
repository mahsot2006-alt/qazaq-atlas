import 'package:flutter/material.dart';

class YearPickerSheet extends StatefulWidget {
  const YearPickerSheet({
    super.key,
    required this.kazakh,
    this.english = false,
    required this.minYear,
    required this.maxYear,
    required this.initialYear,
  });
  final bool kazakh, english;
  final int minYear, maxYear, initialYear;

  @override
  State<YearPickerSheet> createState() => _YearPickerSheetState();
}

class _YearPickerSheetState extends State<YearPickerSheet> {
  late int _year = widget.initialYear.clamp(widget.minYear, widget.maxYear);
  String label(String ru, String kk, String en) => widget.english
      ? en
      : widget.kazakh
      ? kk
      : ru;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label('Карта по годам', 'Жылдар бойынша карта', 'Map by year'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            label(
              'Выберите год для карты и ленты событий.',
              'Карта мен оқиғалар тізбегін көру үшін жылды таңдаңыз.',
              'Choose a year for the map and timeline.',
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                key: const Key('year-previous'),
                tooltip: label(
                  'На год раньше',
                  'Бір жыл бұрын',
                  'Previous year',
                ),
                onPressed: _year > widget.minYear
                    ? () => setState(() => _year--)
                    : null,
                icon: const Icon(Icons.remove),
              ),
              Expanded(
                child: Text(
                  '$_year',
                  key: const Key('year-value'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton.filledTonal(
                key: const Key('year-next'),
                tooltip: label('На год позже', 'Бір жылдан кейін', 'Next year'),
                onPressed: _year < widget.maxYear
                    ? () => setState(() => _year++)
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          Slider(
            key: const Key('year-slider'),
            min: widget.minYear.toDouble(),
            max: widget.maxYear.toDouble(),
            divisions: widget.maxYear > widget.minYear
                ? widget.maxYear - widget.minYear
                : null,
            value: _year.toDouble(),
            label: '$_year',
            onChanged: widget.maxYear > widget.minYear
                ? (value) => setState(() => _year = value.round())
                : null,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text('${widget.minYear}'), Text('${widget.maxYear}')],
          ),
          const SizedBox(height: 16),
          Text(
            label(
              '≈ Приблизительные даты означают возможное совпадение с годом. Золотая заливка показывает обзорную реконструкцию территории, если для года есть данные.',
              '≈ Шамамен берілген мерзімдер жылмен ықтимал сәйкестікті білдіреді. Жылға дерек бар болса, алтын түсті аумақ шолу реконструкциясын көрсетеді.',
              'Approximate dates indicate a possible match. Gold shading shows the territory where a reconstruction is available for that year.',
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          FilledButton(
            key: const Key('apply-year'),
            onPressed: () => Navigator.pop(context, (_year, _year)),
            child: Text(
              label('Показать события', 'Оқиғаларды көрсету', 'Show events'),
            ),
          ),
          TextButton(
            key: const Key('all-years'),
            onPressed: () => Navigator.pop<(int?, int?)>(context, (null, null)),
            child: Text(label('Все годы', 'Барлық жылдар', 'All years')),
          ),
        ],
      ),
    ),
  );
}
