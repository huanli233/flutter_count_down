import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../providers/countdown_provider.dart';
import 'countdown_form_screen.dart';
import 'settings_screen.dart';
import '../widgets/countdown_card.dart';
import '../widgets/reorderable_masonry_layout.dart';

class CountdownListScreen extends ConsumerStatefulWidget {
  const CountdownListScreen({super.key});

  @override
  ConsumerState<CountdownListScreen> createState() =>
      _CountdownListScreenState();
}

class _CountdownListScreenState extends ConsumerState<CountdownListScreen> {
  bool _isGridView = true;
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final countdowns = ref.watch(countdownListProvider);
    final localizations = AppLocalizations.of(context)!;

    final categories = [
      'All',
      ...countdowns.map((e) => e.category).where((c) => c.isNotEmpty).toSet()
    ];
    final filteredCountdowns = _selectedCategory == 'All'
        ? countdowns
        : countdowns.where((c) => c.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.countdownEvents),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
            onPressed: () {
              setState(() {
                _isGridView = !_isGridView;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 50,
            child: ListView.builder(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ChoiceChip(
                    label: Text(category == 'All'
                        ? localizations.allCategories
                        : category),
                    selected: _selectedCategory == category,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedCategory = category;
                        }
                      });
                    },
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: filteredCountdowns.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today,
                            size: 80, color: Colors.grey.withOpacity(0.5)),
                        const SizedBox(height: 20),
                        Text(
                          localizations.noCountdownsYet,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          localizations.tapToAdd,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  )
                : _isGridView
                    ? ReorderableMasonryLayout(
                        padding: const EdgeInsets.all(8.0),
                        crossAxisCount: 2,
                        children: filteredCountdowns
                            .map((item) => CountdownCard(
                                key: ValueKey(item.id), item: item))
                            .toList(),
                        onReorder: (oldIndex, newIndex) {
                          ref
                              .read(countdownListProvider.notifier)
                              .reorderCountdown(
                                  oldIndex, newIndex, _selectedCategory);
                        },
                      )
                    : ReorderableListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: filteredCountdowns.length,
                        itemBuilder: (context, index) {
                          final item = filteredCountdowns[index];
                          return Padding(
                            key: ValueKey(item.id),
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: CountdownCard(item: item, isListView: true),
                          );
                        },
                        onReorder: (oldIndex, newIndex) {
                          ref
                              .read(countdownListProvider.notifier)
                              .reorderCountdown(
                                  oldIndex, newIndex, _selectedCategory);
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const CountdownFormScreen(),
            ),
          );
        },
        label: Text(localizations.addEvent),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
