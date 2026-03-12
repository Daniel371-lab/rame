import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/constants/quotes.dart';

class DashboardProvider extends ChangeNotifier {
  String _quote = '';
  bool _isLoading = false;
  int _completedToday = 0;

  String get quote => _quote;
  bool get isLoading => _isLoading;
  int get completedToday => _completedToday;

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
}