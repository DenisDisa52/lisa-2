import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/exercise.dart';
import '../models/workout_session.dart';
import '../services/exercise_service.dart';
import '../services/history_service.dart';
import '../services/workout_generator.dart';

class AppProvider with ChangeNotifier {
  final ExerciseService _exerciseService = ExerciseService();
  final HistoryService _historyService = HistoryService();
  late WorkoutGenerator _workoutGenerator;

  // State
  List<Exercise> _exercises = [];
  List<WorkoutSession> _history = [];
  List<Exercise> _currentWorkout = [];
  bool _isLoading = false;
  bool _isSyncing = false;
  String? _error;

  // User preferences for workout generation
  FitnessGoal _goal = FitnessGoal.tone;
  FitnessLevel _level = FitnessLevel.beginner;
  int _durationMinutes = 20;
  EquipmentType _equipment = EquipmentType.none;
  EnergyState _state = EnergyState.energetic;

  // Timer state for active workout
  Duration _elapsedTime = Duration.zero;
  bool _isTimerRunning = false;

  AppProvider() {
    _workoutGenerator = WorkoutGenerator(_historyService);
  }

  // Getters
  List<Exercise> get exercises => _exercises;
  List<WorkoutSession> get history => _history;
  List<Exercise> get currentWorkout => _currentWorkout;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  String? get error => _error;
  
  FitnessGoal get goal => _goal;
  FitnessLevel get level => _level;
  int get durationMinutes => _durationMinutes;
  EquipmentType get equipment => _equipment;
  EnergyState get state => _state;
  
  Duration get elapsedTime => _elapsedTime;
  bool get isTimerRunning => _isTimerRunning;

  /// Initialize the app - load cached data and sync with backend
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Sync with backend (will fall back to cache if offline)
      await syncExercises();
      
      // Load history
      await loadHistory();
      
      _error = null;
    } catch (e) {
      _error = 'Failed to initialize: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Sync exercises with backend
  Future<void> syncExercises() async {
    _isSyncing = true;
    notifyListeners();

    try {
      _exercises = await _exerciseService.fetchAndCacheExercises();
      _error = null;
    } catch (e) {
      _error = 'Sync failed, using cached data';
      // Try to load from cache
      _exercises = await _exerciseService.getCachedExercises();
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  /// Load workout history from local storage
  Future<void> loadHistory() async {
    _history = await _historyService.getHistory();
    notifyListeners();
  }

  /// Generate a new workout based on current preferences
  Future<void> generateWorkout() async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentWorkout = await _workoutGenerator.generateWorkout(
        goal: _goal,
        level: _level,
        durationMinutes: _durationMinutes,
        equipment: _equipment,
        state: _state,
      );
      
      if (_currentWorkout.isEmpty) {
        _error = 'Not enough exercises available. Try adjusting your preferences.';
      } else {
        _error = null;
      }
    } catch (e) {
      _error = 'Failed to generate workout: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Save completed workout to history
  Future<void> finishWorkout(bool completed) async {
    if (_currentWorkout.isEmpty) return;

    final session = WorkoutSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      exercises: _currentWorkout,
      goal: _goal,
      level: _level,
      durationMinutes: _durationMinutes,
      equipment: _equipment,
      state: _state,
      totalDurationSeconds: _elapsedTime.inSeconds,
      completed: completed,
    );

    await _historyService.saveWorkout(session);
    await loadHistory();
    
    // Reset current workout and timer
    _currentWorkout = [];
    _elapsedTime = Duration.zero;
    _isTimerRunning = false;
    
    notifyListeners();
  }

  /// Clear current workout
  void clearCurrentWorkout() {
    _currentWorkout = [];
    _elapsedTime = Duration.zero;
    _isTimerRunning = false;
    notifyListeners();
  }

  // User preference setters
  void setGoal(FitnessGoal goal) {
    _goal = goal;
    notifyListeners();
  }

  void setLevel(FitnessLevel level) {
    _level = level;
    notifyListeners();
  }

  void setDuration(int minutes) {
    _durationMinutes = minutes.clamp(10, 60);
    notifyListeners();
  }

  void setEquipment(EquipmentType equipment) {
    _equipment = equipment;
    notifyListeners();
  }

  void setState(EnergyState state) {
    _state = state;
    notifyListeners();
  }

  // Timer controls
  void startTimer() {
    _isTimerRunning = true;
    notifyListeners();
  }

  void pauseTimer() {
    _isTimerRunning = false;
    notifyListeners();
  }

  void resetTimer() {
    _elapsedTime = Duration.zero;
    _isTimerRunning = false;
    notifyListeners();
  }

  void updateElapsedTime(Duration duration) {
    _elapsedTime = duration;
    notifyListeners();
  }

  /// Delete a workout from history
  Future<void> deleteFromHistory(String id) async {
    await _historyService.deleteWorkout(id);
    await loadHistory();
  }
}
