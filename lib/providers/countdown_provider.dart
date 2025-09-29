// lib/providers/countdown_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/countdown_item.dart';

final countdownListProvider =
    StateNotifierProvider<CountdownListNotifier, List<CountdownItem>>((ref) {
  return CountdownListNotifier();
});

class CountdownListNotifier extends StateNotifier<List<CountdownItem>> {
  CountdownListNotifier() : super([]) {
    _loadCountdowns();
  }

  final _uuid = const Uuid();

  Future<void> _loadCountdowns() async {
    final prefs = await SharedPreferences.getInstance();
    final countdownsString = prefs.getStringList('countdowns') ?? [];
    state = countdownsString.map((e) => CountdownItem.fromJson(e)).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  Future<void> _saveCountdowns() async {
    final prefs = await SharedPreferences.getInstance();
    // Before saving, ensure sortOrder is up-to-date
    final List<CountdownItem> listToSave = [];
    for (int i = 0; i < state.length; i++) {
      listToSave.add(state[i].copyWith(sortOrder: i));
    }
    final countdownsString = listToSave.map((e) => e.toJson()).toList();
    await prefs.setStringList('countdowns', countdownsString);
  }

  void addCountdown(CountdownItem item) {
    final newSortOrder = state.isEmpty
        ? 0
        : state.map((e) => e.sortOrder).reduce((a, b) => a > b ? a : b) + 1;
    final newItem = item.copyWith(id: _uuid.v4(), sortOrder: newSortOrder);
    state = [...state, newItem]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    _saveCountdowns();
  }

  void updateCountdown(CountdownItem updatedItem) {
    state = [
      for (final item in state)
        if (item.id == updatedItem.id) updatedItem else item,
    ];
    _saveCountdowns();
  }

  void removeCountdown(String id) {
    state = [
      for (final item in state)
        if (item.id != id) item,
    ];
    _saveCountdowns();
  }

  // MODIFIED: This method now correctly handles reordering for filtered lists.
  void reorderCountdown(int oldIndex, int newIndex, String category) {
    // If the view is unfiltered ('All'), we can use a simple reorder logic.
    if (category == 'All') {
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final item = state.removeAt(oldIndex);
      state.insert(newIndex, item);
    } else {
      // If the view is filtered, we need to perform more complex logic.
      // 1. Get a list of the items that are currently visible to the user.
      final List<CountdownItem> visibleItems =
          state.where((item) => item.category == category).toList();

      // 2. Perform the reorder on this temporary visible list.
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final CountdownItem itemToMove = visibleItems.removeAt(oldIndex);
      visibleItems.insert(newIndex, itemToMove);

      // 3. Create a new state list by re-injecting the reordered filtered items.
      final List<CountdownItem> newState = [];
      int filteredItemsIndex = 0;
      for (final item in state) {
        // If the item is not in the filtered category, add it back as is.
        if (item.category != category) {
          newState.add(item);
        } else {
          // If it is part of the filtered category, add the item from
          // our newly ordered 'visibleItems' list.
          if (filteredItemsIndex < visibleItems.length) {
            newState.add(visibleItems[filteredItemsIndex]);
            filteredItemsIndex++;
          }
        }
      }
      state = newState;
    }

    // Finally, update the sortOrder for all items to persist the change and save.
    final List<CountdownItem> updatedSortOrderState = [];
    for (int i = 0; i < state.length; i++) {
      updatedSortOrderState.add(state[i].copyWith(sortOrder: i));
    }
    state = updatedSortOrderState;
    _saveCountdowns();
  }
}
