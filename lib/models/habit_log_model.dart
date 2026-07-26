class HabitLogModel {
  final String id;
  final String habitId;
  final String userId;
  final DateTime date; // Store date without time (e.g., 2023-10-27 00:00:00)
  final bool completed;
  final DateTime completedTime;

  HabitLogModel({
    required this.id,
    required this.habitId,
    required this.userId,
    required this.date,
    this.completed = true,
    required this.completedTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'habitId': habitId,
      'userId': userId,
      'date': DateTime(date.year, date.month, date.day).millisecondsSinceEpoch,
      'completed': completed,
      'completedTime': completedTime.millisecondsSinceEpoch,
    };
  }

  factory HabitLogModel.fromMap(Map<String, dynamic> map) {
    return HabitLogModel(
      id: map['id'] ?? '',
      habitId: map['habitId'] ?? '',
      userId: map['userId'] ?? '',
      date: DateTime.fromMillisecondsSinceEpoch(map['date']),
      completed: map['completed'] ?? true,
      completedTime: DateTime.fromMillisecondsSinceEpoch(map['completedTime']),
    );
  }
}
