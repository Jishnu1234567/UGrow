class WorkoutRoutine {
  const WorkoutRoutine({
    required this.id,
    required this.name,
    required this.exercises,
    required this.createdAt,
    this.lastLoggedAt,
  });

  final String id;
  final String name;
  final List<WorkoutExercise> exercises;
  final DateTime createdAt;
  final DateTime? lastLoggedAt;

  WorkoutRoutine copyWith({
    String? name,
    List<WorkoutExercise>? exercises,
    DateTime? lastLoggedAt,
  }) {
    return WorkoutRoutine(
      id: id,
      name: name ?? this.name,
      exercises: exercises ?? this.exercises,
      createdAt: createdAt,
      lastLoggedAt: lastLoggedAt ?? this.lastLoggedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'exercises': exercises.map((exercise) => exercise.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'lastLoggedAt': lastLoggedAt?.toIso8601String(),
    };
  }

  factory WorkoutRoutine.fromJson(Map<dynamic, dynamic> json) {
    return WorkoutRoutine(
      id: json['id'] as String,
      name: json['name'] as String,
      exercises: (json['exercises'] as List<dynamic>)
          .map(
            (item) => WorkoutExercise.fromJson(item as Map<dynamic, dynamic>),
          )
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastLoggedAt: json['lastLoggedAt'] == null
          ? null
          : DateTime.parse(json['lastLoggedAt'] as String),
    );
  }
}

class WorkoutExercise {
  const WorkoutExercise({
    required this.name,
    required this.sets,
    required this.reps,
    required this.weight,
  });

  final String name;
  final int sets;
  final int reps;
  final double weight;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'sets': sets,
      'reps': reps,
      'weight': weight,
    };
  }

  factory WorkoutExercise.fromJson(Map<dynamic, dynamic> json) {
    return WorkoutExercise(
      name: json['name'] as String,
      sets: (json['sets'] as num).round(),
      reps: (json['reps'] as num).round(),
      weight: (json['weight'] as num).toDouble(),
    );
  }
}
