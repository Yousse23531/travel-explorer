// ============================================================
// providers/favorites_provider.dart : favorites, saved on disk (SM-03, PE-02)
// ============================================================
import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';

class FavoritesProvider extends ChangeNotifier {
  final StorageService _storage;
  FavoritesProvider({StorageService? storage})
      : _storage = storage ?? StorageService();

  Set<String> _codes = {};

  // ---------- Getters ----------
  Set<String> get codes => _codes;
  bool isFavorite(String code) => _codes.contains(code);

  // ---------- Load saved favorites at startup ----------
  Future<void> load() async {
    _codes = await _storage.loadFavorites();
    notifyListeners();
  }

  // ---------- Toggle: Explore, Detail and My Trips all update instantly ----------
  Future<void> toggle(String code) async {
    if (_codes.contains(code)) {
      _codes = {..._codes}..remove(code);
    } else {
      _codes = {..._codes, code};
    }
    notifyListeners();
    await _storage.saveFavorites(_codes);
  }
}
