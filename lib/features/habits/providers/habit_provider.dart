import 'package:flutter/material.dart';
import '../models/habit_model.dart';
import '../../../core/services/firestore_service.dart';

class HabitProvider extends ChangeNotifier {
  final _firestoreService = FirestoreService();
  List<HabitModel> _habits = [];

  List<HabitModel> get habits => _habits;

  List<HabitModel> get todayHabits =>
      _habits.where((h) => h.isScheduledToday()).toList();

  int get todayCompleted =>
      todayHabits.where((h) => h.isCompletedToday()).length;

  int get todayTotal => todayHabits.length;

  void listenToHabits() {
    _firestoreService.getHabits().listen((habits) {
      _habits = habits;
      notifyListeners();
    });
  }

  void addHabit(HabitModel habit) async {
    await _firestoreService.saveHabit(habit);
  }

  void toggleToday(String habitId) async {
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

    final updated = habit.copyWith(completedDates: newDates);
    await _firestoreService.saveHabit(updated);
  }

  void editHabit(HabitModel updated) async {
    await _firestoreService.saveHabit(updated);
  }

  void deleteHabit(String habitId) async {
    await _firestoreService.deleteHabit(habitId);
  }
}