import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/habit.dart';
import '../repositories/habit_repository.dart';
import '../repositories/completion_repository.dart';

class HabitViewModel extends ChangeNotifier {
  final HabitRepository _habitRepository;
  final CompletionRepository _completionRepository;
  
  List<Habit> _habits = [];
  DateTime _selectedDate = DateTime.now();
  List<String> _completedHabitIds = [];

  HabitViewModel(this._habitRepository, this._completionRepository) {
    _loadData();
  }

  List<Habit> get habits => _habits..sort((a, b) => a.order.compareTo(b.order));
  List<Habit> get activeHabits => _habits.where((h) => !h.isArchived).toList()..sort((a, b) => a.order.compareTo(b.order));
  DateTime get selectedDate => _selectedDate;
  List<String> get completedHabitIds => _completedHabitIds;

  void _loadData() {
    _habits = _habitRepository.getAll();
    _loadCompletionForDate(_selectedDate);
    notifyListeners();
  }

  void _loadCompletionForDate(DateTime date) {
    final key = _getDateKey(date);
    _completedHabitIds = _completionRepository.getCompletedHabitIds(key);
  }

  String _getDateKey(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  void selectDate(DateTime date) {
    _selectedDate = date;
    _loadCompletionForDate(date);
    notifyListeners();
  }

  Future<void> addHabit(String name, int color, {int targetCount = 1}) async {
    final habit = Habit(
      id: const Uuid().v4(),
      name: name,
      color: color,
      createdAt: DateTime.now(),
      targetCount: targetCount,
      order: _habits.length, // Add to end
    );
    await _habitRepository.addHabit(habit);
    _habits = _habitRepository.getAll(); // Refresh list
    notifyListeners();
  }

  Future<void> updateHabit(Habit habit) async {
    await _habitRepository.updateHabit(habit);
    _habits = _habitRepository.getAll();
    notifyListeners();
  }

  Future<void> reorderHabits(int oldIndex, int newIndex) async {
    final activeList = activeHabits;
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final item = activeList.removeAt(oldIndex);
    activeList.insert(newIndex, item);

    // Update 'order' field for all affected items
    for (int i = 0; i < activeList.length; i++) {
        activeList[i].order = i;
        await _habitRepository.updateHabit(activeList[i]);
    }
    
    // We also need to preserve order of archived habits relative to themselves if we cared,
    // but here we just re-indexed the active ones. 
    // This is simple enough.
    
    _habits = _habitRepository.getAll();
    notifyListeners();
  }

  Future<void> toggleCompletion(String habitId) async {
    // Legacy support: logic moved to strictly increment/decrement usually,
    // but for UI backward compat, or simple tap:
    // If < target, increment. If == target, "undo" (decrement)?
    // Or just increment? 
    // Plan said: "Tap increments. If count == target, next tap goes to 0 (reset)."
    
    final currentCount = getHabitCompletionCount(habitId);
    final habit = _habits.firstWhere((h) => h.id == habitId);
    
    final key = _getDateKey(_selectedDate);

    if (currentCount < habit.targetCount) {
        await _completionRepository.incrementCompletion(key, habitId);
    } else {
        // Reset to 0? Or just decrement?
        // Plan: "If count == target, next tap goes to 0"
        // To reset to 0, we need to remove ALL occurrences.
        // CompletionRepository doesn't have "removeAll".
        // Let's loop decrement or add removeAll?
        // Loop decrement for now.
        for(int i=0; i<currentCount; i++) {
            await _completionRepository.decrementCompletion(key, habitId);
        }
    }

    _completedHabitIds = _completionRepository.getCompletedHabitIds(key);
    notifyListeners();
  }
  
  Future<void> incrementHabit(String habitId) async {
      final key = _getDateKey(_selectedDate);
      await _completionRepository.incrementCompletion(key, habitId);
      _completedHabitIds = _completionRepository.getCompletedHabitIds(key);
      notifyListeners();
  }

  Future<void> decrementHabit(String habitId) async {
      final key = _getDateKey(_selectedDate);
      await _completionRepository.decrementCompletion(key, habitId);
      _completedHabitIds = _completionRepository.getCompletedHabitIds(key);
      notifyListeners();
  }

  Future<void> archiveHabit(String habitId) async {
    final index = _habits.indexWhere((h) => h.id == habitId);
    if (index != -1) {
      final habit = _habits[index];
      habit.isArchived = true;
      await _habitRepository.updateHabit(habit);
      _habits = _habitRepository.getAll();
      notifyListeners();
    }
  }

  Future<void> deleteHabit(String habitId) async {
      await _habitRepository.deleteHabit(habitId);
      _habits = _habitRepository.getAll();
      notifyListeners();
  }
  
  Future<void> setHabitCompletionCount(String habitId, int count) async {
      final key = _getDateKey(_selectedDate);
      await _completionRepository.setCompletionCount(key, habitId, count);
      // Refresh local state for the selected date
      _completedHabitIds = _completionRepository.getCompletedHabitIds(key);
      notifyListeners();
  }

  bool isHabitCompleted(String habitId) {
    final count = getHabitCompletionCount(habitId);
    final habit = _habits.firstWhere((h) => h.id == habitId, orElse: () => Habit(id: '', name: '', color: 0, createdAt: DateTime.now()));
    if (habit.id.isEmpty) return false;
    return count >= habit.targetCount;
  }
  
  int getHabitCompletionCount(String habitId) {
    return _completedHabitIds.where((id) => id == habitId).length;
  }

  double getCompletionProgress(DateTime date) {
    // Total completed counts / Total target counts
    final key = _getDateKey(date);
    final completedIds = _completionRepository.getCompletedHabitIds(key);
    
    // We need to fetch habits to know their targets
    // Assuming _habits are loaded.
    
    int totalTarget = 0;
    int totalCompleted = 0;
    
    for (final habit in activeHabits) {
        totalTarget += habit.targetCount;
        // Count completions for this habit in the list
        int count = completedIds.where((id) => id == habit.id).length;
        // Cap at targetCount for progress calculation? Or allow overachievement?
        // Usually capped for "Progress Bar".
        if (count > habit.targetCount) count = habit.targetCount;
        totalCompleted += count;
    }
    
    if (totalTarget == 0) return 0.0;
    
    return totalCompleted / totalTarget;
  }

  int getHabitCompletionCountForDate(String habitId, DateTime date) {
    final key = _getDateKey(date);
    final completedIds = _completionRepository.getCompletedHabitIds(key);
    return completedIds.where((id) => id == habitId).length;
  }
}
