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

/// Tracks completed task titles (lowercased) across Home, Stages, and Tasks.
class TaskDoneNotifier extends StateNotifier<Set<String>> {
  TaskDoneNotifier() : super(const {});

  void markDone(String title) {
    final key = title.trim().toLowerCase();
    if (key.isEmpty) return;
    state = {...state, key};
  }

  void toggle(String title) {
    final key = title.trim().toLowerCase();
    if (key.isEmpty) return;
    final next = Set<String>.from(state);
    if (!next.add(key)) {
      next.remove(key);
    }
    state = next;
  }
}

final taskDoneProvider =
    StateNotifierProvider<TaskDoneNotifier, Set<String>>(
  (ref) => TaskDoneNotifier(),
);

/// Remembers the Stage ID and exact StageTask title that opened a task flow.
final lastOpenedStageIdProvider = StateProvider<String?>((ref) => null);
final lastOpenedTaskTitleProvider = StateProvider<String?>((ref) => null);
