// ============================================================
// models/country.dart : Country model with fromJson (DH-01)
// ============================================================

class Country {
  final String name;
  final String code; // alpha-2, lowercase-able (e.g. "TN")
  final String flagUrl;
  final String capital; // empty string if the country has no capital
  final String region;
  final int population;
  final String? currencyCode; // null if the country has no currency
  final double? lat;
  final double? lng;
  final double? areaKm2;

  const Country({
    required this.name,
    required this.code,
    required this.flagUrl,
    required this.capital,
    required this.region,
    required this.population,
    this.currencyCode,
    this.lat,
    this.lng,
    this.areaKm2,
  });

  // ---------- fromJson: matches the REST Countries v5 field names ----------
  factory Country.fromJson(Map<String, dynamic> json) {
    final names = (json['names'] as Map<String, dynamic>?) ?? {};
    final codes = (json['codes'] as Map<String, dynamic>?) ?? {};
    final flag = (json['flag'] as Map<String, dynamic>?) ?? {};
    final coords = (json['coordinates'] as Map<String, dynamic>?) ?? {};
    final area = (json['area'] as Map<String, dynamic>?) ?? {};
    final capitals = (json['capitals'] as List<dynamic>?) ?? [];
    final currencies = (json['currencies'] as List<dynamic>?) ?? [];

    final code = (codes['alpha_2'] as String?) ?? '';

    // Some countries have no capital or no currency: never crash on that.
    final capital = capitals.isNotEmpty
        ? ((capitals[0] as Map<String, dynamic>)['name'] as String? ?? '')
        : '';
    final currency = currencies.isNotEmpty
        ? (currencies[0] as Map<String, dynamic>)['code'] as String?
        : null;

    return Country(
      name: (names['common'] as String?) ?? 'Unknown',
      code: code,
      // Fallback: flags are also free without a key.
      flagUrl: (flag['url_png'] as String?) ??
          'https://flags.restcountries.com/v5/w320/${code.toLowerCase()}.png',
      capital: capital,
      region: (json['region'] as String?) ?? '',
      population: (json['population'] as num?)?.toInt() ?? 0,
      currencyCode: currency,
      lat: (coords['lat'] as num?)?.toDouble(),
      lng: (coords['lng'] as num?)?.toDouble(),
      areaKm2: (area['kilometers'] as num?)?.toDouble(),
    );
  }

  // ---------- Display helpers ----------
  String get capitalText => capital.isEmpty ? 'No capital' : capital;

  String get populationText => _withSpaces(population);

  String get areaText =>
      areaKm2 == null ? 'N/A' : '${_withSpaces(areaKm2!.round())} km²';

  static String _withSpaces(int n) => n.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (m) => ' ',
      );
}
