import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/goal_model.dart';
import '../providers/goal_provider.dart';
import '../screens/new_goal_screen.dart';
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
                      const SizedBox(height: 8),
                      const Center(
                        child: Text(
                          'Mantené presionado para editar o eliminar',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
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

class _GoalCard extends StatefulWidget {
  final GoalModel goal;

  const _GoalCard({required this.goal});

  @override
  State<_GoalCard> createState() => _GoalCardState();
}

class _GoalCardState extends State<_GoalCard> {
  bool _expanded = false;

  String _formatDate(DateTime date) {
    final months = [
      'ene', 'feb', 'mar', 'abr', 'may', 'jun',
      'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  int _daysLeft(DateTime deadline) {
    final now = DateTime.now();
    return deadline
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
  }

  void _showOptions(BuildContext context, GoalProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.edit_outlined,
                  color: AppColors.primary),
              title: const Text('Editar meta'),
              onTap: () async {
                Navigator.pop(context);
                final result = await Navigator.push<GoalModel>(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        NewGoalScreen(goal: widget.goal),
                  ),
                );
                if (result != null && context.mounted) {
                  provider.editGoal(result);
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_outline,
                  color: Colors.red.shade400),
              title: Text('Eliminar meta',
                  style: TextStyle(color: Colors.red.shade400)),
              onTap: () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    title: const Text('Eliminar meta'),
                    content: const Text(
                        '¿Estás seguro que querés eliminar esta meta?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancelar',
                            style: TextStyle(
                                color: AppColors.textMuted)),
                      ),
                      TextButton(
                        onPressed: () {
                          provider.deleteGoal(widget.goal.id);
                          Navigator.pop(context);
                        },
                        child: Text('Eliminar',
                            style: TextStyle(
                                color: Colors.red.shade400)),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<GoalProvider>();
    final goal = widget.goal;
    final progress = goal.progress;
    final daysLeft =
        goal.deadline != null ? _daysLeft(goal.deadline!) : null;

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      onLongPress: () => _showOptions(context, provider),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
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
                Text(goal.emoji,
                    style: const TextStyle(fontSize: 28)),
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
                      provider.editGoal(
                        goal.copyWith(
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
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: _expanded ? 0.25 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppColors.textMuted,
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
                    goal.isCompleted
                        ? AppColors.gold
                        : AppColors.primary,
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
            if (_expanded) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              if (goal.description != null &&
                  goal.description!.isNotEmpty) ...[
                Text(
                  goal.description!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (goal.steps.isNotEmpty) ...[
                ...goal.steps.map((step) {
                  return GestureDetector(
                    onTap: () =>
                        provider.toggleStep(goal.id, step.id),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: step.isCompleted
                                  ? AppColors.gold
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: step.isCompleted
                                    ? AppColors.gold
                                    : AppColors.border,
                                width: 2,
                              ),
                            ),
                            child: step.isCompleted
                                ? const Icon(Icons.check,
                                    color: Colors.white, size: 12)
                                : null,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              step.title,
                              style: TextStyle(
                                fontSize: 13,
                                color: step.isCompleted
                                    ? AppColors.textMuted
                                    : AppColors.textPrimary,
                                decoration: step.isCompleted
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ] else ...[
                const Text(
                  'Sin pasos definidos',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}