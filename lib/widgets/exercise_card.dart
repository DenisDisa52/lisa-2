import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../utils/app_theme.dart';

class ExerciseCard extends StatelessWidget {
  final Exercise exercise;
  final int index;
  final bool showType;

  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.index,
    this.showType = true,
  });

  String get _typeLabel {
    switch (exercise.type) {
      case ExerciseType.warmup:
        return 'WARM-UP';
      case ExerciseType.main:
        return 'MAIN';
      case ExerciseType.cooldown:
        return 'COOL-DOWN';
    }
  }

  Color get _typeColor {
    switch (exercise.type) {
      case ExerciseType.warmup:
        return Colors.orange;
      case ExerciseType.main:
        return AppColors.primary;
      case ExerciseType.cooldown:
        return Colors.blue;
    }
  }

  String get _equipmentIcon {
    switch (exercise.equipment) {
      case EquipmentType.none:
        return '🏃';
      case EquipmentType.dumbbells:
        return '🏋️';
      case EquipmentType.barbell:
        return '🏋️‍♂️';
      case EquipmentType.resistanceBands:
        return '🎗️';
      case EquipmentType.pullUpBar:
        return '🤸';
      case EquipmentType.mat:
        return '🧘';
      case EquipmentType.kettlebell:
        return '⚖️';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _typeColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _typeColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (showType)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _typeColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _typeLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: _typeColor,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        exercise.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  _equipmentIcon,
                  style: const TextStyle(fontSize: 24),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              exercise.description,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildInfoChip(
                  icon: Icons.timer_outlined,
                  label: '${exercise.durationSeconds}s',
                ),
                const SizedBox(width: 8),
                _buildInfoChip(
                  icon: Icons.bolt,
                  label: 'Intensity: ${exercise.intensity}/10',
                ),
                const SizedBox(width: 8),
                _buildInfoChip(
                  icon: Icons.fitness_center,
                  label: exercise.targetMuscles,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
