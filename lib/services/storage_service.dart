// ============================================================
// services/storage_service.dart : shared_preferences (PE-02)
// ============================================================
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/trip.dart';

class StorageService {
  static const _favoritesKey = 'favorites';
  static const _tripsKey = 'trips';

  // ---------- Favorites: a list of country codes ----------
  Future<Set<String>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_favoritesKey) ?? []).toSet();
  }

  Future<void> saveFavorites(Set<String> codes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoritesKey, codes.toList());
  }

  // ---------- Trips: a list of JSON strings ----------
  Future<List<Trip>> loadTrips() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_tripsKey) ?? [];
    final trips = <Trip>[];
    for (final item in raw) {
      try {
        trips.add(Trip.fromJson(jsonDecode(item) as Map<String, dynamic>));
      } catch (_) {
        // Skip a corrupted entry instead of crashing the app.
      }
    }
    return trips;
  }

  Future<void> saveTrips(List<Trip> trips) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _tripsKey, trips.map((t) => jsonEncode(t.toJson())).toList());
  }
}
