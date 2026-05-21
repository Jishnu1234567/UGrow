import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../core/database/hive_database.dart';
import '../../shared/models/food_log.dart';
import '../../shared/models/nutrition_totals.dart';
import '../../shared/models/weight_entry.dart';
import '../../shared/models/workout.dart';

class AppDataProvider extends ChangeNotifier {
  AppDataProvider(this._database);

  final HiveDatabase _database;

  final List<FoodLog> _foodLogs = [];
  final List<WorkoutRoutine> _workouts = [];
  final List<WeightEntry> _weightEntries = [];

  bool _isGuestMode = true;
  int _dailyCalorieGoal = 2200;

  List<FoodLog> get foodLogs => List.unmodifiable(_foodLogs);
  List<WorkoutRoutine> get workouts => List.unmodifiable(_workouts);
  List<WeightEntry> get weightEntries => List.unmodifiable(_weightEntries);
  bool get isGuestMode => _isGuestMode;
  int get dailyCalorieGoal => _dailyCalorieGoal;

  List<FoodLog> get todaysFoodLogs {
    final now = DateTime.now();
    return _foodLogs.where((log) => _isSameDay(log.loggedAt, now)).toList();
  }

  NutritionTotals get todaysNutritionTotals {
    return NutritionTotals.fromLogs(todaysFoodLogs);
  }

  int get remainingCalories {
    return max(0, dailyCalorieGoal - todaysNutritionTotals.calories);
  }

  double get calorieProgress {
    return (todaysNutritionTotals.calories / dailyCalorieGoal).clamp(0, 1);
  }

  int get estimatedActiveBurn {
    return _calculateEstimatedActiveBurn();
  }

  Future<void> load() async {
    _foodLogs
      ..clear()
      ..addAll(
        _database.foodLogs.values.map(FoodLog.fromJson).toList()
          ..sort((a, b) => b.loggedAt.compareTo(a.loggedAt)),
      );

    _workouts
      ..clear()
      ..addAll(
        _database.workouts.values.map(WorkoutRoutine.fromJson).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      );

    _weightEntries
      ..clear()
      ..addAll(
        _database.weightHistory.values.map(WeightEntry.fromJson).toList()
          ..sort((a, b) => a.loggedAt.compareTo(b.loggedAt)),
      );

    _isGuestMode =
        _database.settings.get('isGuestMode', defaultValue: true) as bool;
    _dailyCalorieGoal =
        _database.settings.get('dailyCalorieGoal', defaultValue: 2200) as int;
    notifyListeners();
  }

  Future<void> addFoodLog(FoodLog log) async {
    _foodLogs.insert(0, log);
    await _database.foodLogs.put(log.id, log.toJson());
    notifyListeners();
  }

  Future<void> deleteFoodLog(String id) async {
    _foodLogs.removeWhere((log) => log.id == id);
    await _database.foodLogs.delete(id);
    notifyListeners();
  }

  Future<void> saveWorkout(WorkoutRoutine routine) async {
    final index = _workouts.indexWhere((item) => item.id == routine.id);
    if (index == -1) {
      _workouts.insert(0, routine);
    } else {
      _workouts[index] = routine;
    }
    await _database.workouts.put(routine.id, routine.toJson());
    notifyListeners();
  }

  Future<void> logWorkoutSession(String routineId) async {
    final index = _workouts.indexWhere((routine) => routine.id == routineId);
    if (index == -1) {
      return;
    }

    final updated = _workouts[index].copyWith(lastLoggedAt: DateTime.now());
    _workouts[index] = updated;
    await _database.workouts.put(updated.id, updated.toJson());
    notifyListeners();
  }

  Future<void> addWeightEntry(WeightEntry entry) async {
    _weightEntries.add(entry);
    _weightEntries.sort((a, b) => a.loggedAt.compareTo(b.loggedAt));
    await _database.weightHistory.put(entry.id, entry.toJson());
    notifyListeners();
  }

  Future<void> setDailyCalorieGoal(int goal) async {
    _dailyCalorieGoal = goal.clamp(1000, 6000);
    await _database.settings.put('dailyCalorieGoal', _dailyCalorieGoal);
    notifyListeners();
  }

  Future<void> setGuestMode(bool value) async {
    _isGuestMode = value;
    await _database.settings.put('isGuestMode', value);
    notifyListeners();
  }

  FoodLog foodLogFromMockJson(
    Map<String, dynamic> json, {
    required FoodLogSource source,
  }) {
    return FoodLog(
      id: _newId('food'),
      name: json['name'] as String,
      calories: (json['calories'] as num).round(),
      carbs: (json['carbs'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      fats: (json['fats'] as num).toDouble(),
      loggedAt: DateTime.now(),
      source: source,
    );
  }

  WorkoutRoutine createRoutine({
    required String name,
    required List<WorkoutExercise> exercises,
  }) {
    return WorkoutRoutine(
      id: _newId('workout'),
      name: name,
      exercises: exercises,
      createdAt: DateTime.now(),
    );
  }

  WeightEntry createWeightEntry(double weightKg) {
    return WeightEntry(
      id: _newId('weight'),
      weightKg: weightKg,
      loggedAt: DateTime.now(),
    );
  }

  int _calculateEstimatedActiveBurn() {
    final now = DateTime.now();
    final loggedToday = _workouts.where(
      (routine) =>
          routine.lastLoggedAt != null &&
          _isSameDay(routine.lastLoggedAt!, now),
    );

    final workoutBurn = loggedToday.fold<int>(0, (sum, routine) {
      final volume = routine.exercises.fold<double>(
        0,
        (exerciseSum, exercise) =>
            exerciseSum + (exercise.sets * exercise.reps * exercise.weight),
      );
      return sum + 120 + min(280, (volume / 65).round());
    });

    final latestWeight =
        _weightEntries.isEmpty ? 75 : _weightEntries.last.weightKg.round();
    final baselineMovement = max(160, (latestWeight * 3.1).round());

    return baselineMovement + workoutBurn;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _newId(String prefix) {
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}';
  }
}
