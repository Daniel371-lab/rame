import 'package:flutter/material.dart';
import '../models/goal_model.dart';

class GoalProvider extends ChangeNotifier {
  final List<GoalModel> _goals = [];

  List<GoalModel> get goals => _goals;

  List<GoalModel> get activeGoals =>
      _goals.where((g) => !g.isCompleted).toList();

  List<GoalModel> get completedGoals =>
      _goals.where((g) => g.isCompleted).toList();

  void addGoal(GoalModel goal) {
    _goals.add(goal);
    notifyListeners();
  }

  void editGoal(GoalModel updated) {
    final index = _goals.indexWhere((g) => g.id == updated.id);
    if (index != -1) {
      _goals[index] = updated;
      notifyListeners();
    }
  }

  void deleteGoal(String goalId) {
    _goals.removeWhere((g) => g.id == goalId);
    notifyListeners();
  }

  void toggleStep(String goalId, String stepId) {
    final goalIndex = _goals.indexWhere((g) => g.id == goalId);
    if (goalIndex == -1) return;

    final goal = _goals[goalIndex];
    final newSteps = goal.steps.map((s) {
      if (s.id == stepId) return s.copyWith(isCompleted: !s.isCompleted);
      return s;
    }).toList();

    _goals[goalIndex] = goal.copyWith(steps: newSteps);
    notifyListeners();
  }
}