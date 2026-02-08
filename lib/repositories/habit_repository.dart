import 'package:hive/hive.dart';
import '../models/habit.dart';

class HabitRepository {
  final Box<Habit> _habitBox;

  HabitRepository(this._habitBox);

  List<Habit> getAll() {
    return _habitBox.values.toList();
  }

  Future<void> addHabit(Habit habit) async {
    await _habitBox.put(habit.id, habit);
  }

  Future<void> updateHabit(Habit habit) async {
    await habit.save(); 
  }

  Future<void> deleteHabit(String id) async {
    await _habitBox.delete(id);
  }
}
