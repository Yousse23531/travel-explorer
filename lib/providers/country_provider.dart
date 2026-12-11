// ============================================================
// providers/country_provider.dart : list + search + filter + sort (SM-01)
// ============================================================
import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../services/country_service.dart';

enum SortBy { name, population }

class CountryProvider extends ChangeNotifier {
  final CountryService _service;
  CountryProvider({CountryService? service})
      : _service = service ?? CountryService();

  // ---------- State ----------
  List<Country> _countries = [];
  bool _loading = false;
  ApiException? _error;
  String _search = '';
  String _region = 'All';
  SortBy _sortBy = SortBy.name;

  // ---------- Getters used by the UI ----------
  bool get loading => _loading;
  ApiException? get error => _error;
  bool get hasData => _countries.isNotEmpty;
  bool get usingSampleData => CountryService.usingSampleData;
  String get region => _region;
  SortBy get sortBy => _sortBy;

  // ---------- Regions available in the filter ----------
  List<String> get regions {
    final set = <String>{};
    for (final c in _countries) {
      if (c.region.isNotEmpty) set.add(c.region);
    }
    final list = set.toList()..sort();
    return ['All', ...list];
  }

  // ---------- Countries after search + region filter + sort ----------
  List<Country> get visibleCountries {
    final q = _search.trim().toLowerCase();
    final list = _countries.where((c) {
      final matchesSearch = q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.capital.toLowerCase().contains(q);
      final matchesRegion = _region == 'All' || c.region == _region;
      return matchesSearch && matchesRegion;
    }).toList();

    if (_sortBy == SortBy.name) {
      list.sort((a, b) => a.name.compareTo(b.name));
    } else {
      list.sort((a, b) => b.population.compareTo(a.population));
    }
    return list;
  }

  // ---------- Find a country by code (used by My Trips) ----------
  Country? byCode(String code) {
    for (final c in _countries) {
      if (c.code == code) return c;
    }
    return null;
  }

  // ---------- Load / refresh from the API ----------
  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _countries = await _service.fetchCountries();
    } on ApiException catch (e) {
      _error = e;
    } catch (e) {
      _error = ApiException(ApiErrorType.unknown, 'Unexpected error: $e');
    }
    _loading = false;
    notifyListeners();
  }

  // ---------- Search / filter / sort setters ----------
  void setSearch(String value) {
    _search = value;
    notifyListeners();
  }

  void setRegion(String value) {
    _region = value;
    notifyListeners();
  }

  void setSortBy(SortBy value) {
    _sortBy = value;
    notifyListeners();
  }
}
