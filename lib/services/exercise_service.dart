import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';
import '../models/exercise.dart';

class ExerciseService {
  static const String _baseUrl = 'http://localhost:8000/api';
  static const String _exercisesBoxName = 'exercises';

  /// Fetch exercises from backend and cache them locally.
  /// If offline, silently fall back to local cache.
  Future<List<Exercise>> fetchAndCacheExercises() async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/exercises'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final exercises = data.map((e) => Exercise.fromJson(e)).toList();
        
        // Cache to Hive
        await _cacheExercises(exercises);
        return exercises;
      } else {
        // Backend returned error, use local cache
        return await _getCachedExercises();
      }
    } catch (e) {
      // Network error or timeout, use local cache
      return await _getCachedExercises();
    }
  }

  /// Get exercises from local cache only
  Future<List<Exercise>> getCachedExercises() async {
    return await _getCachedExercises();
  }

  Future<List<Exercise>> _getCachedExercises() async {
    final box = Hive.box(_exercisesBoxName);
    final cachedData = box.get('exercise_list', defaultValue: '[]');
    final List<dynamic> data = json.decode(cachedData);
    return data.map((e) => Exercise.fromJson(e)).toList();
  }

  Future<void> _cacheExercises(List<Exercise> exercises) async {
    final box = Hive.box(_exercisesBoxName);
    final jsonData = json.encode(exercises.map((e) => e.toJson()).toList());
    await box.put('exercise_list', jsonData);
  }

  /// Check if we have any cached exercises
  Future<bool> hasCachedExercises() async {
    final box = Hive.box(_exercisesBoxName);
    return box.containsKey('exercise_list');
  }

  /// Clear the exercise cache
  Future<void> clearCache() async {
    final box = Hive.box(_exercisesBoxName);
    await box.clear();
  }
}
