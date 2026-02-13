import 'package:hive/hive.dart';
import '../models/daily_completion.dart';

class CompletionRepository {
  final Box<DailyCompletion> _completionBox;

  CompletionRepository(this._completionBox);

  /// Returns the list of completed habit IDs for a given date.
  /// If no entry exists, returns an empty list.
  List<String> getCompletedHabitIds(String dateKey) {
    final completion = _completionBox.get(dateKey);
    return completion?.completedHabitIds ?? [];
  }

  /// Toggles the completion status of a habit for a given date.
  /// Returns the new completion count.
  Future<int> toggleCompletion(String dateKey, String habitId) async {
    // Legacy support: This acts as a simple toggle for target=1 habits,
    // or a decrement for >0 and increment for 0.
    // However, for strict multi-count support, we should probably rely on
    // explicit increment/decrement in the ViewModel.
    // But let's keep this safe: if it exists, remove ONE. If not, add ONE.
    final completion =
        _completionBox.get(dateKey) ??
        DailyCompletion(dateKey: dateKey, completedHabitIds: []);

    int newCount = 0;
    if (completion.completedHabitIds.contains(habitId)) {
      completion.completedHabitIds.remove(habitId);
    } else {
      completion.completedHabitIds.add(habitId);
    }

    // Recalculate count
    newCount = completion.completedHabitIds.where((id) => id == habitId).length;

    await _completionBox.put(dateKey, completion);
    return newCount;
  }

  /// Increments the completion count for a habit.
  Future<int> incrementCompletion(String dateKey, String habitId) async {
    final completion =
        _completionBox.get(dateKey) ??
        DailyCompletion(dateKey: dateKey, completedHabitIds: []);
    completion.completedHabitIds.add(habitId);
    await _completionBox.put(dateKey, completion);
    return completion.completedHabitIds.where((id) => id == habitId).length;
  }

  /// Decrements the completion count for a habit.
  Future<int> decrementCompletion(String dateKey, String habitId) async {
    final completion = _completionBox.get(dateKey);
    if (completion == null) return 0;

    if (completion.completedHabitIds.contains(habitId)) {
      completion.completedHabitIds.remove(habitId); // Removes first instance
      await _completionBox.put(dateKey, completion);
    }
    return completion.completedHabitIds.where((id) => id == habitId).length;
  }

  /// Sets the completion count for a habit to a specific value.
  Future<int> setCompletionCount(
    String dateKey,
    String habitId,
    int count,
  ) async {
    final completion =
        _completionBox.get(dateKey) ??
        DailyCompletion(dateKey: dateKey, completedHabitIds: []);

    // Remove all existing instances of this habit
    completion.completedHabitIds.removeWhere((id) => id == habitId);

    // Add back 'count' instances
    for (int i = 0; i < count; i++) {
      completion.completedHabitIds.add(habitId);
    }

    await _completionBox.put(dateKey, completion);
    return count;
  }

  /// Gets completion data for a range of dates.
  /// Returns a map of dateKey -> DailyCompletion
  Map<String, DailyCompletion> getcompletionsForRange(
    DateTime start,
    DateTime end,
  ) {
    // simplified logic: iterate range or just fetch all keys?
    // Hive isn't optimized for range queries on keys unless keys are ordered.
    // Given local persistence and small data scale (habit tracker), 1 year = 365 entries.
    // We can just get by keys.

    // BUT, for month view, we need to know completion counts.
    // Iterating keys might be acceptable for now.

    // Better approach: Since we use keys like "YYYY-MM-DD", lexical order works for string ranges?
    // Hive keys are not necessarily sorted in iteration unless we enforce it.
    // Let's just fetch specifically for the requested days

    Map<String, DailyCompletion> results = {};
    for (int i = 0; i <= end.difference(start).inDays; i++) {
      final date = start.add(Duration(days: i));
      final key =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      final completion = _completionBox.get(key);
      if (completion != null) {
        results[key] = completion;
      }
    }
    return results;
  }
}
