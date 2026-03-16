enum ReminderType { once, interval, daily }

class ReminderModel {
  final String id;
  final String title;
  final DateTime dateTime;
  final bool isCompleted;
  final DateTime createdAt;
  final ReminderType type;
  final int? intervalMinutes;
  final DateTime? intervalEnd;
  final bool repeatDaily;

  ReminderModel({
    required this.id,
    required this.title,
    required this.dateTime,
    this.isCompleted = false,
    required this.createdAt,
    this.type = ReminderType.once,
    this.intervalMinutes,
    this.intervalEnd,
    this.repeatDaily = false,
  });

  bool get isUpcoming {
    final now = DateTime.now();
    final diff = dateTime.difference(now).inMinutes;
    return diff >= 0 && diff <= 60;
  }

  bool get isPast => dateTime.isBefore(DateTime.now()) && !isCompleted;

  String get typeLabel {
    switch (type) {
      case ReminderType.once:
        return 'Una vez';
      case ReminderType.interval:
        return intervalMinutes != null
            ? 'Cada ${_formatInterval(intervalMinutes!)}'
            : 'Repetitivo';
      case ReminderType.daily:
        return 'Diario';
    }
  }

  String _formatInterval(int minutes) {
    if (minutes < 60) return '$minutes min';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}min';
  }

  String get timeLabel {
    final now = DateTime.now();
    final diff = dateTime.difference(now).inMinutes;
    if (diff < 0 && !isCompleted) return 'Vencido';
    if (diff == 0) return '¡Ahora!';
    if (diff > 0 && diff < 60) return 'En $diff min';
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

    if (type == ReminderType.daily) return 'Diario · $timeStr';
    if (type == ReminderType.interval) {
      final endStr = intervalEnd != null
          ? '${intervalEnd!.hour.toString().padLeft(2, '0')}:${intervalEnd!.minute.toString().padLeft(2, '0')}'
          : '';
      return 'Cada ${_formatInterval(intervalMinutes ?? 0)} · $timeStr${endStr.isNotEmpty ? ' - $endStr' : ''}';
    }
    if (isToday) return 'Hoy · $timeStr';
    if (isTomorrow) return 'Mañana · $timeStr';
    return '${dateTime.day} ${months[dateTime.month - 1]} · $timeStr';
  }

  List<DateTime> getScheduledTimes() {
    if (type == ReminderType.once) return [dateTime];
    if (type == ReminderType.daily) return [dateTime];
    if (type == ReminderType.interval && intervalMinutes != null) {
      final times = <DateTime>[];
      var current = dateTime;
      final end = intervalEnd ?? dateTime.add(const Duration(hours: 12));
      while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
        times.add(current);
        current = current.add(Duration(minutes: intervalMinutes!));
      }
      return times;
    }
    return [dateTime];
  }

  ReminderModel copyWith({
    String? id,
    String? title,
    DateTime? dateTime,
    bool? isCompleted,
    DateTime? createdAt,
    ReminderType? type,
    int? intervalMinutes,
    DateTime? intervalEnd,
    bool? repeatDaily,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      title: title ?? this.title,
      dateTime: dateTime ?? this.dateTime,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      type: type ?? this.type,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      intervalEnd: intervalEnd ?? this.intervalEnd,
      repeatDaily: repeatDaily ?? this.repeatDaily,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'dateTime': dateTime.toIso8601String(),
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'type': type.name,
      'intervalMinutes': intervalMinutes,
      'intervalEnd': intervalEnd?.toIso8601String(),
      'repeatDaily': repeatDaily,
    };
  }

  factory ReminderModel.fromMap(Map<String, dynamic> map) {
    return ReminderModel(
      id: map['id'],
      title: map['title'],
      dateTime: DateTime.parse(map['dateTime']),
      isCompleted: map['isCompleted'] ?? false,
      createdAt: DateTime.parse(map['createdAt']),
      type: ReminderType.values.firstWhere(
        (t) => t.name == map['type'],
        orElse: () => ReminderType.once,
      ),
      intervalMinutes: map['intervalMinutes'],
      intervalEnd: map['intervalEnd'] != null
          ? DateTime.parse(map['intervalEnd'])
          : null,
      repeatDaily: map['repeatDaily'] ?? false,
    );
  }
}