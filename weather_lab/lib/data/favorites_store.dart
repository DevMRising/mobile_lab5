import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/city.dart';

class FavoritesStore {
  FavoritesStore(this.preferences);
  final SharedPreferences preferences;
  static const _key = 'favorite_cities';

  List<City> read() => (preferences.getStringList(_key) ?? [])
      .map((item) => City.fromJson(jsonDecode(item) as Map<String, dynamic>))
      .toList();

  Future<void> save(List<City> cities) async {
    final saved = await preferences.setStringList(
      _key,
      cities.map((city) => jsonEncode(city.json)).toList(),
    );
    if (!saved) throw StateError('Could not save favorite cities');
  }
}
