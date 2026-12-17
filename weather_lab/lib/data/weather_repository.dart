import '../models/city.dart';
import '../models/weather.dart';
import 'weather_api_client.dart';

class WeatherRepository {
  const WeatherRepository(this.api);
  final WeatherApiClient api;

  Future<List<City>> search(String query) async {
    final json = await api.search(query);
    final results = json['results'] as List<dynamic>? ?? [];
    return results
        .map((item) => City.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Weather> forecast(City city) async =>
      Weather.fromJson(await api.forecast(city));
}
