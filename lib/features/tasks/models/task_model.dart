enum TaskPriority { high, medium, low }

extension TaskPriorityExtension on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.high:   return 'Alta';
      case TaskPriority.medium: return 'Media';
      case TaskPriority.low:    return 'Baja';
    }
  }

  int get order {
    switch (this) {
      case TaskPriority.high:   return 0;
      case TaskPriority.medium: return 1;
      case TaskPriority.low:    return 2;
    }
  }
}

class SubTask {
  final String id;
  final String title;
  bool isCompleted;

  SubTask({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  SubTask copyWith({String? id, String? title, bool? isCompleted}) {
    return SubTask(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
    };
  }

  factory SubTask.fromMap(Map<String, dynamic> map) {
    return SubTask(
      id: map['id'],
      title: map['title'],
      isCompleted: map['isCompleted'] ?? false,
    );
  }
}

class TaskModel {
  final String id;
  final String title;
  final String? description;
  final TaskPriority priority;
  bool isCompleted;
  final DateTime createdAt;
  final DateTime? dueDate;
  final DateTime? completedAt;
  final List<SubTask> subtasks;

  TaskModel({
    required this.id,
    required this.title,
    this.description,
    required this.priority,
    this.isCompleted = false,
    required this.createdAt,
    this.dueDate,
    this.completedAt,
    this.subtasks = const [],
  });

  int get completedSubtasks =>
      subtasks.where((s) => s.isCompleted).length;
  bool get hasSubtasks => subtasks.isNotEmpty;

  String get progressText {
    if (!hasSubtasks) return '';
    return '${completedSubtasks}/${subtasks.length} subtareas';
  }

  double get progressValue {
    if (!hasSubtasks) return 0;
    return completedSubtasks / subtasks.length;
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    TaskPriority? priority,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? dueDate,
    DateTime? completedAt,
    List<SubTask>? subtasks,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      completedAt: completedAt ?? this.completedAt,
      subtasks: subtasks ?? this.subtasks,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'priority': priority.name,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'subtasks': subtasks.map((s) => s.toMap()).toList(),
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      priority: TaskPriority.values.firstWhere(
        (p) => p.name == map['priority'],
        orElse: () => TaskPriority.medium,
      ),
      isCompleted: map['isCompleted'] ?? false,
      createdAt: DateTime.parse(map['createdAt']),
      dueDate: map['dueDate'] != null
          ? DateTime.parse(map['dueDate'])
          : null,
      completedAt: map['completedAt'] != null
          ? DateTime.parse(map['completedAt'])
          : null,
      subtasks: (map['subtasks'] as List<dynamic>? ?? [])
          .map((s) => SubTask.fromMap(s))
          .toList(),
    );
  }
}