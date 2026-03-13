import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'breathing_exercise_screen.dart';

class CalmScreen extends StatelessWidget {
  const CalmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                'C A L M A R   L A   M E N T E',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                  color: AppColors.gold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Elegí un ejercicio de respiración',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 40),
            _ExerciseCard(
              title: 'Respiración cuadrada',
              subtitle: '4 · 4 · 4 · 4',
              description: 'Inhalar · Retener · Exhalar · Retener',
              icon: '⬜',
              exercise: BreathingExercise.square,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const BreathingExerciseScreen(
                    exercise: BreathingExercise.square,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _ExerciseCard(
              title: 'Respiración 4-7-8',
              subtitle: '4 · 7 · 8',
              description: 'Inhalar · Retener · Exhalar',
              icon: '⭕',
              exercise: BreathingExercise.circle,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const BreathingExerciseScreen(
                    exercise: BreathingExercise.circle,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _ExerciseCard(
              title: 'Respiración simple',
              subtitle: '5 · 5',
              description: 'Inhalar · Exhalar',
              icon: '▬',
              exercise: BreathingExercise.simple,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const BreathingExerciseScreen(
                    exercise: BreathingExercise.simple,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String description;
  final String icon;
  final BreathingExercise exercise;
  final VoidCallback onTap;

  const _ExerciseCard({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.exercise,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(icon, style: const TextStyle(fontSize: 26)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 16, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}