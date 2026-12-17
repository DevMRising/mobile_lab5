class Weather {
  Weather.fromJson(Map<String, dynamic> json)
    : current = CurrentWeather.fromJson(
        json['current'] as Map<String, dynamic>,
      ),
      forecast = ForecastDay.fromDaily(json['daily'] as Map<String, dynamic>);

  final CurrentWeather current;
  final List<ForecastDay> forecast;
}

class CurrentWeather {
  CurrentWeather.fromJson(Map<String, dynamic> json)
    : temperature = json['temperature_2m'] as num,
      humidity = json['relative_humidity_2m'] as num,
      wind = json['wind_speed_10m'] as num,
      pressure = json['surface_pressure'] as num?,
      code = json['weather_code'] as int;

  final num temperature;
  final num humidity;
  final num wind;
  final num? pressure;
  final int code;
}

class ForecastDay {
  const ForecastDay(this.date, this.low, this.high, this.code);

  final DateTime date;
  final num low;
  final num high;
  final int code;

  static List<ForecastDay> fromDaily(Map<String, dynamic> json) {
    final dates = json['time'] as List<dynamic>;
    final lows = json['temperature_2m_min'] as List<dynamic>;
    final highs = json['temperature_2m_max'] as List<dynamic>;
    final codes = json['weather_code'] as List<dynamic>;
    if (dates.length < 3 ||
        [lows, highs, codes].any((values) => values.length != dates.length)) {
      throw const FormatException('Incomplete daily forecast');
    }
    return List.generate(
      dates.length,
      (index) => ForecastDay(
        DateTime.parse(dates[index] as String),
        lows[index] as num,
        highs[index] as num,
        codes[index] as int,
      ),
    );
  }
}
