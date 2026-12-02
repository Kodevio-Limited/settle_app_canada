import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks which settlement stages (e.g. '1', '2', ...) are marked done.
class StageDoneNotifier extends StateNotifier<Set<String>> {
  StageDoneNotifier() : super(const {'1'});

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
}

final taskDoneProvider =
    StateNotifierProvider<TaskDoneNotifier, Set<String>>(
  (ref) => TaskDoneNotifier(),
);

/// Tracks which family members completed a task (lowercased title -> member set).
class TaskMemberDoneNotifier extends StateNotifier<Map<String, Set<String>>> {
  TaskMemberDoneNotifier() : super(const {});

  void markMembersDone(String title, Set<String> members) {
    final key = title.trim().toLowerCase();
    if (key.isEmpty || members.isEmpty) return;
    final prev = state[key] ?? const <String>{};
    state = {...state, key: {...prev, ...members}};
  }
}

final taskMemberDoneProvider =
    StateNotifierProvider<TaskMemberDoneNotifier, Map<String, Set<String>>>(
  (ref) => TaskMemberDoneNotifier(),
);

/// Tracks completion date label (e.g. 'Sep 29') per task title (lowercased).
class TaskCompletionDateNotifier extends StateNotifier<Map<String, DateTime>> {
  TaskCompletionDateNotifier() : super(const {});

  void setDate(String title, DateTime date) {
    final key = title.trim().toLowerCase();
    if (key.isEmpty) return;
    state = {...state, key: DateTime(date.year, date.month, date.day)};
  }
}

final taskCompletionDateProvider =
    StateNotifierProvider<TaskCompletionDateNotifier, Map<String, DateTime>>(
  (ref) => TaskCompletionDateNotifier(),
);

/// Remembers the Stage ID and exact StageTask title that opened a task flow.
final lastOpenedStageIdProvider = StateProvider<String?>((ref) => null);
final lastOpenedTaskTitleProvider = StateProvider<String?>((ref) => null);
