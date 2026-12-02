import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Selected city for Explore lists (20.12).
final exploreCityProvider = StateProvider<String>((ref) => 'Mississauga');

/// Active filter chips for Explore lists (20.10).
class ExploreFilterNotifier extends StateNotifier<Set<String>> {
  ExploreFilterNotifier() : super({'For you'});

  void toggle(String chip) {
    if (chip == 'For you') {
      state = {'For you'};
      return;
    }
    final next = Set<String>.from(state)..remove('For you');
    if (next.contains(chip)) {
      next.remove(chip);
      if (next.isEmpty) next.add('For you');
    } else {
      next.add(chip);
    }
    state = next;
  }

  void selectOnly(String chip) {
    state = {chip};
  }

  void setFilters(Set<String> chips) {
    state = chips.isEmpty ? {'For you'} : Set<String>.from(chips);
  }

  void reset() => state = {'For you'};
}

final exploreFilterProvider =
    StateNotifierProvider<ExploreFilterNotifier, Set<String>>(
  (ref) => ExploreFilterNotifier(),
);

/// Structured filter selections for 20.10 Explore · Filters sheet.
class ExploreFiltersState {
  final Set<String> showCategories;
  final String cost;
  final Set<String> goodFor;
  final Set<String> gettingThere;
  final String? distance;
  final bool hideSponsoredOffers;
  final bool indoorOnly;

  const ExploreFiltersState({
    this.showCategories = const {},
    this.cost = 'Any',
    this.goodFor = const {},
    this.gettingThere = const {},
    this.distance,
    this.hideSponsoredOffers = false,
    this.indoorOnly = false,
  });

  bool get isDefault =>
      showCategories.isEmpty &&
      cost == 'Any' &&
      goodFor.isEmpty &&
      gettingThere.isEmpty &&
      distance == null &&
      !hideSponsoredOffers &&
      !indoorOnly;

  ExploreFiltersState copyWith({
    Set<String>? showCategories,
    String? cost,
    Set<String>? goodFor,
    Set<String>? gettingThere,
    String? distance,
    bool clearDistance = false,
    bool? hideSponsoredOffers,
    bool? indoorOnly,
  }) {
    return ExploreFiltersState(
      showCategories: showCategories ?? this.showCategories,
      cost: cost ?? this.cost,
      goodFor: goodFor ?? this.goodFor,
      gettingThere: gettingThere ?? this.gettingThere,
      distance: clearDistance ? null : (distance ?? this.distance),
      hideSponsoredOffers: hideSponsoredOffers ?? this.hideSponsoredOffers,
      indoorOnly: indoorOnly ?? this.indoorOnly,
    );
  }

  /// Sync quick-bar chip labels from this structured filter state.
  Set<String> toQuickChips() {
    final chips = <String>{};
    if (cost == 'Free') chips.add('Free');
    if (goodFor.contains('Kids')) chips.add('Family');
    if (showCategories.contains('Offers')) chips.add('Offers');
    if (showCategories.contains('Events')) chips.add('This weekend');
    if (indoorOnly) chips.add('Indoor');
    if (chips.isEmpty) chips.add('For you');
    return chips;
  }

  /// Estimated matching result count for the primary CTA (`18` at default).
  int estimatedResultCount() {
    if (isDefault) return 18;
    var count = 18;
    if (showCategories.isNotEmpty) {
      count = (showCategories.length * 4).clamp(3, 16);
    }
    if (cost == 'Free') {
      count = (count * 0.72).round().clamp(2, 14);
    } else if (cost == 'Under \$20') {
      count = (count * 0.85).round().clamp(3, 16);
    }
    if (goodFor.isNotEmpty) {
      count = (count - goodFor.length).clamp(2, 16);
    }
    if (gettingThere.isNotEmpty) {
      count = (count - 1).clamp(2, 16);
    }
    if (distance == '5 km') {
      count = (count - 3).clamp(2, 14);
    } else if (distance == '10 km') {
      count = (count - 1).clamp(2, 16);
    }
    if (hideSponsoredOffers) {
      count = (count - 2).clamp(1, 16);
    }
    if (indoorOnly) {
      count = (count - 2).clamp(1, 16);
    }
    return count;
  }
}

class ExploreSheetFiltersNotifier extends StateNotifier<ExploreFiltersState> {
  ExploreSheetFiltersNotifier() : super(const ExploreFiltersState());

  void toggleShow(String category) {
    final next = Set<String>.from(state.showCategories);
    if (!next.add(category)) next.remove(category);
    state = state.copyWith(showCategories: next);
  }

  void setCost(String cost) {
    state = state.copyWith(cost: cost);
  }

  void toggleGoodFor(String tag) {
    final next = Set<String>.from(state.goodFor);
    if (!next.add(tag)) next.remove(tag);
    state = state.copyWith(goodFor: next);
  }

  void toggleGettingThere(String mode) {
    final next = Set<String>.from(state.gettingThere);
    if (!next.add(mode)) next.remove(mode);
    state = state.copyWith(gettingThere: next);
  }

  void toggleDistance(String d) {
    if (state.distance == d) {
      state = state.copyWith(clearDistance: true);
    } else {
      state = state.copyWith(distance: d);
    }
  }

  void setHideSponsored(bool value) {
    state = state.copyWith(hideSponsoredOffers: value);
  }

  void applyQuickChip(String chip) {
    switch (chip) {
      case 'For you':
        state = const ExploreFiltersState();
      case 'Free':
        state = const ExploreFiltersState(cost: 'Free');
      case 'Family':
        state = const ExploreFiltersState(goodFor: {'Kids'});
      case 'Offers':
        state = const ExploreFiltersState(showCategories: {'Offers'});
      case 'Indoor':
        state = const ExploreFiltersState(indoorOnly: true);
      case 'This weekend':
        state = const ExploreFiltersState(showCategories: {'Events'});
    }
  }

  void reset() => state = const ExploreFiltersState();
}

final exploreSheetFiltersProvider =
    StateNotifierProvider<ExploreSheetFiltersNotifier, ExploreFiltersState>(
  (ref) => ExploreSheetFiltersNotifier(),
);

/// Saved Explore item IDs (20.9) seeded with default 3 places + 1 offer matching 20.1/20.9.
class ExploreSavedNotifier extends StateNotifier<Set<String>> {
  ExploreSavedNotifier()
      : super(const {
          'celebration-square',
          'rattray-marsh',
          'rom-pass',
          'partner-winter-coats',
        });

  bool isSaved(String id) => state.contains(id);

  bool toggle(String id) {
    final next = Set<String>.from(state);
    final added = next.add(id);
    if (!added) next.remove(id);
    state = next;
    return added;
  }
}

final exploreSavedProvider =
    StateNotifierProvider<ExploreSavedNotifier, Set<String>>(
  (ref) => ExploreSavedNotifier(),
);

/// Calendar-saved Explore event IDs mapped to their chosen DateTime.
class ExploreCalendarNotifier extends StateNotifier<Map<String, DateTime>> {
  ExploreCalendarNotifier() : super(const {});

  void saveEvent(String id, DateTime date) {
    state = {...state, id: date};
  }
}

final exploreCalendarProvider =
    StateNotifierProvider<ExploreCalendarNotifier, Map<String, DateTime>>(
  (ref) => ExploreCalendarNotifier(),
);
