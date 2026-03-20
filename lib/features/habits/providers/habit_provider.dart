import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  static const List<String> _motivationalPhrases = [
    '¡Bien hecho! Cada día cuenta. 🌱',
    '¡Excelente! Seguís construyendo. 💪',
    '¡Un día más! La constancia es clave. 🔥',
    '¡Lo lograste! Así se forman los hábitos. ⭐',
    '¡Genial! Tu yo del futuro te lo agradece. 🚀',
  ];

  static const List<String> _streakPhrases = {
    7: '¡Una semana completa! Sos increíble. 🏅',
    14: '¡Dos semanas seguidas! Ya es un hábito real. 💎',
    21: '¡21 días! La ciencia dice que ya lo tenés. 🧠',
    30: '¡Un mes entero! Nivel maestro desbloqueado. 🏆',
    66: '¡66 días! Sos oficialmente imparable. 👑',
  } as Map<int, String>;

  String getMotivationalPhrase(int streak) {
    if (_streakPhrases.containsKey(streak)) {
      return _streakPhrases[streak]!;
    }
    return _motivationalPhrases[streak % _motivationalPhrases.length];
  }

  void listenToHabits() {
    _firestoreService.getHabits().listen((habits) {
      _habits = habits;
      notifyListeners();
    });
  }

  Future<String?> toggleToday(String habitId) async {
    final index = _habits.indexWhere((h) => h.id == habitId);
    if (index == -1) return null;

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

    HapticFeedback.lightImpact();

    if (!alreadyDone) {
      return getMotivationalPhrase(updated.streak);
    }
    return null;
  }

  void addHabit(HabitModel habit) async {
    await _firestoreService.saveHabit(habit);
  }

  void editHabit(HabitModel updated) async {
    await _firestoreService.saveHabit(updated);
  }

  void deleteHabit(String habitId) async {
    await _firestoreService.deleteHabit(habitId);
  }

  Future<void> markYesterday(String habitId) async {
    final index = _habits.indexWhere((h) => h.id == habitId);
    if (index == -1) return;

    final habit = _habits[index];
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final yesterdayClean =
        DateTime(yesterday.year, yesterday.month, yesterday.day);

    final alreadyDone = habit.completedDates.any((d) =>
        d.year == yesterdayClean.year &&
        d.month == yesterdayClean.month &&
        d.day == yesterdayClean.day);

    if (!alreadyDone) {
      final newDates = [...habit.completedDates, yesterdayClean];
      final updated = habit.copyWith(completedDates: newDates);
      await _firestoreService.saveHabit(updated);
    }
  }
}