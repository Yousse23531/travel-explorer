// ============================================================
// widgets/country_card.dart : reusable card (flag, name, capital) (MS-01)
// ============================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/favorites_provider.dart';
import '../screens/detail_screen.dart';

class CountryCard extends StatelessWidget {
  final Country country;

  const CountryCard({super.key, required this.country});

  @override
  Widget build(BuildContext context) {
    // Rebuilds instantly when the favorite changes anywhere (SM-03).
    final isFav = context.watch<FavoritesProvider>().isFavorite(country.code);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // ---------- NV-01: open the detail screen ----------
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailScreen(country: country)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---------- Flag (Hero animation to the detail screen) ----------
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'flag-${country.code}',
                    child: Image.network(
                      country.flagUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Center(child: Icon(Icons.flag, size: 40)),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),
            ),
            // ---------- Name + capital ----------
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    country.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    country.capitalText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
