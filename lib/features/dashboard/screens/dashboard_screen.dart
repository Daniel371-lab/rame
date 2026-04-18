import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/dashboard_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
import '../../../core/providers/language_provider.dart';
import '../../../core/constants/app_translations.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../../core/services/ad_service.dart';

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
  int _adFreeUntil = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final langCode = context.read<LanguageProvider>().locale.languageCode;
      context.read<DashboardProvider>().init(langCode);
    });
    _loadAdFreeStatus();
  }

  Future<void> _loadAdFreeStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final until = prefs.getInt('ad_free_until') ?? 0;
    if (mounted) setState(() => _adFreeUntil = until);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadAdFreeStatus();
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

  void _deleteHabit(BuildContext context, String habitId, Map<String, String> t) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(t['delete_habit_title']!),
        content: Text(t['delete_habit_body']!),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t['cancel']!, style: const TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              context.read<HabitProvider>().deleteHabit(habitId);
              Navigator.pop(context);
            },
            child: Text(t['delete']!, style: TextStyle(color: Colors.red.shade400)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = appTranslations[context.watch<LanguageProvider>().locale.languageCode] ?? appTranslations['es']!;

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
                    _buildUpcomingReminder(upcomingReminders, t),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 180,
                    child: PageView(
                      controller: _carouselController,
                      children: [
                        _CarouselCard(    
                          title: t['diary']!,
                          subtitle: t['diary_subtitle']!,
                          image: 'assets/images/diary.webp',
                          onTap: () => widget.onGoToDiary?.call(),
                        ),
                        _CarouselCard(
                          title: t['tasks']!,
                          subtitle: t['tasks_subtitle']!,
                          image: 'assets/images/task.webp',
                          onTap: () => widget.onGoToTasks?.call(),
                        ),
                        _CarouselCard(
                          title: t['goals']!,
                          subtitle: t['goals_subtitle']!,
                          image: 'assets/images/notes.webp',
                          onTap: () => widget.onGoToGoals?.call(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _BannerAdWidget(key: ValueKey(_adFreeUntil)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                  t['my_habits_today']!,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (habits.todayTotal > 0)
                            Text(
                              '${habits.todayCompleted} de ${habits.todayTotal} ${t['completed_of']!}',
                              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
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
                          child: const Icon(Icons.add, color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  habits.todayHabits.isEmpty
                      ? _buildEmptyHabits(context, t)
                      : Column(
                          children: [
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: habits.todayHabits.length > 3 ? 3 : habits.todayHabits.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final sorted = habits.todayHabits
                                  ..sort((a, b) => b.streak.compareTo(a.streak));
                                final habit = sorted[index];
                                return HabitTile(
                                  habit: habit,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => HabitDetailScreen(habit: habit)),
                                  ),
                                  onEdit: () => _openEditHabit(context, habit),
                                  onDelete: () => _deleteHabit(context, habit.id, t),
                                );
                              },
                            ),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const HabitsScreen()),
                              ),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Text(
                                  habits.todayHabits.length > 3
                                      ? '${t['see_all_habits_count']!} (${habits.todayHabits.length}) →'
                                      : t['see_all_habits']!,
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
                            Text(
                              t['hold_to_edit']!,
                              style: const TextStyle(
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
                      Text(
                        t['priority_tasks']!,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => widget.onGoToTasks?.call(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            t['see_all']!,
                            style: const TextStyle(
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
                      ? _buildEmptyTasks(t)
                      : ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: dashboard.topTasks.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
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

  Widget _buildUpcomingReminder(List<ReminderModel> reminders, Map<String, String> t) {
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
                Text(
                  t['upcoming_reminder']!,
                  style: const TextStyle(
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
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.gold.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '+$extra ${t['more']!}',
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

  Widget _buildEmptyHabits(BuildContext context, Map<String, String> t) {
    return GestureDetector(
      onTap: () => _openNewHabit(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.add_rounded, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t['no_habits_today']!,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t['tap_to_create_habit']!,
                    style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyTasks(Map<String, String> t) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.check_circle_outline_rounded, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t['all_up_to_date']!,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  t['no_pending_tasks']!,
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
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
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDeep.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(image, fit: BoxFit.cover),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      AppColors.primaryDeep.withOpacity(0.95),
                      AppColors.primary.withOpacity(0.85),
                      AppColors.primary.withOpacity(0.3),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.45, 0.7, 1.0],
                  ),
                ),
              ),
              Positioned(
                left: 20,
                top: 0,
                bottom: 0,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 4,
                        shadows: [
                          Shadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 2)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 32,
                      height: 2,
                      decoration: BoxDecoration(
                        color: AppColors.gold,
                        borderRadius: BorderRadius.circular(2),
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

class _DashboardTaskCard extends StatelessWidget {
  final TaskModel task;

  const _DashboardTaskCard({required this.task});

  Color get _priorityColor {
    switch (task.priority) {
      case TaskPriority.high: return AppColors.priorityHigh;
      case TaskPriority.medium: return AppColors.priorityMedium;
      case TaskPriority.low: return AppColors.priorityLow;
    }
  }

  Color get _priorityBgColor {
    switch (task.priority) {
      case TaskPriority.high: return AppColors.priorityHighBg;
      case TaskPriority.medium: return AppColors.priorityMediumBg;
      case TaskPriority.low: return AppColors.priorityLowBg;
    }
  }

  String _priorityLabel(Map<String, String> t) {
    switch (task.priority) {
      case TaskPriority.high: return t['priority_high']!;
      case TaskPriority.medium: return t['priority_medium']!;
      case TaskPriority.low: return t['priority_low']!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = appTranslations[context.watch<LanguageProvider>().locale.languageCode] ?? appTranslations['es']!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: _priorityColor, shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(task.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: _priorityBgColor, borderRadius: BorderRadius.circular(20)),
            child: Text(_priorityLabel(t), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _priorityColor)),
          ),
        ],
      ),
    );
  }
  }
  
  class _BannerAdWidget extends StatefulWidget {
  const _BannerAdWidget({super.key});

  @override
  State<_BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<_BannerAdWidget> {
  BannerAd? _banner;
  bool _loaded = false;
  bool _adFree = false;

  @override
  void initState() {
    super.initState();
    _checkAndLoad();
  }

  Future<void> _checkAndLoad() async {
    final prefs = await SharedPreferences.getInstance();
    final until = prefs.getInt('ad_free_until') ?? 0;
    final isAdFree = DateTime.now().millisecondsSinceEpoch < until;
    if (isAdFree) {
      if (mounted) setState(() => _adFree = true);
      return;
    }
    _banner = AdService().createBanner()
      ..load().then((_) {
        if (mounted) setState(() => _loaded = true);
      });
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_adFree || !_loaded || _banner == null) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      width: _banner!.size.width.toDouble(),
      height: _banner!.size.height.toDouble(),
      child: AdWidget(ad: _banner!),
    );
  }
}