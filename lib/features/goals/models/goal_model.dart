class GoalModel {
  final String id;
  final String title;
  final String emoji;
  final String? description;
  final DateTime? deadline;
  final List<GoalStep> steps;
  final DateTime createdAt;
  final bool manuallyCompleted;

  GoalModel({
    required this.id,
    required this.title,
    required this.emoji,
    this.description,
    this.deadline,
    this.steps = const [],
    required this.createdAt,
    this.manuallyCompleted = false,
  });

  double get progress {
    if (steps.isEmpty) return manuallyCompleted ? 1.0 : 0.0;
    final completed = steps.where((s) => s.isCompleted).length;
    return completed / steps.length;
  }

  bool get isCompleted =>
      manuallyCompleted ||
      (steps.isNotEmpty && steps.every((s) => s.isCompleted));

  GoalModel copyWith({
    String? id,
    String? title,
    String? emoji,
    String? description,
    DateTime? deadline,
    List<GoalStep>? steps,
    DateTime? createdAt,
    bool? manuallyCompleted,
    bool? isCompleted,
  }) {
    return GoalModel(
      id: id ?? this.id,
      title: title ?? this.title,
      emoji: emoji ?? this.emoji,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      steps: steps ?? this.steps,
      createdAt: createdAt ?? this.createdAt,
      manuallyCompleted:
          isCompleted ?? manuallyCompleted ?? this.manuallyCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'emoji': emoji,
      'description': description,
      'deadline': deadline?.toIso8601String(),
      'steps': steps.map((s) => s.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'manuallyCompleted': manuallyCompleted,
    };
  }

  factory GoalModel.fromMap(Map<String, dynamic> map) {
    return GoalModel(
      id: map['id'],
      title: map['title'],
      emoji: map['emoji'],
      description: map['description'],
      deadline:
          map['deadline'] != null ? DateTime.parse(map['deadline']) : null,
      steps: (map['steps'] as List)
          .map((s) => GoalStep.fromMap(s))
          .toList(),
      createdAt: DateTime.parse(map['createdAt']),
      manuallyCompleted: map['manuallyCompleted'] ?? false,
    );
  }
}

class GoalStep {
  final String id;
  final String title;
  final bool isCompleted;

  GoalStep({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  GoalStep copyWith({String? id, String? title, bool? isCompleted}) {
    return GoalStep(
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

  factory GoalStep.fromMap(Map<String, dynamic> map) {
    return GoalStep(
      id: map['id'],
      title: map['title'],
      isCompleted: map['isCompleted'] ?? false,
    );
  }
}