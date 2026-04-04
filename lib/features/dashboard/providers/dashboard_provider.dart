import 'dart:math';
import 'package:flutter/material.dart';
import '../../tasks/models/task_model.dart';
import '../../../core/constants/quotes.dart';
import '../../../core/services/firestore_service.dart';

class DashboardProvider extends ChangeNotifier {
  final _firestoreService = FirestoreService();
  String _quote = '';
  List<TaskModel> _tasks = [];

  String get quote => _quote;

  List<TaskModel> get topTasks {
    final pending = _tasks.where((t) => !t.isCompleted).toList();
    pending.sort((a, b) => a.priority.order.compareTo(b.priority.order));
    return pending.take(5).toList();
  }

  void init(String langCode) {
    _pickRandomQuote(langCode);
    _listenToTasks();
  }

  void _listenToTasks() {
    _firestoreService.getTasks().listen((tasks) {
      _tasks = tasks;
      notifyListeners();
    });
  }

  void _pickRandomQuote(String langCode) {
    final rand = Random();
    final quotes = AppQuotes.motivational[langCode] ?? AppQuotes.motivational['es']!;
    _quote = quotes[rand.nextInt(quotes.length)];
    notifyListeners();
  }

  void refreshQuote(String langCode) {
    _pickRandomQuote(langCode);
  }
}