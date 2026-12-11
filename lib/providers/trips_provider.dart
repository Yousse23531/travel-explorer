// ============================================================
// providers/trips_provider.dart : planned trips, saved on disk (PE-01, PE-02)
// ============================================================
import 'package:flutter/foundation.dart';

import '../models/trip.dart';
import '../services/storage_service.dart';

class TripsProvider extends ChangeNotifier {
  final StorageService _storage;
  TripsProvider({StorageService? storage})
      : _storage = storage ?? StorageService();

  List<Trip> _trips = [];

  // ---------- Getter ----------
  List<Trip> get trips => List.unmodifiable(_trips);

  // ---------- Load saved trips at startup ----------
  Future<void> load() async {
    _trips = await _storage.loadTrips();
    notifyListeners();
  }

  // ---------- Add a trip ----------
  Future<void> addTrip(Trip trip) async {
    _trips = [..._trips, trip];
    notifyListeners();
    await _storage.saveTrips(_trips);
  }

  // ---------- Delete a trip ----------
  Future<void> removeTrip(String id) async {
    _trips = _trips.where((t) => t.id != id).toList();
    notifyListeners();
    await _storage.saveTrips(_trips);
  }
}
