import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'data/favorites_store.dart';
import 'data/weather_api_client.dart';
import 'data/weather_repository.dart';
import 'state/weather_state.dart';
import 'ui/weather_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final repository = WeatherRepository(WeatherApiClient(http.Client()));
  final state = WeatherState(repository, FavoritesStore(preferences));
  runApp(
    MaterialApp(
      title: 'Прогноз погоды',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF176B72)),
      home: WeatherScreen(state: state),
    ),
  );
}
