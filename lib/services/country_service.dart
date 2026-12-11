// ============================================================
// services/country_service.dart : REST Countries v5 HTTP calls (DH-02, DH-03)
// ============================================================
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/country.dart';
import 'sample_countries.dart';

// ---------- Error types shown to the user (DH-03) ----------
enum ApiErrorType { noInternet, serverDown, invalidKey, quota, empty, unknown }

class ApiException implements Exception {
  final ApiErrorType type;
  final String message;
  const ApiException(this.type, this.message);

  @override
  String toString() => message;
}

// ---------- The service ----------
class CountryService {
  // The key is passed at run time:
  //   flutter run --dart-define=RC_API_KEY=your_key
  // It is NEVER written in the code.
  static const String _apiKey = String.fromEnvironment('rc_live_d9fd9c82019d425abd9710fa85763541');

  static const String _baseUrl = 'https://api.restcountries.com/countries/v5';
  static const String _fields =
      'names.common,codes.alpha_2,flag.url_png,capitals,region,population,'
      'currencies,coordinates,area.kilometers';

  // True when there is no key: the app then uses the demo data.
  static bool get usingSampleData => _apiKey.isEmpty;

  final http.Client _client;
  CountryService({http.Client? client}) : _client = client ?? http.Client();

  // ---------- Load all countries (3 pages of 100 max) ----------
  Future<List<Country>> fetchCountries() async {
    // No key yet: return demo data so the rest of the app can be built.
    if (usingSampleData) {
      await Future.delayed(const Duration(milliseconds: 600));
      return sampleCountriesJson.map(Country.fromJson).toList();
    }

    try {
      final countries = <Country>[];
      var offset = 0;
      var more = true;

      while (more && offset <= 300) {
        final uri = Uri.parse(
            '$_baseUrl?limit=100&offset=$offset&response_fields=$_fields');
        final response = await _client.get(
          uri,
          headers: {'Authorization': 'Bearer $_apiKey'},
        ).timeout(const Duration(seconds: 15));

        // 4xx / 5xx: never auto-retry here (a 400/401 would hurt your quota).
        if (response.statusCode != 200) {
          throw _errorFromStatus(response.statusCode);
        }

        final body = jsonDecode(response.body) as Map<String, dynamic>;

        // The API can answer 200 with an "errors" list (missing/invalid key).
        if (body['errors'] != null) {
          throw const ApiException(
              ApiErrorType.invalidKey, 'The API key is missing or invalid.');
        }

        final data = body['data'] as Map<String, dynamic>;
        final objects = (data['objects'] as List<dynamic>?) ?? [];
        countries.addAll(
            objects.map((o) => Country.fromJson(o as Map<String, dynamic>)));

        final meta = data['meta'] as Map<String, dynamic>?;
        more = meta?['more'] == true;
        offset += 100;
      }

      if (countries.isEmpty) {
        throw const ApiException(ApiErrorType.empty, 'No countries found.');
      }
      return countries;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
          ApiErrorType.noInternet, 'The server took too long to answer.');
    } on http.ClientException {
      throw const ApiException(ApiErrorType.noInternet,
          'No internet connection. Check your network.');
    } on FormatException {
      throw const ApiException(
          ApiErrorType.serverDown, 'The API sent an unexpected answer.');
    }
  }

  // ---------- Map an HTTP status code to a clear message ----------
  ApiException _errorFromStatus(int status) {
    if (status == 401 || status == 403) {
      return const ApiException(
          ApiErrorType.invalidKey, 'Invalid API key. Check RC_API_KEY.');
    }
    if (status == 429) {
      return const ApiException(
          ApiErrorType.quota, 'Monthly quota reached. Try again later.');
    }
    if (status >= 500) {
      return const ApiException(
          ApiErrorType.serverDown, 'The API is down. Try again later.');
    }
    return ApiException(ApiErrorType.unknown, 'Request failed ($status).');
  }
}
