import 'package:flutter/material.dart';

import '../models/city.dart';
import '../state/weather_state.dart';
import 'current_weather_card.dart';
import 'forecast_list.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key, required this.state});
  final WeatherState state;

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _query = TextEditingController();
  WeatherState get state => widget.state;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    state.search(_query.text);
  }

  void _open(City city) {
    FocusScope.of(context).unfocus();
    _query.text = city.name;
    state.open(city);
  }

  Future<void> _toggleFavorite(City city) async {
    try {
      await state.toggleFavorite(city);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось сохранить избранное.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Прогноз погоды')),
    body: SafeArea(
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _query,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  decoration: InputDecoration(
                    labelText: 'Город',
                    hintText: 'Например, Ханты-Мансийск',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: 'Найти город',
                      onPressed: _search,
                      icon: const Icon(Icons.search),
                    ),
                  ),
                ),
                if (state.favorites.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('Избранное'),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final city in state.favorites)
                        ActionChip(
                          label: Text(city.name),
                          onPressed: () => _open(city),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                ..._content(),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  List<Widget> _content() => switch (state.status) {
    WeatherStatus.idle => [Text(state.message)],
    WeatherStatus.loading => [
      const LinearProgressIndicator(),
      const Padding(
        padding: EdgeInsets.only(top: 12),
        child: Text('Загрузка…'),
      ),
    ],
    WeatherStatus.empty => [const Text('Город не найден. Проверьте название.')],
    WeatherStatus.results => [
      const Text('Выберите город'),
      for (final city in state.matches)
        ListTile(
          leading: const Icon(Icons.location_on_outlined),
          title: Text(city.name),
          subtitle: city.location.isEmpty ? null : Text(city.location),
          onTap: () => _open(city),
        ),
    ],
    WeatherStatus.error => [
      Text(state.message),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: FilledButton(
          onPressed: state.retry,
          child: const Text('Повторить'),
        ),
      ),
    ],
    WeatherStatus.ready => [
      CurrentWeatherCard(
        city: state.city!,
        weather: state.weather!.current,
        favorite: state.isFavorite(state.city!),
        onFavorite: state.savingFavorite
            ? null
            : () => _toggleFavorite(state.city!),
      ),
      const SizedBox(height: 20),
      ForecastList(days: state.weather!.forecast),
      const SizedBox(height: 12),
      const Text('Данные о погоде: Open-Meteo'),
    ],
  };
}
