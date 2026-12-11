// ============================================================
// screens/my_trips_screen.dart : favorites + planned trips (PE-01, SM-03)
// ============================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/country_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/trips_provider.dart';
import 'detail_screen.dart';

class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final countries = context.watch<CountryProvider>();
    final favorites = context.watch<FavoritesProvider>();
    final trips = context.watch<TripsProvider>().trips;

    // Favorite codes -> Country objects (ignore codes not loaded yet).
    final favoriteCountries = favorites.codes
        .map(countries.byCode)
        .whereType<Country>()
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // ---------- Favorites ----------
          Text('Favorites', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (favoriteCountries.isEmpty)
            const Text('No favorites yet. Tap the heart on a country.'),
          for (final c in favoriteCountries)
            ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.network(c.flagUrl,
                    width: 48,
                    height: 32,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.flag)),
              ),
              title: Text(c.name),
              subtitle: Text(c.capitalText),
              trailing: IconButton(
                icon: const Icon(Icons.favorite, color: Colors.redAccent),
                onPressed: () =>
                    context.read<FavoritesProvider>().toggle(c.code),
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DetailScreen(country: c)),
              ),
            ),

          const Divider(height: 32),

          // ---------- Planned trips ----------
          Text('Planned trips', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (trips.isEmpty)
            const Text('No trips yet. Open a country and tap "Plan a trip".'),
          for (final t in trips)
            Card(
              child: ListTile(
                leading: const Icon(Icons.flight_takeoff),
                title: Text(t.countryName),
                subtitle: Text(
                    t.notes.isEmpty ? t.dateRangeText : '${t.dateRangeText}\n${t.notes}'),
                isThreeLine: t.notes.isNotEmpty,
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () =>
                      context.read<TripsProvider>().removeTrip(t.id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
