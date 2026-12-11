// ============================================================
// models/weather.dart : current weather from Open-Meteo
// ============================================================

class Weather {
  final double temperature; // °C
  final double windSpeed; // km/h
  final int weatherCode;

  const Weather({
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
  });

  // ---------- fromJson: reads the "current_weather" object ----------
  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current_weather'] as Map<String, dynamic>?;
    if (current == null) {
      throw const FormatException('current_weather missing');
    }
    return Weather(
      temperature: (current['temperature'] as num).toDouble(),
      windSpeed: (current['windspeed'] as num).toDouble(),
      weatherCode: (current['weathercode'] as num).toInt(),
    );
  }

  // ---------- Human-readable description of the WMO weather code ----------
  String get description {
    if (weatherCode == 0) return 'Clear sky';
    if (weatherCode <= 3) return 'Partly cloudy';
    if (weatherCode == 45 || weatherCode == 48) return 'Fog';
    if (weatherCode >= 51 && weatherCode <= 57) return 'Drizzle';
    if (weatherCode >= 61 && weatherCode <= 67) return 'Rain';
    if (weatherCode >= 71 && weatherCode <= 77) return 'Snow';
    if (weatherCode >= 80 && weatherCode <= 82) return 'Rain showers';
    if (weatherCode >= 95) return 'Thunderstorm';
    return 'Unknown';
  }

  // ---------- Icon matching the description ----------
  String get emoji {
    if (weatherCode == 0) return '☀️';
    if (weatherCode <= 3) return '⛅';
    if (weatherCode == 45 || weatherCode == 48) return '🌫️';
    if (weatherCode >= 51 && weatherCode <= 67) return '🌧️';
    if (weatherCode >= 71 && weatherCode <= 77) return '❄️';
    if (weatherCode >= 80 && weatherCode <= 82) return '🌦️';
    if (weatherCode >= 95) return '⛈️';
    return '🌡️';
  }
}
