// ============================================================
// main.dart : app entry point + providers registered at the top
// ============================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/country_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/trips_provider.dart';
import 'screens/home_screen.dart';

// ---------- Start the app ----------
void main() {
  debugPrint('KEY LENGTH: ${const String.fromEnvironment('RC_API_KEY').length}');

  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    // SM-02: all providers are registered once, at the top of the tree.
    MultiProvider(
      providers: [
        // load() is called once here: never in build() (saves the API quota).
        ChangeNotifierProvider(create: (_) => CountryProvider()..load()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()..load()),
        ChangeNotifierProvider(create: (_) => TripsProvider()..load()),
      ],
      child: const TravelExplorerApp(),
    ),
  );
}

// ---------- Root widget ----------
class TravelExplorerApp extends StatelessWidget {
  const TravelExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Travel Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
