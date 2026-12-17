import 'package:flutter/material.dart';

import '../models/city.dart';
import '../models/weather.dart';
import 'weather_condition.dart';

class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    super.key,
    required this.city,
    required this.weather,
    required this.favorite,
    required this.onFavorite,
  });

  final City city;
  final CurrentWeather weather;
  final bool favorite;
  final VoidCallback? onFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (description, icon) = weatherCondition(weather.code);
    final pressure = weather.pressure;
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(city.name, style: theme.textTheme.headlineSmall),
                ),
                IconButton(
                  onPressed: onFavorite,
                  tooltip: favorite ? 'Убрать из избранного' : 'В избранное',
                  icon: Icon(favorite ? Icons.star : Icons.star_border),
                ),
              ],
            ),
            if (city.location.isNotEmpty) Text(city.location),
            const SizedBox(height: 16),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              children: [
                Icon(icon, size: 44, semanticLabel: description),
                Text(
                  '${weather.temperature.round()} °C',
                  style: theme.textTheme.displayMedium,
                ),
              ],
            ),
            Text(description, style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Chip(label: Text('Влажность ${weather.humidity.round()} %')),
                Chip(
                  label: Text('Ветер ${weather.wind.toStringAsFixed(1)} м/с'),
                ),
                if (pressure != null)
                  Chip(label: Text('Давление ${pressure.round()} гПа')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
