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

  List<Habit> get habits => _habits;
  List<Habit> get activeHabits => _habits.where((h) => !h.isArchived).toList();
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

  Future<void> addHabit(String name, int color) async {
    final habit = Habit(
      id: const Uuid().v4(),
      name: name,
      color: color,
      createdAt: DateTime.now(),
    );
    await _habitRepository.addHabit(habit);
    _habits = _habitRepository.getAll(); // Refresh list
    notifyListeners();
  }

  Future<void> toggleCompletion(String habitId) async {
    final key = _getDateKey(_selectedDate);
    await _completionRepository.toggleCompletion(key, habitId);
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

  bool isHabitCompleted(String habitId) {
    return _completedHabitIds.contains(habitId);
  }

  double getCompletionProgress(DateTime date) {
    final key = _getDateKey(date);
    final completedIds = _completionRepository.getCompletedHabitIds(key);
    final activeCount = activeHabits.length;
    
    if (activeCount == 0) return 0.0;
    
    // Filter completed IDs to only include currently active habits to be accurate
    // (Assuming simple logic where past completions count even if habit archived later? 
    // For now, let's keep it simple: progress is based on CURRENT active habits. 
    // If you completed a habit that is now archived, it might not count in "today's" progress 
    // if we strictly use activeHabits. But typically users archive old habits.
    // Let's stick to activeHabits for denominator.)
    
    final validCompletions = completedIds.where((id) => _habits.any((h) => h.id == id && !h.isArchived)).length;
    return validCompletions / activeCount;
  }
  bool isHabitCompletedOnDate(String habitId, DateTime date) {
    final key = _getDateKey(date);
    return _completionRepository.getCompletedHabitIds(key).contains(habitId);
  }

  Future<void> toggleCompletionOnDate(String habitId, DateTime date) async {
    final key = _getDateKey(date);
    await _completionRepository.toggleCompletion(key, habitId);
    // If the toggled date is the currently selected date, update local state too
    if (isSameDay(date, _selectedDate)) {
      _loadCompletionForDate(_selectedDate);
    }
    notifyListeners();
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
