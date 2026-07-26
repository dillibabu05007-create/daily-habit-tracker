import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/habit_model.dart';
import '../models/habit_log_model.dart';
import '../services/habit_service.dart';
import '../services/notification_service.dart';

class HabitProvider with ChangeNotifier {
  final HabitService _habitService = HabitService();
  final NotificationService _notificationService = NotificationService();
  final _uuid = const Uuid();

  List<HabitModel> _habits = [];
  List<HabitLogModel> _allLogs = [];
  List<HabitLogModel> _todayLogs = [];
  bool _isLoading = false;

  List<HabitModel> get habits => _habits;
  List<HabitLogModel> get allLogs => _allLogs;
  List<HabitLogModel> get todayLogs => _todayLogs;
  bool get isLoading => _isLoading;

  void listenToHabits(String userId) {
    _isLoading = true;
    
    _habitService.getHabits(userId).listen((habitList) {
      _habits = habitList;
      _notificationService.updateHabits(habitList);
      _isLoading = false;
      notifyListeners();
    });

    _habitService.getHabitLogs(userId, DateTime.now()).listen((logList) {
      _todayLogs = logList;
      notifyListeners();
    });

    _habitService.getUserLogs(userId).listen((logList) {
      _allLogs = logList;
      notifyListeners();
    });
  }

  bool isHabitCompletedToday(String habitId) {
    return _todayLogs.any((log) => log.habitId == habitId);
  }

  double get todayProgress {
    if (_habits.isEmpty) return 0.0;
    return _todayLogs.length / _habits.length;
  }

  int get currentStreak {
    if (_allLogs.isEmpty) return 0;
    
    final dates = _allLogs
        .map((log) => DateTime(log.date.year, log.date.month, log.date.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    int streak = 0;
    DateTime today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    DateTime checkDate = today;

    if (!dates.contains(today)) {
      checkDate = today.subtract(const Duration(days: 1));
    }

    while (dates.contains(checkDate)) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get totalCompletions => _allLogs.length;

  Map<DateTime, int> getWeeklyData() {
    Map<DateTime, int> data = {};
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final count = _allLogs.where((log) => 
        log.date.year == date.year && 
        log.date.month == date.month && 
        log.date.day == date.day
      ).length;
      data[date] = count;
    }
    return data;
  }

  Future<void> addHabit({
    required String userId,
    required String title,
    String description = '',
    required String category,
    required int colorValue,
    required int iconCodePoint,
    required String reminderTime,
  }) async {
    final now = DateTime.now();
    final habit = HabitModel(
      id: _uuid.v4(),
      userId: userId,
      title: title,
      description: description,
      category: category,
      colorValue: colorValue,
      iconCodePoint: iconCodePoint,
      reminderTime: reminderTime,
      createdAt: now,
      updatedAt: now,
    );

    _habits.insert(0, habit);
    notifyListeners();

    try {
      await _habitService.addHabit(habit);
    } catch (e) {
      _habits.removeWhere((h) => h.id == habit.id);
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateHabit(HabitModel habit) async {
    final updatedHabit = habit.copyWith(updatedAt: DateTime.now());
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index != -1) {
      _habits[index] = updatedHabit;
      notifyListeners();
    }
    await _habitService.updateHabit(updatedHabit);
  }

  Future<void> toggleHabit(String userId, String habitId) async {
    final isCompleted = isHabitCompletedToday(habitId);
    if (!isCompleted) {
      _todayLogs.add(HabitLogModel(
        id: 'temp', habitId: habitId, userId: userId, date: DateTime.now(), completedTime: DateTime.now()
      ));
    } else {
      _todayLogs.removeWhere((log) => log.habitId == habitId);
    }
    notifyListeners();

    await _habitService.toggleHabitCompletion(
      userId: userId,
      habitId: habitId,
      date: DateTime.now(),
      isCompleted: !isCompleted,
    );
  }

  Future<void> deleteHabit(String habitId) async {
    _habits.removeWhere((h) => h.id == habitId);
    notifyListeners();
    await _habitService.deleteHabit(habitId);
  }
}
