import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import '../screens/new_habit_screen.dart';
import '../../../core/theme/app_theme.dart';

class HabitDetailScreen extends StatelessWidget {
  final HabitModel habit;

  const HabitDetailScreen({super.key, required this.habit});

  String _getLevelName(int streak) {
    if (streak < 8) return 'Novato';
    if (streak < 22) return 'Aprendiz';
    if (streak < 67) return 'Constante';
    return 'Maestro';
  }

  String _getLevelEmoji(int streak) {
    if (streak < 8) return '🌱';
    if (streak < 22) return '🌿';
    if (streak < 67) return '💪';
    return '🏆';
  }

  double _getLevelProgress(int streak) {
    if (streak < 8) return streak / 8;
    if (streak < 22) return (streak - 8) / 14;
    if (streak < 67) return (streak - 22) / 45;
    return 1.0;
  }

  String _getNextLevel(int streak) {
    if (streak < 8) return 'Aprendiz en ${8 - streak} días';
    if (streak < 22) return 'Constante en ${22 - streak} días';
    if (streak < 67) return 'Maestro en ${67 - streak} días';
    return '¡Nivel máximo!';
  }

  Color _getLevelColor(int streak) {
    if (streak < 8) return Colors.green.shade400;
    if (streak < 22) return Colors.teal.shade400;
    if (streak < 67) return AppColors.primary;
    return AppColors.gold;
  }

  int _getCompletionPercent(HabitModel habit) {
    final now = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
    final completedThisMonth = habit.completedDates.where((d) =>
        d.year == now.year && d.month == now.month).length;
    final scheduledDays = List.generate(daysInMonth, (i) {
      final day = DateTime(now.year, now.month, i + 1);
      if (day.isAfter(now)) return false;
      return habit.weekDays.contains(day.weekday);
    }).where((v) => v).length;
    if (scheduledDays == 0) return 0;
    return ((completedThisMonth / scheduledDays) * 100).clamp(0, 100).toInt();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, provider, _) {
        final current = provider.habits.firstWhere(
          (h) => h.id == habit.id,
          orElse: () => habit,
        );
        final streak = current.streak;
        final levelColor = _getLevelColor(streak);
        final completionPercent = _getCompletionPercent(current);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Mi hábito',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.white),
                onPressed: () async {
                  final result = await Navigator.push<HabitModel>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NewHabitScreen(habit: current),
                    ),
                  );
                  if (result != null && context.mounted) {
                    provider.editHabit(result);
                  }
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF3E8FF), Color(0xFFFAF5FF)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Text(current.emoji,
                          style: const TextStyle(fontSize: 48)),
                      const SizedBox(height: 8),
                      Text(
                        current.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatItem(
                            value: '$streak',
                            label: 'Racha actual',
                            emoji: '🔥',
                          ),
                          _StatItem(
                            value: '$completionPercent%',
                            label: 'Este mes',
                            emoji: '📅',
                          ),
                          _StatItem(
                            value:
                                '${current.completedDates.length}',
                            label: 'Total días',
                            emoji: '✅',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            _getLevelEmoji(streak),
                            style: const TextStyle(fontSize: 24),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _getLevelName(streak),
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: levelColor,
                                      ),
                                    ),
                                    Text(
                                      _getNextLevel(streak),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: _getLevelProgress(streak),
                                    minHeight: 8,
                                    backgroundColor: AppColors.border,
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(
                                            levelColor),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _HabitCalendar(habit: current),
                const SizedBox(height: 16),
                if (current.reminderLabel != null)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.alarm_outlined,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 10),
                        Text(
                          'Recordatorio a las ${current.reminderLabel}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final String emoji;

  const _StatItem({
    required this.value,
    required this.label,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryDeep,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _HabitCalendar extends StatelessWidget {
  final HabitModel habit;

  const _HabitCalendar({required this.habit});

  String _monthName(int month) {
    const months = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
    final firstDay = DateTime(now.year, now.month, 1);

    final completedDays = habit.completedDates
        .where((d) => d.year == now.year && d.month == now.month)
        .map((d) => d.day)
        .toSet();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Calendario del mes',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                _monthName(now.month),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['L', 'M', 'X', 'J', 'V', 'S', 'D']
                .map((d) => Text(
                      d,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textMuted,
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 1,
            ),
            itemCount: (firstDay.weekday - 1) + daysInMonth,
            itemBuilder: (context, index) {
              final dayOffset = index - (firstDay.weekday - 1);
              if (dayOffset < 0) return const SizedBox();
              final day = dayOffset + 1;
              final date = DateTime(now.year, now.month, day);
              final isScheduled =
                  habit.weekDays.contains(date.weekday);
              final isCompleted = completedDays.contains(day);
              final isFuture = date.isAfter(now);
              final isToday = day == now.day;
              final createdAtClean = DateTime(
                habit.createdAt.year,
                habit.createdAt.month,
                habit.createdAt.day,
              );
              final isBeforeCreation = date.isBefore(createdAtClean);
              final isFailed = isScheduled &&
                  !isCompleted &&
                  !isFuture &&
                  !isToday &&
                  !isBeforeCreation;

              Color bgColor = AppColors.primaryLight;
              Color textColor = AppColors.textMuted;
              Widget? child;

              if (!isScheduled || isBeforeCreation) {
                bgColor = Colors.transparent;
                textColor = AppColors.textMuted.withOpacity(0.3);
              } else if (isCompleted) {
                bgColor = AppColors.primary;
                textColor = Colors.white;
                child = const Icon(Icons.check,
                    color: Colors.white, size: 12);
              } else if (isFailed) {
                bgColor = Colors.red.shade100;
                textColor = Colors.red.shade400;
                child = const Icon(Icons.close,
                    color: Colors.red, size: 12);
              } else if (isToday) {
                bgColor = AppColors.gold.withOpacity(0.2);
                textColor = AppColors.gold;
              }

              return Container(
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                  border: isToday
                      ? Border.all(color: AppColors.gold, width: 2)
                      : null,
                ),
                child: Center(
                  child: child ??
                      Text(
                        '$day',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Legend(color: AppColors.primary, label: 'Completado'),
              const SizedBox(width: 16),
              _Legend(color: Colors.red.shade300, label: 'Fallado'),
              const SizedBox(width: 16),
              _Legend(color: AppColors.gold, label: 'Hoy'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;

  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}