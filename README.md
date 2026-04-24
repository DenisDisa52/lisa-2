# Trainix - Smart Fitness Training App

A native mobile application that generates personalized workouts offline-first.

## Features

### Offline-First Architecture
- Fetches exercise catalog from backend on startup
- Caches exercises locally using Hive
- Falls back to local cache when offline
- All workout generation happens on-device

### Workout Generator
- **Goal Selection**: Weight Loss, Muscle Building, or Toning
- **Level**: Beginner, Intermediate, Advanced
- **Duration**: 10-60 minutes
- **Equipment**: None, Dumbbells, Barbell, Resistance Bands, Pull-up Bar, Mat, Kettlebell
- **Energy State**: Energetic or Tired (filters out high-intensity exercises when tired)

### Smart Filtering
- Excludes exercises done in the last 3 days
- Filters high-load exercises when user is tired
- Adjusts exercise selection based on fitness level

### Active Workout Screen
- Functional timer/stopwatch at the top
- Exercise cards with details (duration, intensity, target muscles)
- Finish workout button with completion tracking

### History
- View all completed workouts
- Delete workout history
- See workout details in expandable bottom sheet

## Tech Stack

- **Flutter** (latest stable)
- **State Management**: Provider
- **Local Storage**: Hive
- **HTTP Client**: http package
- **UI**: Material 3 with custom dark theme (green/black color scheme)

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   ├── exercise.dart         # Exercise model
│   └── workout_session.dart  # Workout session model
├── providers/
│   └── app_provider.dart     # Main state management
├── screens/
│   ├── home_screen.dart      # Main screen with navigation
│   ├── generator_screen.dart # Workout generator UI
│   └── history_screen.dart   # Workout history UI
├── services/
│   ├── exercise_service.dart # Backend sync & caching
│   ├── history_service.dart  # History persistence
│   └── workout_generator.dart # Workout generation logic
├── utils/
│   └── app_theme.dart        # Theme & colors
└── widgets/
    ├── exercise_card.dart    # Exercise display card
    └── workout_timer.dart    # Timer widget
```

## Backend API

The app expects a FastAPI backend running at `http://localhost:8000` with:

### GET /api/exercises
Returns a list of exercises:
```json
[
  {
    "id": "ex_001",
    "name": "Jumping Jacks",
    "description": "Classic cardio warm-up exercise",
    "type": "warmup",
    "duration_seconds": 60,
    "equipment": "none",
    "target_muscles": "Full Body",
    "intensity": 4
  }
]
```

Exercise types: `warmup`, `main`, `cooldown`
Equipment: `none`, `dumbbells`, `barbell`, `resistance_bands`, `pull_up_bar`, `mat`, `kettlebell`

## Getting Started

1. Ensure Flutter SDK is installed
2. Run `flutter pub get` to install dependencies
3. Start your FastAPI backend at `http://localhost:8000`
4. Run `flutter run` to start the app

## Running Without Backend

The app works offline! If no backend is available:
1. First run with backend to populate cache
2. Subsequent runs work completely offline
3. Or manually add sample exercises to Hive cache

## License

University Project - Educational Use
