import 'package:flutter/material.dart';
import '../models/goal_model.dart';
import '../../../core/services/firestore_service.dart';

class GoalProvider extends ChangeNotifier {
  final _firestoreService = FirestoreService();
  List<GoalModel> _goals = [];

  List<GoalModel> get goals => _goals;

  List<GoalModel> get activeGoals =>
      _goals.where((g) => !g.isCompleted).toList();

  List<GoalModel> get completedGoals =>
      _goals.where((g) => g.isCompleted).toList();

  void listenToGoals() {
    _firestoreService.getGoals().listen((goals) {
      _goals = goals;
      notifyListeners();
    });
  }

  void addGoal(GoalModel goal) async {
    await _firestoreService.saveGoal(goal);
  }

  void editGoal(GoalModel updated) async {
    await _firestoreService.saveGoal(updated);
  }

  void deleteGoal(String goalId) async {
    await _firestoreService.deleteGoal(goalId);
  }

  void toggleStep(String goalId, String stepId) async {
    final goal = _goals.firstWhere((g) => g.id == goalId);
    final newSteps = goal.steps.map((s) {
      if (s.id == stepId) return s.copyWith(isCompleted: !s.isCompleted);
      return s;
    }).toList();
    final updated = goal.copyWith(steps: newSteps);
    await _firestoreService.saveGoal(updated);
  }
}