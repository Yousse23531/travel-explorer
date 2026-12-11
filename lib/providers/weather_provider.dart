// ============================================================
// providers/weather_provider.dart : weather state for the Detail screen
// ============================================================
import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../models/weather.dart';
import '../services/country_service.dart' show ApiException, ApiErrorType;
import '../services/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _service;
  WeatherProvider({WeatherService? service})
      : _service = service ?? WeatherService();

  Weather? _weather;
  bool _loading = false;
  String? _error;

  // ---------- Getters ----------
  Weather? get weather => _weather;
  bool get loading => _loading;
  String? get error => _error;

  // ---------- Chain the 2nd API from the country's coordinates ----------
  Future<void> load(Country country) async {
    if (country.lat == null || country.lng == null) {
      _error = 'No coordinates available for this country.';
      notifyListeners();
      return;
    }
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _weather = await _service.fetchWeather(country.lat!, country.lng!);
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Unexpected error: $e';
    }
    _loading = false;
    notifyListeners();
  }
}
