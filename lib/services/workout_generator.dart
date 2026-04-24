import 'dart:math';
import '../models/exercise.dart';
import '../services/history_service.dart';
import 'exercise_service.dart';

class WorkoutGenerator {
  final HistoryService _historyService;

  WorkoutGenerator(this._historyService);

  /// Generate a personalized workout based on user parameters
  Future<List<Exercise>> generateWorkout({
    required FitnessGoal goal,
    required FitnessLevel level,
    required int durationMinutes,
    required EquipmentType equipment,
    required EnergyState state,
  }) async {
    // Get all exercises from cache
    final exerciseService = ExerciseService();
    final allExercises = await exerciseService.getCachedExercises();

    // Get exercises done in last 3 days to exclude them
    final recentExerciseIds = await _historyService.getExercisesDoneInLastDays(3);

    // Filter exercises based on criteria
    final filteredExercises = _filterExercises(
      allExercises,
      goal: goal,
      level: level,
      equipment: equipment,
      state: state,
      excludedIds: recentExerciseIds,
    );

    // Select exercises for the routine
    return _selectRoutine(filteredExercises, durationMinutes);
  }

  List<Exercise> _filterExercises(
    List<Exercise> exercises, {
    required FitnessGoal goal,
    required FitnessLevel level,
    required EquipmentType equipment,
    required EnergyState state,
    required Set<String> excludedIds,
  }) {
    return exercises.where((exercise) {
      // Exclude exercises done in last 3 days
      if (excludedIds.contains(exercise.id)) {
        return false;
      }

      // If tired, filter out high-load exercises (intensity > 7)
      if (state == EnergyState.tired && exercise.intensity > 7) {
        return false;
      }

      // Filter by equipment availability
      if (equipment != EquipmentType.none && 
          exercise.equipment != EquipmentType.none &&
          exercise.equipment != equipment) {
        return false;
      }

      // If no equipment selected, prefer bodyweight exercises but don't exclude others
      if (equipment == EquipmentType.none && exercise.equipment != EquipmentType.none) {
        // Still allow but with lower priority - we'll handle this in selection
      }

      // Filter by level appropriateness
      if (!_isExerciseAppropriateForLevel(exercise, level)) {
        return false;
      }

      return true;
    }).toList();
  }

  bool _isExerciseAppropriateForLevel(Exercise exercise, FitnessLevel level) {
    switch (level) {
      case FitnessLevel.beginner:
        return exercise.intensity <= 5;
      case FitnessLevel.intermediate:
        return exercise.intensity <= 8;
      case FitnessLevel.advanced:
        return true;
    }
  }

  List<Exercise> _selectRoutine(List<Exercise> filtered, int durationMinutes) {
    final random = Random();
    
    // Separate by type
    final warmups = filtered.where((e) => e.type == ExerciseType.warmup).toList();
    final mains = filtered.where((e) => e.type == ExerciseType.main).toList();
    final cooldowns = filtered.where((e) => e.type == ExerciseType.cooldown).toList();

    // Always include 2 warm-up exercises
    final selectedWarmups = _selectExercises(warmups, 2, random);

    // Always include 2 cool-down exercises
    final selectedCooldowns = _selectExercises(cooldowns, 2, random);

    // Calculate how many main exercises based on duration
    // Assume each exercise takes about 2-3 minutes including rest
    // Warm-up and cool-down take about 4 exercises * 1.5 min = 6 minutes
    final availableTimeForMains = durationMinutes - 6;
    final numberOfMains = (availableTimeForMains / 2.5).round().clamp(2, 10);

    // Select main exercises
    final selectedMains = _selectExercises(mains, numberOfMains, random);

    // Combine all exercises
    final routine = <Exercise>[
      ...selectedWarmups,
      ...selectedMains,
      ...selectedCooldowns,
    ];

    return routine;
  }

  List<Exercise> _selectExercises(List<Exercise> pool, int count, Random random) {
    if (pool.isEmpty) {
      return [];
    }

    if (pool.length <= count) {
      return pool;
    }

    // Shuffle and take first N
    final shuffled = List<Exercise>.from(pool)..shuffle(random);
    return shuffled.take(count).toList();
  }

  /// Format duration in seconds to readable string
  String formatDuration(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    if (mins > 0) {
      return '$mins min ${secs}s';
    }
    return '${secs}s';
  }
}
