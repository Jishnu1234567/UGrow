class WeightEntry {
  const WeightEntry({
    required this.id,
    required this.weightKg,
    required this.loggedAt,
  });

  final String id;
  final double weightKg;
  final DateTime loggedAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'weightKg': weightKg,
      'loggedAt': loggedAt.toIso8601String(),
    };
  }

  factory WeightEntry.fromJson(Map<dynamic, dynamic> json) {
    return WeightEntry(
      id: json['id'] as String,
      weightKg: (json['weightKg'] as num).toDouble(),
      loggedAt: DateTime.parse(json['loggedAt'] as String),
    );
  }
}
