import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks which settlement stages (e.g. '1', '2', ...) are marked done.
class StageDoneNotifier extends StateNotifier<Set<String>> {
  StageDoneNotifier() : super(const {'1'});

  void toggle(String stageId) {
    final next = Set<String>.from(state);
    if (!next.add(stageId)) {
      next.remove(stageId);
    }
    state = next;
  }

  void markDone(String stageId) {
    state = {...state, stageId};
  }
}

final stageDoneProvider =
    StateNotifierProvider<StageDoneNotifier, Set<String>>(
  (ref) => StageDoneNotifier(),
);
