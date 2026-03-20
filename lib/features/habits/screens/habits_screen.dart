import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import '../widgets/habit_tile.dart';
import '../screens/new_habit_screen.dart';
import '../screens/habit_detail_screen.dart';
import '../../../core/theme/app_theme.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Mis hábitos',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push<HabitModel>(
            context,
            MaterialPageRoute(builder: (_) => const NewHabitScreen()),
          );
          if (result != null && context.mounted) {
            context.read<HabitProvider>().addHabit(result);
          }
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Consumer<HabitProvider>(
        builder: (context, provider, _) {
          if (provider.habits.isEmpty) {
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
                      child: Text('💪', style: TextStyle(fontSize: 40)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Sin hábitos todavía',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tocá el botón + para crear\ntu primer hábito',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 13, color: AppColors.textMuted),
                  ),
                ],
              ),
            );
          }

          final todayHabits = provider.todayHabits;
          final otherHabits = provider.habits
              .where((h) => !h.isScheduledToday())
              .toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (todayHabits.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Hoy',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${provider.todayCompleted}/${provider.todayTotal} completados',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: todayHabits.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final habit = todayHabits[index];
                      return HabitTile(
                        habit: habit,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                HabitDetailScreen(habit: habit),
                          ),
                        ),
                        onEdit: () async {
                          final result =
                              await Navigator.push<HabitModel>(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    NewHabitScreen(habit: habit)),
                          );
                          if (result != null && context.mounted) {
                            provider.editHabit(result);
                          }
                        },
                        onDelete: () {
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(20)),
                              title: const Text('Eliminar hábito'),
                              content: const Text(
                                  '¿Estás seguro que querés eliminar este hábito?'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context),
                                  child: const Text('Cancelar',
                                      style: TextStyle(
                                          color: AppColors.textMuted)),
                                ),
                                TextButton(
                                  onPressed: () {
                                    provider.deleteHabit(habit.id);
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
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Mantené presionado para editar o eliminar',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                if (otherHabits.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const Text(
                    'Otros días',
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
                    itemCount: otherHabits.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final habit = otherHabits[index];
                      return HabitTile(
                        habit: habit,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                HabitDetailScreen(habit: habit),
                          ),
                        ),
                        onEdit: () async {
                          final result =
                              await Navigator.push<HabitModel>(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    NewHabitScreen(habit: habit)),
                          );
                          if (result != null && context.mounted) {
                            provider.editHabit(result);
                          }
                        },
                        onDelete: () {
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(20)),
                              title: const Text('Eliminar hábito'),
                              content: const Text(
                                  '¿Estás seguro que querés eliminar este hábito?'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context),
                                  child: const Text('Cancelar',
                                      style: TextStyle(
                                          color: AppColors.textMuted)),
                                ),
                                TextButton(
                                  onPressed: () {
                                    provider.deleteHabit(habit.id);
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
                      );
                    },
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}