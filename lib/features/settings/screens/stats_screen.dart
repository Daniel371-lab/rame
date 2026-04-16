import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/constants/app_translations.dart';
import '../../../core/services/firestore_service.dart';
import '../../habits/providers/habit_provider.dart';
import '../../goals/providers/goal_provider.dart';
import '../../diary/models/diary_entry.dart';
import '../../tasks/models/task_model.dart';

enum MoodCategory { positive, calm, melancholic, tense, exhausted }

class MoodAnalysis {
  // Las claves del moodMap deben coincidir con los emojiLabel guardados en Firestore
  // Mantenemos las claves en español porque así están guardadas las entradas existentes
  static const Map<String, MoodCategory> moodMap = {
    'Feliz': MoodCategory.positive,
    'Happy': MoodCategory.positive,
    'Amoroso': MoodCategory.positive,
    'Loving': MoodCategory.positive,
    'Emocionado': MoodCategory.positive,
    'Excited': MoodCategory.positive,
    'Animado': MoodCategory.positive,
    'Celebrando': MoodCategory.positive,
    'Celebrating': MoodCategory.positive,
    'Agradecido': MoodCategory.positive,
    'Grateful': MoodCategory.positive,
    'Grato': MoodCategory.positive,
    'Seguro': MoodCategory.positive,
    'Confident': MoodCategory.positive,
    'Confiante': MoodCategory.positive,
    'Motivado': MoodCategory.positive,
    'Motivated': MoodCategory.positive,
    'En calma': MoodCategory.calm,
    'Calm': MoodCategory.calm,
    'Calmo': MoodCategory.calm,
    'Pensativo': MoodCategory.calm,
    'Thoughtful': MoodCategory.calm,
    'Neutral': MoodCategory.calm,
    'Neutro': MoodCategory.calm,
    'Triste': MoodCategory.melancholic,
    'Sad': MoodCategory.melancholic,
    'Melancólico': MoodCategory.melancholic,
    'Melancholic': MoodCategory.melancholic,
    'Vulnerable': MoodCategory.melancholic,
    'Ansioso': MoodCategory.tense,
    'Anxious': MoodCategory.tense,
    'Frustrado': MoodCategory.tense,
    'Frustrated': MoodCategory.tense,
    'Enojado': MoodCategory.tense,
    'Angry': MoodCategory.tense,
    'Com raiva': MoodCategory.tense,
    'Abrumado': MoodCategory.tense,
    'Overwhelmed': MoodCategory.tense,
    'Sobrecarregado': MoodCategory.tense,
    'Agotado': MoodCategory.exhausted,
    'Exhausted': MoodCategory.exhausted,
    'Exausto': MoodCategory.exhausted,
    'Enfermo': MoodCategory.exhausted,
    'Sick': MoodCategory.exhausted,
    'Doente': MoodCategory.exhausted,
    'Sorprendido': MoodCategory.exhausted,
    'Surprised': MoodCategory.exhausted,
    'Surpreso': MoodCategory.exhausted,
  };

  static const Map<MoodCategory, String> categoryEmoji = {
    MoodCategory.positive: '😊',
    MoodCategory.calm: '😌',
    MoodCategory.melancholic: '😔',
    MoodCategory.tense: '😰',
    MoodCategory.exhausted: '😴',
  };

  static Map<MoodCategory, String> categoryLabel(Map<String, String> t) => {
    MoodCategory.positive: t['mood_positive']!,
    MoodCategory.calm: t['mood_calm']!,
    MoodCategory.melancholic: t['mood_melancholic']!,
    MoodCategory.tense: t['mood_tense']!,
    MoodCategory.exhausted: t['mood_exhausted']!,
  };

  static Map<MoodCategory, List<String>> singleAdvice(Map<String, String> t) => {
    MoodCategory.positive: t['advice_positive']!.split('|'),
    MoodCategory.calm: t['advice_calm']!.split('|'),
    MoodCategory.melancholic: t['advice_melancholic']!.split('|'),
    MoodCategory.tense: t['advice_tense']!.split('|'),
    MoodCategory.exhausted: t['advice_exhausted']!.split('|'),
  };

  static Map<String, List<String>> dualAdvice(Map<String, String> t) => {
    'positive_tense': t['advice_positive_tense']!.split('|'),
    'positive_melancholic': t['advice_positive_melancholic']!.split('|'),
    'calm_exhausted': t['advice_calm_exhausted']!.split('|'),
    'melancholic_tense': t['advice_melancholic_tense']!.split('|'),
    'calm_positive': t['advice_calm_positive']!.split('|'),
  };

  static String getDualKey(MoodCategory a, MoodCategory b) {
    final pairs = [
      [MoodCategory.positive, MoodCategory.tense, 'positive_tense'],
      [MoodCategory.positive, MoodCategory.melancholic, 'positive_melancholic'],
      [MoodCategory.calm, MoodCategory.exhausted, 'calm_exhausted'],
      [MoodCategory.melancholic, MoodCategory.tense, 'melancholic_tense'],
      [MoodCategory.calm, MoodCategory.positive, 'calm_positive'],
    ];
    for (final pair in pairs) {
      if ((pair[0] == a && pair[1] == b) || (pair[0] == b && pair[1] == a)) {
        return pair[2] as String;
      }
    }
    return '';
  }
}

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final _random = Random();
  final Map<String, int> _adviceIndices = {};
  String _moodFilter = 'semana';

  int _getAdviceIndex(String key, int length) {
    if (!_adviceIndices.containsKey(key)) {
      _adviceIndices[key] = _random.nextInt(length);
    }
    return _adviceIndices[key]!;
  }

  List<DiaryEntry> _filterEntries(List<DiaryEntry> entries) {
    final now = DateTime.now();
    switch (_moodFilter) {
      case 'semana':
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        return entries.where((e) => e.createdAt.isAfter(weekStart.subtract(const Duration(days: 1)))).toList();
      case 'mes':
        return entries.where((e) => e.createdAt.year == now.year && e.createdAt.month == now.month).toList();
      default:
        return entries;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = appTranslations[context.watch<LanguageProvider>().locale.languageCode] ?? appTranslations['es']!;
    final firestoreService = FirestoreService();

    return Scaffold(
      backgroundColor: AppColors.background,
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
                        _buildMoodStats(entries, t),
                        const SizedBox(height: 24),
                        _buildMoodCalendar(entries, t),
                        const SizedBox(height: 24),
                        _buildHabitStats(habits, t),
                        const SizedBox(height: 24),
                        _buildHistory(entries, tasks, habits, t),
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

  Widget _buildMoodStats(List<DiaryEntry> allEntries, Map<String, String> t) {
    final filtered = _filterEntries(allEntries);
    final showAdvice = _moodFilter == 'semana';

    final categoryCount = <MoodCategory, int>{};
    for (final entry in filtered) {
      final cat = MoodAnalysis.moodMap[entry.emojiLabel];
      if (cat != null) {
        categoryCount[cat] = (categoryCount[cat] ?? 0) + 1;
      }
    }

    final total = categoryCount.values.isEmpty ? 0 : categoryCount.values.reduce((a, b) => a + b);
    final sortedCategories = categoryCount.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final labels = MoodAnalysis.categoryLabel(t);
    final singleAdviceMap = MoodAnalysis.singleAdvice(t);
    final dualAdviceMap = MoodAnalysis.dualAdvice(t);

    String advice = '';
    Color adviceColor = AppColors.primary;

    if (showAdvice && sortedCategories.isNotEmpty && total > 0) {
      final top = sortedCategories.first;
      final topPercent = top.value / total;

      if (sortedCategories.length >= 2) {
        final second = sortedCategories[1];
        final secondPercent = second.value / total;
        final diff = topPercent - secondPercent;

        if (diff < 0.15) {
          final key = MoodAnalysis.getDualKey(top.key, second.key);
          if (key.isNotEmpty && dualAdviceMap.containsKey(key)) {
            final phrases = dualAdviceMap[key]!;
            final idx = _getAdviceIndex(key, phrases.length);
            advice = phrases[idx];
          }
        }
      }

      if (advice.isEmpty && topPercent >= 0.4) {
        final phrases = singleAdviceMap[top.key];
        if (phrases != null) {
          final key = top.key.toString();
          final idx = _getAdviceIndex(key, phrases.length);
          advice = phrases[idx];
          adviceColor = top.key == MoodCategory.positive || top.key == MoodCategory.calm
              ? Colors.green.shade700
              : top.key == MoodCategory.tense || top.key == MoodCategory.melancholic
                  ? Colors.deepOrange.shade700
                  : AppColors.primaryDeep;
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: t['my_emotions']!),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              _FilterButton(label: t['this_week']!, isSelected: _moodFilter == 'semana', onTap: () => setState(() => _moodFilter = 'semana')),
              _FilterButton(label: t['this_month']!, isSelected: _moodFilter == 'mes', onTap: () => setState(() => _moodFilter = 'mes')),
              _FilterButton(label: t['all_time']!, isSelected: _moodFilter == 'todo', onTap: () => setState(() => _moodFilter = 'todo')),
            ],
          ),
        ),
        const SizedBox(height: 12),
        filtered.isEmpty
            ? Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
                child: Column(
                  children: [
                    const Text('😊', style: TextStyle(fontSize: 32)),
                    const SizedBox(height: 8),
                    Text(t['no_entries_period']!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
                  ],
                ),
              )
            : Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...sortedCategories.map((entry) {
                          final percent = total > 0 ? entry.value / total : 0.0;
                          final emoji = MoodAnalysis.categoryEmoji[entry.key] ?? '😊';
                          final label = labels[entry.key] ?? '';
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Row(
                              children: [
                                Text(emoji, style: const TextStyle(fontSize: 20)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                                          Text('${(percent * 100).toInt()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: LinearProgressIndicator(
                                          value: percent,
                                          minHeight: 8,
                                          backgroundColor: AppColors.border,
                                          valueColor: AlwaysStoppedAnimation<Color>(_categoryColor(entry.key)),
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
                  if (advice.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: adviceColor.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: adviceColor.withOpacity(0.2)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(MoodAnalysis.categoryEmoji[sortedCategories.first.key] ?? '💬', style: const TextStyle(fontSize: 20)),
                          const SizedBox(width: 10),
                          Expanded(child: Text(advice, style: TextStyle(fontSize: 13, color: adviceColor, height: 1.6, fontStyle: FontStyle.italic))),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
      ],
    );
  }

  Color _categoryColor(MoodCategory cat) {
    switch (cat) {
      case MoodCategory.positive: return Colors.green.shade400;
      case MoodCategory.calm: return Colors.blue.shade400;
      case MoodCategory.melancholic: return Colors.blueGrey.shade400;
      case MoodCategory.tense: return Colors.deepOrange.shade400;
      case MoodCategory.exhausted: return Colors.grey.shade400;
    }
  }

  Widget _buildMoodCalendar(List<DiaryEntry> entries, Map<String, String> t) {
    final now = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
    final firstDay = DateTime(now.year, now.month, 1);

    final dayMoods = <int, String>{};
    for (final entry in entries) {
      if (entry.createdAt.year == now.year && entry.createdAt.month == now.month) {
        dayMoods[entry.createdAt.day] = entry.emoji;
      }
    }

    final weekDayLabels = t['week_days_short']!.split(',');
    final months = t['months_long']!.split(',');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: t['mood_calendar']!),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
          child: Column(
            children: [
              Text(months[now.month - 1], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryDeep)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: weekDayLabels.map((d) => Text(d, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textMuted))).toList(),
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: 4, crossAxisSpacing: 4, childAspectRatio: 1.2),
                itemCount: (firstDay.weekday - 1) + daysInMonth,
                itemBuilder: (context, index) {
                  final dayOffset = index - (firstDay.weekday - 1);
                  if (dayOffset < 0) return const SizedBox();
                  final day = dayOffset + 1;
                  final emoji = dayMoods[day];
                  final isToday = day == now.day;

                  return Container(
                    decoration: BoxDecoration(
                      color: isToday ? AppColors.primary.withOpacity(0.15) : AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: isToday ? AppColors.primary : Colors.transparent, width: 1.5),
                    ),
                    child: Center(
                      child: emoji != null
                          ? Text(emoji, style: const TextStyle(fontSize: 14))
                          : Text('$day', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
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

  Widget _buildHabitStats(HabitProvider habits, Map<String, String> t) {
    final colors = context.colors;

    if (habits.habits.isEmpty) {
      return _buildEmptySection(
        t['habits_section']!,
        '',              
        t['habits_empty_progress']!,
      );
    }

    final now = DateTime.now();
    final last7Days = List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      return DateTime(day.year, day.month, day.day);
    });

    final weekDayLabels = t['week_days_short']!.split(',');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: t['habits_last7']!),
        const SizedBox(height: 12),

        Card(
          color: colors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: colors.border, width: 1.2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              height: 140,   
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: habits.habits.length.toDouble(),
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= 7) return const SizedBox();
                          final day = last7Days[index];
                          return Text(
                            weekDayLabels[day.weekday - 1],
                            style: TextStyle(
                              fontSize: 11,
                              color: colors.textMuted,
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
                    final completed = habits.habits.where((h) => 
                      h.completedDates.any((d) => 
                        d.year == day.year && 
                        d.month == day.month && 
                        d.day == day.day
                      )
                    ).length;

                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: completed.toDouble(),
                          color: colors.primary,
                          width: 14,
                          borderRadius: BorderRadius.circular(6),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true, 
                            toY: habits.habits.length.toDouble(), 
                            color: colors.primaryLight,
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHistory(
    List<DiaryEntry> entries, 
    List<TaskModel> tasks, 
    HabitProvider habits, 
    Map<String, String> t,
  ) {
    final colors = context.colors;

    final maxStreak = habits.habits.isNotEmpty 
        ? habits.habits.map((h) => h.streak).reduce((a, b) => a > b ? a : b) 
        : 0;

    final completedTasks = tasks.where((t) => t.isCompleted).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: t['total_history']!),
        const SizedBox(height: 12),

        Card(
          color: colors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: colors.border, width: 1.2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _HistoryRow(
                  label: t['diary_entries']!,
                  value: entries.length.toString(),
                ),
                const Divider(height: 32, thickness: 1),
                _HistoryRow(
                  label: t['completed_tasks_total']!,
                  value: completedTasks.toString(),
                ),
                const Divider(height: 32, thickness: 1),
                _HistoryRow(
                  label: t['longest_streak']!,
                  value: '$maxStreak ${t['days']!}',
                ),
                const Divider(height: 32, thickness: 1),
                _HistoryRow(
                  label: t['habits_created']!,
                  value: habits.habits.length.toString(),
                ),
              ],
            ),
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
          decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 32)),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textMuted, letterSpacing: 1));
  }
}

class _HistoryRow extends StatelessWidget {
  final String label;
  final String value;

  const _HistoryRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: colors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: colors.primary,
          ),
        ),
      ],
    );
  }
}

class _FilterButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterButton({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(color: isSelected ? AppColors.primary : Colors.transparent, borderRadius: BorderRadius.circular(10)),
          child: Center(child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : AppColors.primary))),
        ),
      ),
    );
  }
}