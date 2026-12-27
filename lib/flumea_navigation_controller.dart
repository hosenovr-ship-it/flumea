import 'package:flutter/foundation.dart';

/// Shared navigation and in-memory completion state for FLUMEA's main tabs.
class FlumeaNavigationController {
  static final ValueNotifier<int> index = ValueNotifier<int>(0);
  static final ValueNotifier<int> dataVersion = ValueNotifier<int>(0);

  /// Completion changes are broadcast immediately so the other mounted tabs
  /// can update before the Supabase request finishes.
  static final ValueNotifier<Map<String, bool>> taskCompletion =
      ValueNotifier<Map<String, bool>>(<String, bool>{});
  static final ValueNotifier<Map<String, bool>> habitCompletion =
      ValueNotifier<Map<String, bool>>(<String, bool>{});

  static void publishTaskCompletion(String taskId, bool completed) {
    taskCompletion.value = <String, bool>{
      ...taskCompletion.value,
      taskId: completed,
    };
  }

  /// Habit keys include the date: "habitId|yyyy-MM-dd".
  static void publishHabitCompletion(String key, bool completed) {
    habitCompletion.value = <String, bool>{
      ...habitCompletion.value,
      key: completed,
    };
  }

  static void notifyDataChanged() {
    dataVersion.value++;
  }
}
