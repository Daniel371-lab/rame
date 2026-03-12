class DiaryEntry {
  final String id;
  final String emoji;
  final String? title;
  final String content;
  final DateTime createdAt;

  DiaryEntry({
    required this.id,
    required this.emoji,
    this.title,
    required this.content,
    required this.createdAt,
  });

  String get displayTitle {
    if (title != null && title!.isNotEmpty) return title!;
    return content.length > 50 ? '${content.substring(0, 50)}...' : content;
  }

  String get contentPreview {
    return content.length > 100 ? '${content.substring(0, 100)}...' : content;
  }

  DiaryEntry copyWith({
    String? id,
    String? emoji,
    String? title,
    String? content,
    DateTime? createdAt,
  }) {
    return DiaryEntry(
      id: id ?? this.id,
      emoji: emoji ?? this.emoji,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'emoji': emoji,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory DiaryEntry.fromMap(Map<String, dynamic> map) {
    return DiaryEntry(
      id: map['id'],
      emoji: map['emoji'],
      title: map['title'],
      content: map['content'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}