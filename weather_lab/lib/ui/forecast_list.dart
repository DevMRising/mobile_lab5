import 'package:flutter/material.dart';

import '../models/weather.dart';
import 'weather_condition.dart';

class ForecastList extends StatelessWidget {
  const ForecastList({super.key, required this.days});
  final List<ForecastDay> days;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Прогноз по дням', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      for (final day in days) _ForecastRow(day),
    ],
  );
}

class _ForecastRow extends StatelessWidget {
  const _ForecastRow(this.day);
  final ForecastDay day;

  @override
  Widget build(BuildContext context) {
    final (description, icon) = weatherCondition(day.code);
    final date = day.date;
    final dayNumber = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        leading: Icon(icon),
        title: Text('$dayNumber.$month · $description'),
        subtitle: Text(
          'Мин. ${day.low.round()} °C  /  Макс. ${day.high.round()} °C',
        ),
      ),
    );
  }
}
