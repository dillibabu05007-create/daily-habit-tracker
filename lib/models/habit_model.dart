import 'package:flutter/material.dart';

class HabitModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String category;
  final int colorValue;
  final int iconCodePoint;
  final String reminderTime;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isArchived;

  HabitModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description = '',
    required this.category,
    required this.colorValue,
    required this.iconCodePoint,
    required this.reminderTime,
    required this.createdAt,
    required this.updatedAt,
    this.isArchived = false,
  });

  Color get color => Color(colorValue);
  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'description': description,
      'category': category,
      'colorValue': colorValue,
      'iconCodePoint': iconCodePoint,
      'reminderTime': reminderTime,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
      'isArchived': isArchived,
    };
  }

  factory HabitModel.fromMap(Map<String, dynamic> map) {
    return HabitModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? 'General',
      colorValue: map['colorValue'] ?? Colors.blue.value,
      iconCodePoint: map['iconCodePoint'] ?? Icons.star.codePoint,
      reminderTime: map['reminderTime'] ?? '08:00',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt']),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt']),
      isArchived: map['isArchived'] ?? false,
    );
  }

  HabitModel copyWith({
    String? title,
    String? description,
    String? category,
    int? colorValue,
    int? iconCodePoint,
    String? reminderTime,
    DateTime? updatedAt,
    bool? isArchived,
  }) {
    return HabitModel(
      id: id,
      userId: userId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      colorValue: colorValue ?? this.colorValue,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      reminderTime: reminderTime ?? this.reminderTime,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isArchived: isArchived ?? this.isArchived,
    );
  }
}
