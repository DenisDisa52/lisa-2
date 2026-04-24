enum ExerciseType { warmup, main, cooldown }

enum EquipmentType { none, dumbbells, barbell, resistanceBands, pullUpBar, mat, kettlebell }

enum FitnessGoal { weightLoss, muscle, tone }

enum FitnessLevel { beginner, intermediate, advanced }

enum EnergyState { energetic, tired }

class Exercise {
  final String id;
  final String name;
  final String description;
  final ExerciseType type;
  final int durationSeconds; // Default duration in seconds
  final EquipmentType equipment;
  final String targetMuscles;
  final int intensity; // 1-10 scale

  const Exercise({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.durationSeconds,
    required this.equipment,
    required this.targetMuscles,
    required this.intensity,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Unknown Exercise',
      description: json['description'] ?? '',
      type: _parseExerciseType(json['type'] ?? 'main'),
      equipment: _parseEquipment(json['equipment'] ?? 'none'),
      durationSeconds: json['duration_seconds'] ?? 60,
      targetMuscles: json['target_muscles'] ?? 'Full Body',
      intensity: json['intensity'] ?? 5,
    );
  }

  static ExerciseType _parseExerciseType(String type) {
    switch (type.toLowerCase()) {
      case 'warmup':
        return ExerciseType.warmup;
      case 'cooldown':
        return ExerciseType.cooldown;
      default:
        return ExerciseType.main;
    }
  }

  static EquipmentType _parseEquipment(String equipment) {
    switch (equipment.toLowerCase()) {
      case 'dumbbells':
        return EquipmentType.dumbbells;
      case 'barbell':
        return EquipmentType.barbell;
      case 'resistance_bands':
      case 'resistance bands':
        return EquipmentType.resistanceBands;
      case 'pull_up_bar':
      case 'pull up bar':
        return EquipmentType.pullUpBar;
      case 'mat':
        return EquipmentType.mat;
      case 'kettlebell':
        return EquipmentType.kettlebell;
      default:
        return EquipmentType.none;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.name,
      'duration_seconds': durationSeconds,
      'equipment': equipment.name,
      'target_muscles': targetMuscles,
      'intensity': intensity,
    };
  }

  Exercise copyWith({
    String? id,
    String? name,
    String? description,
    ExerciseType? type,
    int? durationSeconds,
    EquipmentType? equipment,
    String? targetMuscles,
    int? intensity,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      equipment: equipment ?? this.equipment,
      targetMuscles: targetMuscles ?? this.targetMuscles,
      intensity: intensity ?? this.intensity,
    );
  }
}
