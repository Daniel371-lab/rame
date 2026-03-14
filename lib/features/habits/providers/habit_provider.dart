import 'package:flutter/material.dart';
import '../models/habit_model.dart';

class HabitProvider extends ChangeNotifier {
  final List<HabitModel> _habits = [];

  List<HabitModel> get habits => _habits;

  List<HabitModel> get todayHabits =>
      _habits.where((h) => h.isScheduledToday()).toList();

  int get todayCompleted =>
      todayHabits.where((h) => h.isCompletedToday()).length;

  int get todayTotal => todayHabits.length;

  void addHabit(HabitModel habit) {
    _habits.add(habit);
    notifyListeners();
  }

  void toggleToday(String habitId) {
    final index = _habits.indexWhere((h) => h.id == habitId);
    if (index == -1) return;

    final habit = _habits[index];
    final today = DateTime.now();
    final todayClean = DateTime(today.year, today.month, today.day);

    final alreadyDone = habit.isCompletedToday();
    List<DateTime> newDates;

    if (alreadyDone) {
      newDates = habit.completedDates
          .where((d) =>
              !(d.year == todayClean.year &&
                d.month == todayClean.month &&
                d.day == todayClean.day))
          .toList();
    } else {
      newDates = [...habit.completedDates, todayClean];
    }

    _habits[index] = habit.copyWith(completedDates: newDates);
    notifyListeners();
  }

  void editHabit(HabitModel updated) {
    final index = _habits.indexWhere((h) => h.id == updated.id);
    if (index != -1) {
      _habits[index] = updated;
      notifyListeners();
    }
  }

  void deleteHabit(String habitId) {
    _habits.removeWhere((h) => h.id == habitId);
    notifyListeners();
  }
}