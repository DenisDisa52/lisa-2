import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/exercise.dart';
import '../models/workout_session.dart';

class HistoryService {
  static const String _historyBoxName = 'workoutHistory';

  /// Save a completed workout session to history
  Future<void> saveWorkout(WorkoutSession session) async {
    final box = Hive.box(_historyBoxName);
    final jsonData = json.encode(session.toMap());
    await box.put(session.id, jsonData);
  }

  /// Get all workout history
  Future<List<WorkoutSession>> getHistory() async {
    final box = Hive.box(_historyBoxName);
    final sessions = <WorkoutSession>[];
    
    for (final key in box.keys) {
      final data = box.get(key);
      if (data != null) {
        final map = json.decode(data);
        sessions.add(WorkoutSession.fromMap(map));
      }
    }
    
    // Sort by date descending
    sessions.sort((a, b) => b.date.compareTo(a.date));
    return sessions;
  }

  /// Get exercises done in the last N days
  Future<Set<String>> getExercisesDoneInLastDays(int days) async {
    final box = Hive.box(_historyBoxName);
    final now = DateTime.now();
    final cutoff = now.subtract(Duration(days: days));
    final exerciseIds = <String>{};

    for (final key in box.keys) {
      final data = box.get(key);
      if (data != null) {
        final map = json.decode(data);
        final sessionDate = DateTime.parse(map['date'] as String);
        
        if (sessionDate.isAfter(cutoff)) {
          final exercises = List<Map<String, dynamic>>.from(map['exercises']);
          for (final ex in exercises) {
            exerciseIds.add(ex['id'] as String);
          }
        }
      }
    }

    return exerciseIds;
  }

  /// Delete a workout from history
  Future<void> deleteWorkout(String id) async {
    final box = Hive.box(_historyBoxName);
    await box.delete(id);
  }

  /// Clear all history
  Future<void> clearHistory() async {
    final box = Hive.box(_historyBoxName);
    await box.clear();
  }

  /// Get workout count
  Future<int> getWorkoutCount() async {
    final box = Hive.box(_historyBoxName);
    return box.length;
  }
}
