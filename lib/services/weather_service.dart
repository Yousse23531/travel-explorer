// ============================================================
// services/weather_service.dart : Open-Meteo, second API (DH-05)
// ============================================================
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather.dart';
import 'country_service.dart' show ApiException, ApiErrorType;

class WeatherService {
  final http.Client _client;
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  // ---------- Current weather from latitude / longitude (no key needed) ----------
  Future<Weather> fetchWeather(double lat, double lng) async {
    final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lng&current_weather=true');
    try {
      final response =
          await _client.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw ApiException(ApiErrorType.serverDown,
            'Weather service error (${response.statusCode}).');
      }
      return Weather.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
          ApiErrorType.noInternet, 'The weather service took too long.');
    } on http.ClientException {
      throw const ApiException(
          ApiErrorType.noInternet, 'No internet connection.');
    } on FormatException {
      throw const ApiException(
          ApiErrorType.serverDown, 'Unexpected weather answer.');
    }
  }
}
