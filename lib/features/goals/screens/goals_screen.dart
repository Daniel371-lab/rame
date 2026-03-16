import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/goal_model.dart';
import '../providers/goal_provider.dart';
import '../screens/new_goal_screen.dart';
import '../screens/goal_detail_screen.dart';
import '../../../core/theme/app_theme.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GoalProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              final result = await Navigator.push<GoalModel>(
                context,
                MaterialPageRoute(builder: (_) => const NewGoalScreen()),
              );
              if (result != null && context.mounted) {
                provider.addGoal(result);
              }
            },
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.add, color: Colors.white),
          ),
          body: provider.goals.isEmpty
              ? _buildEmpty(context, provider)
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (provider.activeGoals.isNotEmpty) ...[
                        const Text(
                          'En progreso',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: provider.activeGoals.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final goal = provider.activeGoals[index];
                            return _GoalCard(goal: goal);
                          },
                        ),
                      ],
                      if (provider.completedGoals.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        const Text(
                          'Completadas 🏆',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: provider.completedGoals.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final goal = provider.completedGoals[index];
                            return _GoalCard(goal: goal);
                          },
                        ),
                      ],
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildEmpty(BuildContext context, GoalProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Center(
              child: Text('🎯', style: TextStyle(fontSize: 40)),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Sin metas todavía',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryDeep,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tocá el botón + para crear\ntu primera meta',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final GoalModel goal;

  const _GoalCard({required this.goal});

  String _formatDate(DateTime date) {
    final months = [
      'ene', 'feb', 'mar', 'abr', 'may', 'jun',
      'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  int _daysLeft(DateTime deadline) {
    final now = DateTime.now();
    return deadline.difference(DateTime(now.year, now.month, now.day)).inDays;
  }

  @override
  Widget build(BuildContext context) {
    final progress = goal.progress;
    final daysLeft =
        goal.deadline != null ? _daysLeft(goal.deadline!) : null;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => GoalDetailScreen(goal: goal),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: goal.isCompleted
              ? const Color(0xFFFFFDE7)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: goal.isCompleted
                ? AppColors.gold.withOpacity(0.3)
                : AppColors.border,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(goal.emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                          decoration: goal.isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      if (goal.deadline != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          daysLeft! > 0
                              ? '${_formatDate(goal.deadline!)} · $daysLeft días'
                              : daysLeft == 0
                                  ? '¡Hoy es el día!'
                                  : 'Venció hace ${daysLeft.abs()} días',
                          style: TextStyle(
                            fontSize: 11,
                            color: daysLeft < 0
                                ? Colors.red.shade400
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (goal.steps.isNotEmpty)
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: goal.isCompleted
                          ? AppColors.gold
                          : AppColors.primary,
                    ),
                  ),
                if (goal.steps.isEmpty)
                  GestureDetector(
                    onTap: () {
                      context.read<GoalProvider>().editGoal(
                            goal.copyWith(
                              steps: goal.isCompleted ? [] : [],
                              isCompleted: !goal.isCompleted,
                            ),
                          );
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: goal.isCompleted
                            ? AppColors.gold
                            : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: goal.isCompleted
                              ? AppColors.gold
                              : AppColors.border,
                          width: 2,
                        ),
                      ),
                      child: goal.isCompleted
                          ? const Icon(Icons.check,
                              color: Colors.white, size: 16)
                          : null,
                    ),
                  ),
              ],
            ),
            if (goal.steps.isNotEmpty) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    goal.isCompleted ? AppColors.gold : AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${goal.steps.where((s) => s.isCompleted).length} de ${goal.steps.length} pasos',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}