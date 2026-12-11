// ============================================================
// services/sample_countries.dart : demo data, same shape as the API
// Used only when no RC_API_KEY is passed. Delete later if you want.
// ============================================================

Map<String, dynamic> _c(String name, String code, String? capital,
        String region, int pop, String? currency, double lat, double lng,
        double area) =>
    {
      'names': {'common': name},
      'codes': {'alpha_2': code},
      'flag': {
        'url_png': 'https://flags.restcountries.com/v5/w320/${code.toLowerCase()}.png'
      },
      'capitals': capital == null
          ? []
          : [
              {'name': capital}
            ],
      'region': region,
      'population': pop,
      'currencies': currency == null
          ? []
          : [
              {'code': currency}
            ],
      'coordinates': {'lat': lat, 'lng': lng},
      'area': {'kilometers': area},
    };

final List<Map<String, dynamic>> sampleCountriesJson = [
  _c('Tunisia', 'TN', 'Tunis', 'Africa', 12048847, 'TND', 34.0, 9.0, 163610),
  _c('France', 'FR', 'Paris', 'Europe', 68170228, 'EUR', 46.0, 2.0, 551695),
  _c('Japan', 'JP', 'Tokyo', 'Asia', 123294513, 'JPY', 36.0, 138.0, 377930),
  _c('Brazil', 'BR', 'Brasília', 'Americas', 212559409, 'BRL', -10.0, -55.0,
      8515767),
  _c('Egypt', 'EG', 'Cairo', 'Africa', 104258327, 'EGP', 27.0, 30.0, 1002450),
  _c('Canada', 'CA', 'Ottawa', 'Americas', 38781291, 'CAD', 60.0, -95.0,
      9984670),
  _c('Australia', 'AU', 'Canberra', 'Oceania', 25687041, 'AUD', -27.0, 133.0,
      7692024),
  _c('Italy', 'IT', 'Rome', 'Europe', 59554023, 'EUR', 42.83, 12.83, 301336),
  // Edge cases to test: no capital, no currency.
  _c('Bouvet Island', 'BV', null, 'Antarctic', 0, null, -54.43, 3.4, 49),
];
