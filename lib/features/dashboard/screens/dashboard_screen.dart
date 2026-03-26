import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/dashboard_provider.dart';
import '../../habits/providers/habit_provider.dart';
import '../../habits/models/habit_model.dart';
import '../../habits/widgets/habit_tile.dart';
import '../../habits/screens/new_habit_screen.dart';
import '../../habits/screens/habits_screen.dart';
import '../../habits/screens/habit_detail_screen.dart';
import '../../tasks/models/task_model.dart';
import '../../tasks/models/reminder_model.dart';
import '../widgets/welcome_card.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/firestore_service.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback? onGoToDiary;
  final VoidCallback? onGoToTasks;
  final VoidCallback? onGoToGoals;

  const DashboardScreen({
    super.key,
    this.onGoToDiary,
    this.onGoToTasks,
    this.onGoToGoals,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final PageController _carouselController = PageController(
    viewportFraction: 0.88,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().init();
    });
  }

  @override
  void dispose() {
    _carouselController.dispose();
    super.dispose();
  }

  void _openNewHabit(BuildContext context) async {
    final result = await Navigator.push<HabitModel>(
      context,
      MaterialPageRoute(builder: (_) => const NewHabitScreen()),
    );
    if (result != null && context.mounted) {
      context.read<HabitProvider>().addHabit(result);
    }
  }

  void _openEditHabit(BuildContext context, HabitModel habit) async {
    final result = await Navigator.push<HabitModel>(
      context,
      MaterialPageRoute(builder: (_) => NewHabitScreen(habit: habit)),
    );
    if (result != null && context.mounted) {
      context.read<HabitProvider>().editHabit(result);
    }
  }

  void _deleteHabit(BuildContext context, String habitId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Eliminar hábito'),
        content: const Text(
            '¿Estás seguro que querés eliminar este hábito?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              context.read<HabitProvider>().deleteHabit(habitId);
              Navigator.pop(context);
            },
            child: Text('Eliminar',
                style: TextStyle(color: Colors.red.shade400)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<DashboardProvider, HabitProvider>(
      builder: (context, dashboard, habits, _) {
        return StreamBuilder<List<ReminderModel>>(
          stream: FirestoreService().getUpcomingReminders(),
          builder: (context, reminderSnap) {
            final upcomingReminders = reminderSnap.data ?? [];
            final user = FirebaseAuth.instance.currentUser;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WelcomeCard(
                    userName: user?.displayName ?? 'Usuario',
                    quote: dashboard.quote,
                  ),
                  if (upcomingReminders.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildUpcomingReminder(upcomingReminders),
                  ],
                  const SizedBox(height: 24),
                  const Text(
                    'MI ESPACIO',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textMuted,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 140,
                    child: PageView(
                      controller: _carouselController,
                      children: [
                        _CarouselCard(
                          title: 'DIARIO',
                          subtitle: 'Escribí cómo te sentís',
                          image: 'assets/images/diary.jpg',
                          onTap: () => widget.onGoToDiary?.call(),
                        ),
                        _CarouselCard(
                          title: 'TAREAS',
                          subtitle: 'Organizá tu día',
                          image: 'assets/images/task.jpg',
                          onTap: () => widget.onGoToTasks?.call(),
                        ),
                        _CarouselCard(
                          title: 'METAS',
                          subtitle: 'Avanzá hacia tus sueños',
                          image: 'assets/images/notes.jpg',
                          onTap: () => widget.onGoToGoals?.call(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Mis hábitos de hoy',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (habits.todayTotal > 0)
                            Text(
                              '${habits.todayCompleted} de ${habits.todayTotal} completados',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => _openNewHabit(context),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add,
                              color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  habits.todayHabits.isEmpty
                      ? _buildEmptyHabits(context)
                      : Column(
                          children: [
                            ListView.separated(
                              shrinkWrap: true,
                              physics:
                                  const NeverScrollableScrollPhysics(),
                              itemCount:
                                  habits.todayHabits.length > 3
                                      ? 3
                                      : habits.todayHabits.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final sorted = habits.todayHabits
                                  ..sort((a, b) =>
                                      b.streak.compareTo(a.streak));
                                final habit = sorted[index];
                                return HabitTile(
                                  habit: habit,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => HabitDetailScreen(
                                          habit: habit),
                                    ),
                                  ),
                                  onEdit: () =>
                                      _openEditHabit(context, habit),
                                  onDelete: () =>
                                      _deleteHabit(context, habit.id),
                                );
                              },
                            ),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const HabitsScreen()),
                              ),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius:
                                      BorderRadius.circular(14),
                                  border: Border.all(
                                      color: AppColors.border),
                                ),
                                child: Text(
                                  habits.todayHabits.length > 3
                                      ? 'Ver todos (${habits.todayHabits.length}) →'
                                      : 'Ver mis hábitos →',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Mantené presionado para editar o eliminar',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tareas prioritarias',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => widget.onGoToTasks?.call(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Ver todas →',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  dashboard.topTasks.isEmpty
                      ? _buildEmptyTasks()
                      : ListView.separated(
                          shrinkWrap: true,
                          physics:
                              const NeverScrollableScrollPhysics(),
                          itemCount: dashboard.topTasks.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final task = dashboard.topTasks[index];
                            return _DashboardTaskCard(task: task);
                          },
                        ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildUpcomingReminder(List<ReminderModel> reminders) {
    final first = reminders.first;
    final extra = reminders.length - 1;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.gold.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          const Text('⏰', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Próximo recordatorio',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.gold,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  first.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  first.timeLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.gold,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (extra > 0)
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.gold.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '+$extra más',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppColors.gold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyHabits(BuildContext context) {
    return GestureDetector(
      onTap: () => _openNewHabit(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: const Column(
          children: [
            Text('✨', style: TextStyle(fontSize: 28)),
            SizedBox(height: 8),
            Text(
              'No tenés hábitos para hoy',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryDeep,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Tocá para crear tu primer hábito',
              style:
                  TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyTasks() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Text('✨', style: TextStyle(fontSize: 28)),
          SizedBox(height: 8),
          Text(
            '¡Todo al día!',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryDeep,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'No tenés tareas pendientes.',
            style:
                TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _CarouselCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String image;
  final VoidCallback? onTap;

  const _CarouselCard({
    required this.title,
    required this.subtitle,
    required this.image,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryDeep,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Abrir →',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Stack(
                  children: [
                    CustomPaint(
                      painter: _CurvedDividerPainter(),
                      child: SizedBox(
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        ),
                        child: Image.asset(
                          image,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurvedDividerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.surface
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, 0);
    path.quadraticBezierTo(30, size.height / 2, 0, size.height);
    path.lineTo(0, size.height);
    path.lineTo(0, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CurvedDividerPainter old) => false;
}

class _DashboardTaskCard extends StatelessWidget {
  final TaskModel task;

  const _DashboardTaskCard({required this.task});

  Color get _priorityColor {
    switch (task.priority) {
      case TaskPriority.high:
        return AppColors.priorityHigh;
      case TaskPriority.medium:
        return AppColors.priorityMedium;
      case TaskPriority.low:
        return AppColors.priorityLow;
    }
  }

  Color get _priorityBgColor {
    switch (task.priority) {
      case TaskPriority.high:
        return AppColors.priorityHighBg;
      case TaskPriority.medium:
        return AppColors.priorityMediumBg;
      case TaskPriority.low:
        return AppColors.priorityLowBg;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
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
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: _priorityColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              task.title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _priorityBgColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              task.priority.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: _priorityColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}