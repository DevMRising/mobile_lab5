import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_lab/data/favorites_store.dart';
import 'package:weather_lab/data/weather_api_client.dart';
import 'package:weather_lab/data/weather_repository.dart';
import 'package:weather_lab/state/weather_state.dart';
import 'package:weather_lab/ui/weather_screen.dart';

import 'weather_fixture.dart';

void main() {
  testWidgets('search, network errors, retry, forecast and favorites', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final store = FavoritesStore(await SharedPreferences.getInstance());
    var offline = false;
    var status = 200;
    var requests = 0;
    final client = MockClient((request) async {
      requests++;
      if (offline) throw http.ClientException('offline', request.url);
      if (status != 200) return http.Response('', status);
      final result = request.url.path.endsWith('forecast')
          ? forecastFixture
          : request.url.queryParameters['name'] == 'Омск'
          ? {
              'results': [cityFixture],
            }
          : <String, Object>{};
      return http.Response.bytes(utf8.encode(jsonEncode(result)), 200);
    });
    final state = WeatherState(
      WeatherRepository(WeatherApiClient(client)),
      store,
    );
    addTearDown(client.close);
    addTearDown(state.dispose);
    await tester.pumpWidget(MaterialApp(home: WeatherScreen(state: state)));

    Future<void> search(String query) async {
      await tester.enterText(find.byType(TextField), query);
      await tester.tap(find.byTooltip('Найти город'));
      await tester.pumpAndSettle();
    }

    await search('  ');
    expect(requests, 0);
    expect(find.text('Введите название города.'), findsOneWidget);
    await search('qzxqzxqzx');
    expect(find.textContaining('Город не найден'), findsOneWidget);

    offline = true;
    await search('Омск');
    expect(find.textContaining('Проверьте интернет'), findsOneWidget);
    offline = false;
    for (final error in [404, 500]) {
      status = error;
      await tester.tap(find.text('Повторить'));
      await tester.pumpAndSettle();
      expect(find.textContaining('HTTP $error'), findsOneWidget);
    }

    status = 200;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Омск').last);
    await tester.pumpAndSettle();
    expect(find.text('-5 °C'), findsOneWidget);
    expect(find.text('Давление 1000 гПа'), findsOneWidget);
    expect(state.weather!.forecast, hasLength(4));

    await tester.tap(find.byTooltip('В избранное'));
    await tester.pumpAndSettle();
    expect(store.read().single.name, 'Омск');
    await tester.tap(find.byTooltip('Убрать из избранного'));
    await tester.pumpAndSettle();
    expect(store.read(), isEmpty);
    expect(tester.takeException(), isNull);
  });
}
