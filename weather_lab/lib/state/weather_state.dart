import 'package:flutter/foundation.dart';

import '../data/favorites_store.dart';
import '../data/weather_api_client.dart';
import '../data/weather_repository.dart';
import '../models/city.dart';
import '../models/weather.dart';

enum WeatherStatus { idle, loading, empty, results, ready, error }

class WeatherState extends ChangeNotifier {
  WeatherState(this.repository, this.store) : favorites = store.read();

  final WeatherRepository repository;
  final FavoritesStore store;
  List<City> favorites;
  bool savingFavorite = false;
  WeatherStatus status = WeatherStatus.idle;
  String message = 'Введите название города, чтобы узнать погоду.';
  List<City> matches = [];
  Weather? weather;
  City? city;
  Future<void> Function()? retry;
  int _request = 0;

  Future<void> search(String input) async {
    final query = input.trim();
    if (query.isEmpty) {
      _request++;
      status = WeatherStatus.idle;
      message = 'Введите название города.';
      notifyListeners();
      return;
    }
    await _load(() => repository.search(query), (results) {
      matches = results;
      status = results.isEmpty ? WeatherStatus.empty : WeatherStatus.results;
    }, () => search(query));
  }

  Future<void> open(City selected) =>
      _load(() => repository.forecast(selected), (data) {
        city = selected;
        weather = data;
        status = WeatherStatus.ready;
      }, () => open(selected));

  Future<void> _load<T>(
    Future<T> Function() fetch,
    void Function(T) apply,
    Future<void> Function() repeat,
  ) async {
    final request = ++_request;
    status = WeatherStatus.loading;
    retry = repeat;
    notifyListeners();
    try {
      final result = await fetch();
      if (request != _request) return;
      apply(result);
    } catch (error) {
      if (request != _request) return;
      status = WeatherStatus.error;
      message = error is WeatherFailure
          ? error.message
          : 'Не удалось прочитать данные погоды.';
    }
    notifyListeners();
  }

  bool isFavorite(City city) => favorites.any((item) => item.id == city.id);

  Future<void> toggleFavorite(City city) async {
    if (savingFavorite) return;
    savingFavorite = true;
    notifyListeners();
    final updated = isFavorite(city)
        ? favorites.where((item) => item.id != city.id).toList()
        : [...favorites, city];
    try {
      await store.save(updated);
      favorites = updated;
    } finally {
      savingFavorite = false;
      notifyListeners();
    }
  }
}
