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
  /// Returns true if completed, false if uncompleted.
  Future<bool> toggleCompletion(String dateKey, String habitId) async {
    final completion = _completionBox.get(dateKey) ?? DailyCompletion(dateKey: dateKey, completedHabitIds: []);
    
    bool isCompleted = false;
    if (completion.completedHabitIds.contains(habitId)) {
      completion.completedHabitIds.remove(habitId);
      isCompleted = false;
    } else {
      completion.completedHabitIds.add(habitId);
      isCompleted = true;
    }

    await _completionBox.put(dateKey, completion);
    return isCompleted;
  }
  
  /// Gets completion data for a range of dates.
  /// Returns a map of dateKey -> DailyCompletion
  Map<String, DailyCompletion> getcompletionsForRange(DateTime start, DateTime end) {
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
      final key = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      final completion = _completionBox.get(key);
      if (completion != null) {
        results[key] = completion;
      }
    }
    return results;
  }
}
