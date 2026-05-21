import 'food_log.dart';

class NutritionTotals {
  const NutritionTotals({
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fats,
  });

  final int calories;
  final double carbs;
  final double protein;
  final double fats;

  static const empty = NutritionTotals(
    calories: 0,
    carbs: 0,
    protein: 0,
    fats: 0,
  );

  factory NutritionTotals.fromLogs(Iterable<FoodLog> logs) {
    return logs.fold<NutritionTotals>(
      NutritionTotals.empty,
      (total, log) => NutritionTotals(
        calories: total.calories + log.calories,
        carbs: total.carbs + log.carbs,
        protein: total.protein + log.protein,
        fats: total.fats + log.fats,
      ),
    );
  }
}
