import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/exercise.dart';
import '../../utils/app_theme.dart';
import '../../widgets/workout_timer.dart';
import '../../widgets/exercise_card.dart';
import '../history_screen.dart';

class GeneratorScreen extends StatefulWidget {
  const GeneratorScreen({super.key});

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        if (provider.currentWorkout.isNotEmpty) {
          // Show active workout
          return _buildActiveWorkoutView(provider);
        }
        
        // Show generator form
        return _buildGeneratorForm(provider);
      },
    );
  }

  Widget _buildGeneratorForm(AppProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text(
            'Create Your Workout',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Customize your personalized training session',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 32),
          
          // Goal Selection
          _buildSectionTitle('Goal'),
          const SizedBox(height: 12),
          _buildSegmentedButton<FitnessGoal>(
            value: provider.goal,
            options: const [
              (FitnessGoal.weightLoss, 'Weight Loss', Icons.local_fire_department),
              (FitnessGoal.muscle, 'Muscle', Icons.fitness_center),
              (FitnessGoal.tone, 'Tone', Icons.self_improvement),
            ],
            onChanged: (value) => provider.setGoal(value!),
          ),
          const SizedBox(height: 24),

          // Level Selection
          _buildSectionTitle('Level'),
          const SizedBox(height: 12),
          _buildSegmentedButton<FitnessLevel>(
            value: provider.level,
            options: const [
              (FitnessLevel.beginner, 'Beginner', Icons.star_outline),
              (FitnessLevel.intermediate, 'Intermediate', Icons.star),
              (FitnessLevel.advanced, 'Advanced', Icons.star_rate),
            ],
            onChanged: (value) => provider.setLevel(value!),
          ),
          const SizedBox(height: 24),

          // Duration Slider
          _buildSectionTitle('Duration: ${provider.durationMinutes} min'),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Slider(
                    value: provider.durationMinutes.toDouble(),
                    min: 10,
                    max: 60,
                    divisions: 10,
                    activeColor: AppColors.primary,
                    onChanged: (value) => provider.setDuration(value.round()),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: ['10m', '20m', '30m', '40m', '50m', '60m']
                        .map((t) => Text(t, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Equipment Selection
          _buildSectionTitle('Equipment'),
          const SizedBox(height: 12),
          _buildEquipmentSelector(provider),
          const SizedBox(height: 24),

          // Energy State
          _buildSectionTitle('How are you feeling?'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildEnergyCard(
                  'Energetic',
                  '⚡',
                  EnergyState.energetic,
                  provider.state == EnergyState.energetic,
                  () => provider.setState(EnergyState.energetic),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildEnergyCard(
                  'Tired',
                  '😴',
                  EnergyState.tired,
                  provider.state == EnergyState.tired,
                  () => provider.setState(EnergyState.tired),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Generate Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: provider.isLoading ? null : () => provider.generateWorkout(),
              child: provider.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('GENERATE WORKOUT'),
            ),
          ),
          const SizedBox(height: 32),

          // Error message
          if (provider.error != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.error),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: AppColors.error),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      provider.error!,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActiveWorkoutView(AppProvider provider) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: WorkoutTimer(),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            itemCount: provider.currentWorkout.length,
            itemBuilder: (context, index) {
              return ExerciseCard(
                exercise: provider.currentWorkout[index],
                index: index,
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          backgroundColor: AppColors.surface,
                          title: const Text('Cancel Workout?'),
                          content: const Text('Your progress will not be saved.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Continue'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                provider.clearCurrentWorkout();
                                Navigator.pop(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.error,
                              ),
                              child: const Text('Cancel'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.close),
                    label: const Text('Cancel'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () => _showFinishDialog(context, provider),
                    icon: const Icon(Icons.check_circle),
                    label: const Text('FINISH WORKOUT'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showFinishDialog(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.celebration, color: AppColors.primary, size: 32),
            const SizedBox(width: 12),
            const Text('Great Job!'),
          ],
        ),
        content: const Text('Congratulations on completing your workout!'),
        actions: [
          TextButton(
            onPressed: () {
              provider.finishWorkout(false);
              Navigator.pop(context);
            },
            child: const Text('Partial'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.finishWorkout(true);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Workout saved to history!'),
                  backgroundColor: AppColors.primary,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Complete'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildSegmentedButton<T>({
    required T value,
    required List<(T, String, IconData)> options,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: options.map((opt) {
          final isSelected = opt.$1 == value;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(opt.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Icon(
                      opt.$3,
                      color: isSelected ? Colors.black : AppColors.textSecondary,
                      size: 20,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      opt.$2,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.black : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEquipmentSelector(AppProvider provider) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildEquipmentChip('None', EquipmentType.none, provider),
        _buildEquipmentChip('Dumbbells', EquipmentType.dumbbells, provider),
        _buildEquipmentChip('Barbell', EquipmentType.barbell, provider),
        _buildEquipmentChip('Bands', EquipmentType.resistanceBands, provider),
        _buildEquipmentChip('Pull-up Bar', EquipmentType.pullUpBar, provider),
        _buildEquipmentChip('Mat', EquipmentType.mat, provider),
        _buildEquipmentChip('Kettlebell', EquipmentType.kettlebell, provider),
      ],
    );
  }

  Widget _buildEquipmentChip(
    String label,
    EquipmentType type,
    AppProvider provider,
  ) {
    final isSelected = provider.equipment == type;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => provider.setEquipment(type),
      selectedColor: AppColors.primary.withOpacity(0.3),
      checkmarkColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
      ),
    );
  }

  Widget _buildEnergyCard(
    String title,
    String emoji,
    EnergyState state,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.2) : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 40)),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
