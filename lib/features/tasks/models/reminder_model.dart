class ReminderModel {
  final String id;
  final String title;
  final DateTime dateTime;
  final bool isCompleted;
  final DateTime createdAt;

  ReminderModel({
    required this.id,
    required this.title,
    required this.dateTime,
    this.isCompleted = false,
    required this.createdAt,
  });

  bool get isUpcoming {
    final now = DateTime.now();
    final diff = dateTime.difference(now).inMinutes;
    return diff >= 0 && diff <= 60;
  }

  bool get isPast => dateTime.isBefore(DateTime.now()) && !isCompleted;

  String get timeLabel {
    final now = DateTime.now();
    final diff = dateTime.difference(now).inMinutes;
    if (diff < 0) return 'Vencido';
    if (diff == 0) return '¡Ahora!';
    if (diff < 60) return 'En $diff min';
    if (diff < 120) return 'En 1 hora';
    return _formatDateTime();
  }

  String _formatDateTime() {
    final months = [
      'ene', 'feb', 'mar', 'abr', 'may', 'jun',
      'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
    ];
    final now = DateTime.now();
    final isToday = dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
    final isTomorrow = dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day + 1;

    final timeStr =
        '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';

    if (isToday) return 'Hoy · $timeStr';
    if (isTomorrow) return 'Mañana · $timeStr';
    return '${dateTime.day} ${months[dateTime.month - 1]} · $timeStr';
  }

  ReminderModel copyWith({
    String? id,
    String? title,
    DateTime? dateTime,
    bool? isCompleted,
    DateTime? createdAt,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      title: title ?? this.title,
      dateTime: dateTime ?? this.dateTime,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'dateTime': dateTime.toIso8601String(),
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ReminderModel.fromMap(Map<String, dynamic> map) {
    return ReminderModel(
      id: map['id'],
      title: map['title'],
      dateTime: DateTime.parse(map['dateTime']),
      isCompleted: map['isCompleted'] ?? false,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}