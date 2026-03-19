import 'package:flutter/material.dart';

class DiaryEntry {
  final String id;
  final String emoji;
  final String emojiLabel;
  final String? title;
  final String content;
  final DateTime createdAt;
  final Color paperColor;
  final String? themeId;

  DiaryEntry({
    required this.id,
    required this.emoji,
    required this.emojiLabel,
    this.title,
    required this.content,
    required this.createdAt,
    this.paperColor = Colors.white,
    this.themeId,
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
    String? emojiLabel,
    String? title,
    String? content,
    DateTime? createdAt,
    Color? paperColor,
    String? themeId,
  }) {
    return DiaryEntry(
      id: id ?? this.id,
      emoji: emoji ?? this.emoji,
      emojiLabel: emojiLabel ?? this.emojiLabel,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      paperColor: paperColor ?? this.paperColor,
      themeId: themeId ?? this.themeId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'emoji': emoji,
      'emojiLabel': emojiLabel,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'paperColor': paperColor.value,
      'themeId': themeId,
    };
  }

  factory DiaryEntry.fromMap(Map<String, dynamic> map) {
    return DiaryEntry(
      id: map['id'],
      emoji: map['emoji'],
      emojiLabel: map['emojiLabel'] ?? '',
      title: map['title'],
      content: map['content'],
      createdAt: DateTime.parse(map['createdAt']),
      paperColor: Color(map['paperColor'] ?? Colors.white.value),
      themeId: map['themeId'],
    );
  }
}