class FoodLog {
  const FoodLog({
    required this.id,
    required this.name,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fats,
    required this.loggedAt,
    this.source = FoodLogSource.manual,
  });

  final String id;
  final String name;
  final int calories;
  final double carbs;
  final double protein;
  final double fats;
  final DateTime loggedAt;
  final FoodLogSource source;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'calories': calories,
      'carbs': carbs,
      'protein': protein,
      'fats': fats,
      'loggedAt': loggedAt.toIso8601String(),
      'source': source.name,
    };
  }

  factory FoodLog.fromJson(Map<dynamic, dynamic> json) {
    return FoodLog(
      id: json['id'] as String,
      name: json['name'] as String,
      calories: (json['calories'] as num).round(),
      carbs: (json['carbs'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      fats: (json['fats'] as num).toDouble(),
      loggedAt: DateTime.parse(json['loggedAt'] as String),
      source: FoodLogSource.values.firstWhere(
        (value) => value.name == json['source'],
        orElse: () => FoodLogSource.manual,
      ),
    );
  }
}

enum FoodLogSource { manual, barcodeSimulator, labelSimulator, aiSuggestion }
