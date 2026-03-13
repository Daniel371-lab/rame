import 'dart:math';
import 'package:flutter/material.dart';
import '../../tasks/models/task_model.dart';
import '../../../core/constants/quotes.dart';

class DashboardProvider extends ChangeNotifier {
  String _quote = '';
  List<TaskModel> _tasks = [];

  String get quote => _quote;

  List<TaskModel> get topTasks {
    final pending = _tasks.where((t) => !t.isCompleted).toList();
    pending.sort((a, b) => a.priority.order.compareTo(b.priority.order));
    return pending.take(5).toList();
  }

  void init() {
    _pickRandomQuote();
  }

  void _pickRandomQuote() {
    final rand = Random();
    _quote = AppQuotes.motivational[rand.nextInt(AppQuotes.motivational.length)];
    notifyListeners();
  }

  void refreshQuote() {
    _pickRandomQuote();
  }

  void updateTasks(List<TaskModel> tasks) {
    _tasks = tasks;
    notifyListeners();
  }
}