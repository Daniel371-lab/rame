import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/firestore_service.dart';
import '../../habits/providers/habit_provider.dart';
import '../../goals/providers/goal_provider.dart';
import '../../diary/models/diary_entry.dart';
import '../../tasks/models/task_model.dart';

enum MoodCategory { positive, calm, melancholic, tense, exhausted }

class MoodAnalysis {
  static const Map<String, MoodCategory> moodMap = {
    'Feliz': MoodCategory.positive,
    'Amoroso': MoodCategory.positive,
    'Emocionado': MoodCategory.positive,
    'Celebrando': MoodCategory.positive,
    'Agradecido': MoodCategory.positive,
    'Seguro': MoodCategory.positive,
    'Motivado': MoodCategory.positive,
    'En calma': MoodCategory.calm,
    'Pensativo': MoodCategory.calm,
    'Neutral': MoodCategory.calm,
    'Triste': MoodCategory.melancholic,
    'Melancólico': MoodCategory.melancholic,
    'Vulnerable': MoodCategory.melancholic,
    'Ansioso': MoodCategory.tense,
    'Frustrado': MoodCategory.tense,
    'Enojado': MoodCategory.tense,
    'Abrumado': MoodCategory.tense,
    'Agotado': MoodCategory.exhausted,
    'Enfermo': MoodCategory.exhausted,
    'Sorprendido': MoodCategory.exhausted,
  };

  static const Map<MoodCategory, String> categoryEmoji = {
    MoodCategory.positive: '😊',
    MoodCategory.calm: '😌',
    MoodCategory.melancholic: '😔',
    MoodCategory.tense: '😰',
    MoodCategory.exhausted: '😴',
  };

  static const Map<MoodCategory, String> categoryLabel = {
    MoodCategory.positive: 'Positivo',
    MoodCategory.calm: 'Tranquilo',
    MoodCategory.melancholic: 'Melancólico',
    MoodCategory.tense: 'Tenso',
    MoodCategory.exhausted: 'Agotado',
  };

  static const Map<MoodCategory, List<String>> singleAdvice = {
    MoodCategory.positive: [
      'Estás brillando esta semana. Tu energía positiva es un motor poderoso — aprovechala para avanzar en lo que más importa.',
      'Qué buena racha. Cuando estás así de bien, todo fluye mejor. Seguí construyendo desde este lugar.',
      'Tu estado de ánimo esta semana habla de alguien que está bien consigo mismo. Eso no es casualidad, es trabajo tuyo.',
    ],
    MoodCategory.calm: [
      'Tu mente está en paz. Ese equilibrio es valioso, cuidalo. Es el mejor estado para tomar decisiones importantes.',
      'La calma que mostrás esta semana es una fortaleza. No todos logran estar así — valoralo.',
      'Estás en un buen punto de equilibrio. Desde la calma se construyen las mejores versiones de uno mismo.',
    ],
    MoodCategory.melancholic: [
      'Parece que estás cargando algo pesado últimamente. No tenés que resolverlo todo hoy. Date permiso de sentir y buscá tu refugio.',
      'La melancolía también dice cosas importantes. Escuchala sin quedarte atrapado en ella. Esto también pasa.',
      'Hay días así. No significan que algo esté mal en vos — significan que sos humano. Tratate con gentileza.',
    ],
    MoodCategory.tense: [
      'Tu semana estuvo cargada de tensión. El cuerpo y la mente piden una pausa. Intentá un ejercicio de respiración en Mi Espacio.',
      'Mucha presión acumulada esta semana. Recordá que no todo tiene que resolverse ya. Respirá y priorizá.',
      'La tensión sostenida agota. Si algo te está pesando demasiado, quizás es momento de soltarlo o pedirle ayuda a alguien de confianza.',
    ],
    MoodCategory.exhausted: [
      'Tu cuerpo está hablando. El descanso no es perder el tiempo — es recargarte para seguir. Priorizate.',
      'El cansancio que mostrás esta semana es una señal. Antes de seguir dando, asegurate de tener algo para dar.',
      'Estás al límite. Un paso a la vez. No necesitás hacer todo hoy — solo lo necesario y descansar.',
    ],
  };

  static const Map<String, List<String>> dualAdvice = {
    'positive_tense': [
      'Tu semana tuvo luces y sombras. Algo te está generando tensión en medio de momentos buenos. Vale la pena identificar qué es.',
      'Entre la alegría y la tensión hay una historia. ¿Qué momentos te dieron energía y cuáles te la quitaron esta semana?',
      'Días buenos y días difíciles conviviendo. Eso es la vida real. Lo importante es que notás la diferencia.',
    ],
    'positive_melancholic': [
      'Hay una mezcla de alegría y tristeza en vos últimamente. A veces las emociones coexisten — eso también es humano.',
      'Tu semana tuvo momentos hermosos y momentos difíciles. Ninguno cancela al otro — los dos son válidos.',
      'Entre la alegría y la tristeza hay matices. Quizás algo bueno te está costando más de lo que parece.',
    ],
    'calm_exhausted': [
      'Entre la calma y el cansancio hay una línea fina. Asegurate de que tu paz no sea agotamiento disfrazado.',
      'Calma y cansancio juntos. A veces el cuerpo se rinde antes que la mente. Escuchá a los dos.',
      'Tu semana fue tranquila pero pesada. Quizás necesitás un descanso real, no solo ausencia de conflicto.',
    ],
    'melancholic_tense': [
      'Estás entre la tristeza y la tensión. Este es un momento para cuidarte mucho. Tu bienestar es lo primero.',
      'Tristeza y tensión al mismo tiempo es agotador. No tenés que cargar eso solo — buscá tu espacio de refugio.',
      'Cuando la tristeza y la tensión se mezclan, el cuerpo lo siente. Date permiso de parar y respirar hondo.',
    ],
    'calm_positive': [
      'Tu semana fue mayormente positiva con momentos de mucha calma. Estás en un buen lugar.',
      'Alegría y tranquilidad juntas — esa combinación es oro. Disfrutala conscientemente.',
      'Una semana equilibrada y positiva. Eso no siempre pasa. Notalo y agradecelo.',
    ],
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
        return entries
            .where((e) => e.createdAt
                .isAfter(weekStart.subtract(const Duration(days: 1))))
            .toList();
      case 'mes':
        return entries
            .where((e) =>
                e.createdAt.year == now.year &&
                e.createdAt.month == now.month)
            .toList();
      default:
        return entries;
    }
  }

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
    final weekEntries = entries
        .where((e) => e.createdAt
            .isAfter(weekStart.subtract(const Duration(days: 1))))
        .toList();
    final completedTasks = tasks.where((t) => t.isCompleted).length;
    final pendingTasks = tasks.where((t) => !t.isCompleted).length;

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
                value:
                    '${habits.habits.isNotEmpty ? habits.habits.map((h) => h.streak).reduce((a, b) => a > b ? a : b) : 0}',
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

  Widget _buildMoodStats(List<DiaryEntry> allEntries) {
    final filtered = _filterEntries(allEntries);
    final showAdvice = _moodFilter == 'semana';

    final categoryCount = <MoodCategory, int>{};
    for (final entry in filtered) {
      final cat = MoodAnalysis.moodMap[entry.emojiLabel];
      if (cat != null) {
        categoryCount[cat] = (categoryCount[cat] ?? 0) + 1;
      }
    }

    final total = categoryCount.values.isEmpty
        ? 0
        : categoryCount.values.reduce((a, b) => a + b);

    final sortedCategories = categoryCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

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
          if (key.isNotEmpty &&
              MoodAnalysis.dualAdvice.containsKey(key)) {
            final phrases = MoodAnalysis.dualAdvice[key]!;
            final idx = _getAdviceIndex(key, phrases.length);
            advice = phrases[idx];
          }
        }
      }

      if (advice.isEmpty && topPercent >= 0.4) {
        final phrases = MoodAnalysis.singleAdvice[top.key];
        if (phrases != null) {
          final key = top.key.toString();
          final idx = _getAdviceIndex(key, phrases.length);
          advice = phrases[idx];
          adviceColor = top.key == MoodCategory.positive ||
                  top.key == MoodCategory.calm
              ? Colors.green.shade700
              : top.key == MoodCategory.tense ||
                      top.key == MoodCategory.melancholic
                  ? Colors.deepOrange.shade700
                  : AppColors.primaryDeep;
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: 'MIS EMOCIONES'),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              _FilterButton(
                label: 'Esta semana',
                isSelected: _moodFilter == 'semana',
                onTap: () => setState(() => _moodFilter = 'semana'),
              ),
              _FilterButton(
                label: 'Este mes',
                isSelected: _moodFilter == 'mes',
                onTap: () => setState(() => _moodFilter = 'mes'),
              ),
              _FilterButton(
                label: 'Todo',
                isSelected: _moodFilter == 'todo',
                onTap: () => setState(() => _moodFilter = 'todo'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        filtered.isEmpty
            ? Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Column(
                  children: [
                    Text('😊', style: TextStyle(fontSize: 32)),
                    SizedBox(height: 8),
                    Text(
                      'Sin entradas en este período',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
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
                        ...sortedCategories.map((entry) {
                          final percent =
                              total > 0 ? entry.value / total : 0.0;
                          final emoji =
                              MoodAnalysis.categoryEmoji[entry.key] ??
                                  '😊';
                          final label =
                              MoodAnalysis.categoryLabel[entry.key] ??
                                  '';
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Row(
                              children: [
                                Text(emoji,
                                    style:
                                        const TextStyle(fontSize: 20)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment
                                                .spaceBetween,
                                        children: [
                                          Text(
                                            label,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            '${(percent * 100).toInt()}%',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(6),
                                        child: LinearProgressIndicator(
                                          value: percent,
                                          minHeight: 8,
                                          backgroundColor: AppColors.border,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            _categoryColor(entry.key),
                                          ),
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
                        border: Border.all(
                            color: adviceColor.withOpacity(0.2)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            MoodAnalysis.categoryEmoji[
                                    sortedCategories.first.key] ??
                                '💬',
                            style: const TextStyle(fontSize: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              advice,
                              style: TextStyle(
                                fontSize: 13,
                                color: adviceColor,
                                height: 1.6,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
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
      case MoodCategory.positive:
        return Colors.green.shade400;
      case MoodCategory.calm:
        return Colors.blue.shade400;
      case MoodCategory.melancholic:
        return Colors.blueGrey.shade400;
      case MoodCategory.tense:
        return Colors.deepOrange.shade400;
      case MoodCategory.exhausted:
        return Colors.grey.shade400;
    }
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
          child: SizedBox(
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
        ),
      ],
    );
  }

  Widget _buildHistory(List<DiaryEntry> entries, List<TaskModel> tasks,
      HabitProvider habits) {
    final maxStreak = habits.habits.isNotEmpty
        ? habits.habits
            .map((h) => h.streak)
            .reduce((a, b) => a > b ? a : b)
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

class _FilterButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : AppColors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}