class HabitModel {
  final String id;
  final String name;
  final String emoji;
  final List<int> weekDays;
  final DateTime createdAt;
  final List<DateTime> completedDates;
  final int? reminderHour;
  final int? reminderMinute;

  HabitModel({
    required this.id,
    required this.name,
    required this.emoji,
    required this.weekDays,
    required this.createdAt,
    this.completedDates = const [],
    this.reminderHour,
    this.reminderMinute,
  });

  String? get reminderLabel {
    if (reminderHour == null || reminderMinute == null) return null;
    final h = reminderHour.toString().padLeft(2, '0');
    final m = reminderMinute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  bool isCompletedToday() {
    final today = DateTime.now();
    return completedDates.any((d) =>
        d.year == today.year && d.month == today.month && d.day == today.day);
  }

  bool isScheduledToday() {
    final weekday = DateTime.now().weekday;
    return weekDays.contains(weekday);
  }

  int get streak {
    if (completedDates.isEmpty) return 0;
    final sorted = completedDates
        .map((d) => DateTime(d.year, d.month, d.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    int count = 0;
    DateTime check = DateTime.now();
    check = DateTime(check.year, check.month, check.day);

    for (final date in sorted) {
      if (date == check || date == check.subtract(const Duration(days: 1))) {
        count++;
        check = check.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return count;
  }

  HabitModel copyWith({
    String? id,
    String? name,
    String? emoji,
    List<int>? weekDays,
    DateTime? createdAt,
    List<DateTime>? completedDates,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return HabitModel(
      id: id ?? this.id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      weekDays: weekDays ?? this.weekDays,
      createdAt: createdAt ?? this.createdAt,
      completedDates: completedDates ?? this.completedDates,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'emoji': emoji,
      'weekDays': weekDays,
      'createdAt': createdAt.toIso8601String(),
      'completedDates': completedDates.map((d) => d.toIso8601String()).toList(),
      'reminderHour': reminderHour,
      'reminderMinute': reminderMinute,
    };
  }

  factory HabitModel.fromMap(Map<String, dynamic> map) {
    return HabitModel(
      id: map['id'],
      name: map['name'],
      emoji: map['emoji'],
      weekDays: List<int>.from(map['weekDays']),
      createdAt: DateTime.parse(map['createdAt']),
      completedDates: (map['completedDates'] as List)
          .map((d) => DateTime.parse(d))
          .toList(),
      reminderHour: map['reminderHour'],
      reminderMinute: map['reminderMinute'],
    );
  }
}