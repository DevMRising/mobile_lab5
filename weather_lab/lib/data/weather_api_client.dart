import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/city.dart';

class WeatherFailure implements Exception {
  const WeatherFailure(this.message);
  final String message;
}

class WeatherApiClient {
  WeatherApiClient(this.client);
  final http.Client client;

  Future<Map<String, dynamic>> search(String query) => _get(
    Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': query,
      'count': '8',
      'language': 'ru',
    }),
  );

  Future<Map<String, dynamic>> forecast(City city) => _get(
    Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '${city.latitude}',
      'longitude': '${city.longitude}',
      'timezone': 'auto',
      'forecast_days': '4',
      'wind_speed_unit': 'ms',
      'current':
          'temperature_2m,relative_humidity_2m,wind_speed_10m,surface_pressure,weather_code',
      'daily': 'temperature_2m_min,temperature_2m_max,weather_code',
    }),
  );

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final http.Response response;
    try {
      response = await client.get(uri).timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const WeatherFailure('Сервис долго не отвечает.');
    } on http.ClientException {
      throw const WeatherFailure(
        'Не удалось подключиться. Проверьте интернет.',
      );
    }
    final status = response.statusCode;
    if (status == 404) {
      throw const WeatherFailure('Ресурс погоды недоступен (HTTP 404).');
    }
    if (status >= 500) {
      throw WeatherFailure('Ошибка сервиса погоды (HTTP $status).');
    }
    if (status != 200) {
      throw WeatherFailure('Запрос отклонён (HTTP $status).');
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }
}
