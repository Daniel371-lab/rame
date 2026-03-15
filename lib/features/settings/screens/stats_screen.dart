import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/firestore_service.dart';
import '../../habits/providers/habit_provider.dart';
import '../../goals/providers/goal_provider.dart';
import '../../diary/models/diary_entry.dart';
import '../../tasks/models/task_model.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Mis estadísticas',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<List<DiaryEntry>>(
        stream: firestoreService.getDiaryEntries(),
        builder: (context, diarySnap) {
          return StreamBuilder<List<TaskModel>>(
            stream: firestoreService.getTasks(),
            builder: (context, taskSnap) {
              final entries = diarySnap.data ?? [];
              final tasks = taskSnap.data ?? [];

              return Consumer2<HabitProvider, GoalProvider>(
                builder: (context, habits, goals, _) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildThisWeek(entries, tasks, habits),
                        const SizedBox(height: 24),
                        _buildMoodStats(entries),
                        const SizedBox(height: 24),
                        _buildMoodCalendar(entries),
                        const SizedBox(height: 24),
                        _buildHabitStats(habits),
                        const SizedBox(height: 24),
                        _buildHistory(entries, tasks, habits),
                        const SizedBox(height: 24),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildThisWeek(List<DiaryEntry> entries, List<TaskModel> tasks,
      HabitProvider habits) {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEntries = entries.where((e) =>
        e.createdAt.isAfter(weekStart.subtract(const Duration(days: 1)))).toList();
    final completedTasks =
        tasks.where((t) => t.isCompleted).length;
    final pendingTasks =
        tasks.where((t) => !t.isCompleted).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: 'ESTA SEMANA'),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                emoji: '🔥',
                value: '${habits.habits.isNotEmpty ? habits.habits.map((h) => h.streak).reduce((a, b) => a > b ? a : b) : 0}',
                label: 'Racha máx.',
                color: Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                emoji: '📖',
                value: '${weekEntries.length}',
                label: 'Entradas',
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                emoji: '✅',
                value: '$completedTasks',
                label: 'Completadas',
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                emoji: '⏳',
                value: '$pendingTasks',
                label: 'Pendientes',
                color: AppColors.gold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMoodStats(List<DiaryEntry> entries) {
    if (entries.isEmpty) {
      return _buildEmptySection('MIS EMOCIONES', '😊',
          'Escribí en tu diario para ver tus emociones');
    }

    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEntries = entries
        .where((e) =>
            e.createdAt.isAfter(weekStart.subtract(const Duration(days: 1))))
        .toList();

    final moodCount = <String, int>{};
    final moodEmoji = <String, String>{};
    for (final entry in weekEntries.isEmpty ? entries : weekEntries) {
      moodCount[entry.emojiLabel] =
          (moodCount[entry.emojiLabel] ?? 0) + 1;
      moodEmoji[entry.emojiLabel] = entry.emoji;
    }

    if (moodCount.isEmpty) {
      return _buildEmptySection('MIS EMOCIONES', '😊',
          'Escribí en tu diario para ver tus emociones');
    }

    final sorted = moodCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topMood = sorted.first;
    final total = moodCount.values.reduce((a, b) => a + b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: 'MIS EMOCIONES'),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFF3E8FF), Color(0xFFFAF5FF)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Text(
                moodEmoji[topMood.key] ?? '😊',
                style: const TextStyle(fontSize: 48),
              ),
              const SizedBox(height: 8),
              Text(
                topMood.key,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDeep,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tu emoción más frecuente esta semana',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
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
              const Text(
                'Distribución de emociones',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              ...sorted.take(6).map((entry) {
                final percent = entry.value / total;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Text(
                        moodEmoji[entry.key] ?? '😊',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  '${entry.value}x',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: percent,
                                minHeight: 6,
                                backgroundColor: AppColors.border,
                                valueColor:
                                    const AlwaysStoppedAnimation<Color>(
                                        AppColors.primary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMoodCalendar(List<DiaryEntry> entries) {
    final now = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
    final firstDay = DateTime(now.year, now.month, 1);

    final dayMoods = <int, String>{};
    for (final entry in entries) {
      if (entry.createdAt.year == now.year &&
          entry.createdAt.month == now.month) {
        dayMoods[entry.createdAt.day] = entry.emoji;
      }
    }

    final moodColors = <String, Color>{
      'Feliz': Colors.yellow.shade300,
      'Muy feliz': Colors.yellow.shade400,
      'Emocionado': Colors.orange.shade300,
      'Amoroso': Colors.pink.shade200,
      'Celebrando': Colors.purple.shade200,
      'Agradecido': Colors.green.shade200,
      'En calma': Colors.blue.shade100,
      'Pensativo': Colors.blueGrey.shade200,
      'Seguro': Colors.teal.shade200,
      'Neutral': Colors.grey.shade200,
      'Melancólico': Colors.blueGrey.shade300,
      'Triste': Colors.blue.shade300,
      'Ansioso': Colors.orange.shade400,
      'Frustrado': Colors.red.shade300,
      'Enojado': Colors.red.shade400,
      'Vulnerable': Colors.purple.shade300,
      'Agotado': Colors.grey.shade400,
      'Enfermo': Colors.green.shade400,
      'Motivado': Colors.amber.shade300,
      'Abrumado': Colors.deepPurple.shade300,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: 'CALENDARIO DE HUMOR'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Text(
                _monthName(now.month),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDeep,
                ),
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
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                  childAspectRatio: 1,
                ),
                itemCount: (firstDay.weekday - 1) + daysInMonth,
                itemBuilder: (context, index) {
                  final dayOffset = index - (firstDay.weekday - 1);
                  if (dayOffset < 0) return const SizedBox();
                  final day = dayOffset + 1;
                  final emoji = dayMoods[day];
                  final isToday = day == now.day;

                  return Container(
                    decoration: BoxDecoration(
                      color: isToday
                          ? AppColors.primary.withOpacity(0.15)
                          : AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isToday
                            ? AppColors.primary
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: emoji != null
                          ? Text(emoji,
                              style: const TextStyle(fontSize: 14))
                          : Text(
                              '$day',
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textMuted,
                              ),
                            ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHabitStats(HabitProvider habits) {
    if (habits.habits.isEmpty) {
      return _buildEmptySection(
          'HÁBITOS', '💪', 'Creá hábitos para ver tu progreso');
    }

    final now = DateTime.now();
    final last7Days = List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      return DateTime(day.year, day.month, day.day);
    });

    final dayLabels = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: 'HÁBITOS — ÚLTIMOS 7 DÍAS'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 160,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: habits.habits.length.toDouble(),
                    barTouchData: BarTouchData(enabled: false),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= 7)
                              return const SizedBox();
                            final day = last7Days[index];
                            return Text(
                              dayLabels[day.weekday - 1],
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    gridData: FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    barGroups: List.generate(7, (i) {
                      final day = last7Days[i];
                      final completed = habits.habits
                          .where((h) => h.completedDates.any((d) =>
                              d.year == day.year &&
                              d.month == day.month &&
                              d.day == day.day))
                          .length;
                      return BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: completed.toDouble(),
                            color: AppColors.primary,
                            width: 20,
                            borderRadius: BorderRadius.circular(6),
                            backDrawRodData: BackgroundBarChartRodData(
                              show: true,
                              toY: habits.habits.length.toDouble(),
                              color: AppColors.primaryLight,
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

Widget _buildHistory(List<DiaryEntry> entries, List<TaskModel> tasks,
      HabitProvider habits) {
    final maxStreak = habits.habits.isNotEmpty
        ? habits.habits.map((h) => h.streak).reduce((a, b) => a > b ? a : b)
        : 0;
    final completedTasks = tasks.where((t) => t.isCompleted).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: 'HISTORIAL TOTAL'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _HistoryRow(
                emoji: '📖',
                label: 'Entradas del diario',
                value: '${entries.length}',
              ),
              const Divider(height: 20),
              _HistoryRow(
                emoji: '✅',
                label: 'Tareas completadas',
                value: '$completedTasks',
              ),
              const Divider(height: 20),
              _HistoryRow(
                emoji: '🔥',
                label: 'Racha más larga',
                value: '$maxStreak días',
              ),
              const Divider(height: 20),
              _HistoryRow(
                emoji: '💪',
                label: 'Hábitos creados',
                value: '${habits.habits.length}',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptySection(String title, String emoji, String message) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: title),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 32)),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _monthName(int month) {
    const months = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    return months[month - 1];
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: AppColors.textMuted,
        letterSpacing: 1,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String emoji;
  final String value;
  final String label;
  final Color color;

  const _StatCard({
    required this.emoji,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;

  const _HistoryRow({
    required this.emoji,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}