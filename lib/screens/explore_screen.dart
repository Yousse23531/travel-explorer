// ============================================================
// screens/explore_screen.dart : grid, search, filter, sort, refresh (MS-01..04)
// ============================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/country_provider.dart';
import '../widgets/country_card.dart';
import '../widgets/error_view.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CountryProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Column(
        children: [
          // ---------- Demo data banner (only when no API key is passed) ----------
          if (provider.usingSampleData)
            Container(
              width: double.infinity,
              color: Colors.amber.shade200,
              padding: const EdgeInsets.all(6),
              child: const Text(
                'Demo data: no RC_API_KEY was passed.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black87),
              ),
            ),

          // ---------- MS-02: search bar, filters as you type ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              onChanged: context.read<CountryProvider>().setSearch,
              decoration: const InputDecoration(
                hintText: 'Search a country or capital',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),

          // ---------- MS-03: region filter + sort ----------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: provider.regions.contains(provider.region)
                        ? provider.region
                        : 'All',
                    items: provider.regions
                        .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        context.read<CountryProvider>().setRegion(v);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                DropdownButton<SortBy>(
                  value: provider.sortBy,
                  items: const [
                    DropdownMenuItem(
                        value: SortBy.name, child: Text('Sort: Name')),
                    DropdownMenuItem(
                        value: SortBy.population,
                        child: Text('Sort: Population')),
                  ],
                  onChanged: (v) {
                    if (v != null) context.read<CountryProvider>().setSortBy(v);
                  },
                ),
              ],
            ),
          ),

          // ---------- Content: loading / error / empty / grid ----------
          Expanded(child: _buildContent(context, provider)),
        ],
      ),
    );
  }

  // ---------- Choose what to show ----------
  Widget _buildContent(BuildContext context, CountryProvider provider) {
    // DH-04: loading indicator
    if (provider.loading && !provider.hasData) {
      return const Center(child: CircularProgressIndicator());
    }

    // DH-03: error + Retry
    if (provider.error != null && !provider.hasData) {
      return ErrorView(
        message: provider.error!.message,
        onRetry: context.read<CountryProvider>().load,
      );
    }

    final countries = provider.visibleCountries;

    // MS-04: pull to refresh (also works on the empty state via ListView)
    return RefreshIndicator(
      onRefresh: context.read<CountryProvider>().load,
      child: countries.isEmpty
          ? ListView(
              children: const [
                SizedBox(height: 120),
                Center(child: Text('No country matches your search.')),
              ],
            )
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                childAspectRatio: 0.85,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: countries.length,
              itemBuilder: (_, i) => CountryCard(country: countries[i]),
            ),
    );
  }
}
