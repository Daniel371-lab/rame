import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../features/diary/models/diary_entry.dart';
import '../../features/tasks/models/task_model.dart';
import '../../features/habits/models/habit_model.dart';
import '../../features/goals/models/goal_model.dart';
import '../../features/tasks/models/reminder_model.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference get _diary =>
      _db.collection('users').doc(_uid).collection('diary');

  CollectionReference get _tasks =>
      _db.collection('users').doc(_uid).collection('tasks');

  CollectionReference get _habits =>
      _db.collection('users').doc(_uid).collection('habits');

  CollectionReference get _goals =>
      _db.collection('users').doc(_uid).collection('goals');

  // DIARY
  Future<void> saveDiaryEntry(DiaryEntry entry) async {
    await _diary.doc(entry.id).set(entry.toMap());
  }

  Future<void> deleteDiaryEntry(String id) async {
    await _diary.doc(id).delete();
  }

  Stream<List<DiaryEntry>> getDiaryEntries({int limit = 50}) {
    return _diary
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => DiaryEntry.fromMap(d.data() as Map<String, dynamic>))
            .toList());
  }

  // TASKS
  Future<void> saveTask(TaskModel task) async {
    await _tasks.doc(task.id).set(task.toMap());
  }

  Future<void> deleteTask(String id) async {
    await _tasks.doc(id).delete();
  }

  Stream<List<TaskModel>> getTasks() {
    return _tasks
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => TaskModel.fromMap(d.data() as Map<String, dynamic>))
            .toList());
  }

  // HABITS
  Future<void> saveHabit(HabitModel habit) async {
    await _habits.doc(habit.id).set(habit.toMap());
  }

  Future<void> deleteHabit(String id) async {
    await _habits.doc(id).delete();
  }

  Stream<List<HabitModel>> getHabits() {
    return _habits
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => HabitModel.fromMap(d.data() as Map<String, dynamic>))
            .toList());
  }

  // GOALS
  Future<void> saveGoal(GoalModel goal) async {
    await _goals.doc(goal.id).set(goal.toMap());
  }

  Future<void> deleteGoal(String id) async {
    await _goals.doc(id).delete();
  }

  Stream<List<GoalModel>> getGoals() {
    return _goals
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => GoalModel.fromMap(d.data() as Map<String, dynamic>))
            .toList());
  }
  
  // REMINDERS
  CollectionReference get _reminders =>
      _db.collection('users').doc(_uid).collection('reminders');

  Future<void> saveReminder(ReminderModel reminder) async {
    await _reminders.doc(reminder.id).set(reminder.toMap());
  }

  Future<void> deleteReminder(String id) async {
    await _reminders.doc(id).delete();
  }

  Stream<List<ReminderModel>> getReminders() {
    return _reminders
        .orderBy('dateTime')
        .snapshots()
        .map((snap) => snap.docs
            .map((d) =>
                ReminderModel.fromMap(d.data() as Map<String, dynamic>))
            .toList());
  }

  Stream<List<ReminderModel>> getUpcomingReminders() {
    final now = DateTime.now();
    final oneHourLater = now.add(const Duration(hours: 1));
    return _reminders
        .where('dateTime',
            isGreaterThanOrEqualTo: now.toIso8601String())
        .where('dateTime',
            isLessThanOrEqualTo: oneHourLater.toIso8601String())
        .where('isCompleted', isEqualTo: false)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) =>
                ReminderModel.fromMap(d.data() as Map<String, dynamic>))
            .toList());
  }
}