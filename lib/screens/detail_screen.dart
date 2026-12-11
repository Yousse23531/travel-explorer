// ============================================================
// screens/detail_screen.dart : country info + weather + favorite (NV-01, NV-02)
// ============================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/trip.dart';
import '../providers/favorites_provider.dart';
import '../providers/trips_provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/trip_form_dialog.dart';

class DetailScreen extends StatelessWidget {
  final Country country;

  const DetailScreen({super.key, required this.country});

  // ---------- Open the trip form, then save the trip ----------
  Future<void> _planTrip(BuildContext context) async {
    final trip = await showDialog<Trip>(
      context: context,
      builder: (_) => TripFormDialog(country: country),
    );
    if (trip == null || !context.mounted) return;
    await context.read<TripsProvider>().addTrip(trip);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Trip saved in My Trips')));
  }

  @override
  Widget build(BuildContext context) {
    final isFav = context.watch<FavoritesProvider>().isFavorite(country.code);

    // The weather provider lives only while this screen is open.
    // The API call starts once at creation, never inside build() logic.
    return ChangeNotifierProvider(
      create: (_) => WeatherProvider()..load(country),
      child: Scaffold(
        // The back arrow is added automatically by Navigator.push (NV-01).
        appBar: AppBar(
          title: Text(country.name),
          actions: [
            // ---------- SM-03: favorite toggle ----------
            IconButton(
              icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                  color: Colors.redAccent),
              onPressed: () =>
                  context.read<FavoritesProvider>().toggle(country.code),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ---------- Flag ----------
            Hero(
              tag: 'flag-${country.code}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  country.flagUrl,
                  height: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const SizedBox(height: 180, child: Icon(Icons.flag)),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ---------- Country info ----------
            _InfoRow(label: 'Capital', value: country.capitalText),
            _InfoRow(label: 'Region', value: country.region),
            _InfoRow(label: 'Population', value: country.populationText),
            _InfoRow(label: 'Area', value: country.areaText),
            _InfoRow(
                label: 'Currency', value: country.currencyCode ?? 'N/A'),
            const SizedBox(height: 16),

            // ---------- Second API: weather ----------
            _WeatherCard(country: country),
            const SizedBox(height: 16),

            // ---------- Plan a trip ----------
            Builder(
              builder: (ctx) => FilledButton.icon(
                onPressed: () => _planTrip(ctx),
                icon: const Icon(Icons.flight_takeoff),
                label: const Text('Plan a trip'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- One "label: value" line ----------
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text(value.isEmpty ? 'N/A' : value)),
        ],
      ),
    );
  }
}

// ---------- Weather card: loading / error + Retry / result ----------
class _WeatherCard extends StatelessWidget {
  final Country country;

  const _WeatherCard({required this.country});

  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherProvider>();

    Widget child;
    if (weather.loading) {
      child = const Center(child: CircularProgressIndicator());
    } else if (weather.error != null) {
      child = Column(
        children: [
          Text(weather.error!, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => context.read<WeatherProvider>().load(country),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      );
    } else if (weather.weather != null) {
      final w = weather.weather!;
      child = Row(
        children: [
          Text(w.emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${w.temperature.toStringAsFixed(1)} °C',
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold)),
              Text(w.description),
              Text('Wind: ${w.windSpeed.toStringAsFixed(0)} km/h'),
            ],
          ),
        ],
      );
    } else {
      child = const Text('No weather data.');
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}
