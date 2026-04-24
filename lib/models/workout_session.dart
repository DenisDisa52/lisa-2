import 'package:hive_flutter/hive_flutter.dart';
import '../models/exercise.dart';

class WorkoutSession {
  final String id;
  final DateTime date;
  final List<Exercise> exercises;
  final FitnessGoal goal;
  final FitnessLevel level;
  final int durationMinutes;
  final EquipmentType equipment;
  final EnergyState state;
  final int totalDurationSeconds;
  final bool completed;

  WorkoutSession({
    required this.id,
    required this.date,
    required this.exercises,
    required this.goal,
    required this.level,
    required this.durationMinutes,
    required this.equipment,
    required this.state,
    required this.totalDurationSeconds,
    this.completed = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'exercises': exercises.map((e) => e.toJson()).toList(),
      'goal': goal.name,
      'level': level.name,
      'duration_minutes': durationMinutes,
      'equipment': equipment.name,
      'state': state.name,
      'total_duration_seconds': totalDurationSeconds,
      'completed': completed,
    };
  }

  factory WorkoutSession.fromMap(Map<dynamic, dynamic> map) {
    return WorkoutSession(
      id: map['id'] as String,
      date: DateTime.parse(map['date'] as String),
      exercises: (map['exercises'] as List)
          .map((e) => Exercise.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      goal: FitnessGoal.values.firstWhere(
        (g) => g.name == map['goal'],
        orElse: () => FitnessGoal.tone,
      ),
      level: FitnessLevel.values.firstWhere(
        (l) => l.name == map['level'],
        orElse: () => FitnessLevel.beginner,
      ),
      durationMinutes: map['duration_minutes'] as int,
      equipment: EquipmentType.values.firstWhere(
        (e) => e.name == map['equipment'],
        orElse: () => EquipmentType.none,
      ),
      state: EnergyState.values.firstWhere(
        (s) => s.name == map['state'],
        orElse: () => EnergyState.energetic,
      ),
      totalDurationSeconds: map['total_duration_seconds'] as int,
      completed: map['completed'] as bool? ?? false,
    );
  }

  WorkoutSession copyWith({
    String? id,
    DateTime? date,
    List<Exercise>? exercises,
    FitnessGoal? goal,
    FitnessLevel? level,
    int? durationMinutes,
    EquipmentType? equipment,
    EnergyState? state,
    int? totalDurationSeconds,
    bool? completed,
  }) {
    return WorkoutSession(
      id: id ?? this.id,
      date: date ?? this.date,
      exercises: exercises ?? this.exercises,
      goal: goal ?? this.goal,
      level: level ?? this.level,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      equipment: equipment ?? this.equipment,
      state: state ?? this.state,
      totalDurationSeconds: totalDurationSeconds ?? this.totalDurationSeconds,
      completed: completed ?? this.completed,
    );
  }
}

// Hive Adapters registration
Future<void> initHive() async {
  await Hive.initFlutter();
  
  // Register adapters if using Hive for complex objects
  // For now, we'll store JSON strings directly
  
  await Hive.openBox('exercises');
  await Hive.openBox('workoutHistory');
  await Hive.openBox('settings');
}
