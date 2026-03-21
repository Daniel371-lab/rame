import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/dashboard/screens/dashboard_screen.dart';
import 'features/diary/screens/diary_screen.dart';
import 'features/diary/screens/diary_lock_screen.dart';
import 'features/tasks/screens/tasks_screen.dart';
import 'features/goals/screens/goals_screen.dart';
import 'features/help/screens/help_screen.dart';
import 'features/habits/providers/habit_provider.dart';
import 'features/goals/providers/goal_provider.dart';
import 'core/theme/app_theme.dart';
import 'shared/widgets/app_drawer.dart';
import 'features/habits/widgets/missed_habits_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

 @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HabitProvider>().listenToHabits();
      context.read<GoalProvider>().listenToGoals();
      _checkMissedHabits();
    });
  }

  Future<void> _checkMissedHabits() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    final todayKey = 'missed_habits_checked_${today.year}_${today.month}_${today.day}';

    final alreadyChecked = prefs.getBool(todayKey) ?? false;
    if (alreadyChecked) return;

    final provider = context.read<HabitProvider>();
    final yesterday = today.subtract(const Duration(days: 1));
    final yesterdayClean =
        DateTime(yesterday.year, yesterday.month, yesterday.day);

    final missed = provider.habits.where((h) {
      if (!h.weekDays.contains(yesterday.weekday)) return false;
      final alreadyAnswered = h.completedDates.any((d) =>
          d.year == yesterdayClean.year &&
          d.month == yesterdayClean.month &&
          d.day == yesterdayClean.day);
      return !alreadyAnswered;
    }).take(2).toList();

    if (missed.isNotEmpty && mounted) {
      await prefs.setBool(todayKey, true);
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => MissedHabitsDialog(missedHabits: missed),
      );
    } else {
      await prefs.setBool(todayKey, true);
    }
  }

  Widget _buildScreen() {
    switch (_currentIndex) {
      case 0:
        return DashboardScreen(
          onGoToTasks: () => setState(() => _currentIndex = 2),
        );
      case 1:
        return const _DiaryWithLock();
      case 2:
        return const TasksScreen();
      case 3:
        return const GoalsScreen();
      case 4:
        return const HelpScreen();
      default:
        return const DashboardScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: const AppDrawer(),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryDeep,
                AppColors.primary,
                Color(0xFF9F5FE8),
              ],
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        title: _buildTitle(),
        centerTitle: true,
        elevation: 0,
      ),
      body: _buildScreen(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: 'Inicio',
                  isSelected: _currentIndex == 0,
                  onTap: () => setState(() => _currentIndex = 0),
                ),
                _NavItem(
                  icon: Icons.book_outlined,
                  label: 'Diario',
                  isSelected: _currentIndex == 1,
                  onTap: () => setState(() => _currentIndex = 1),
                ),
                _NavItem(
                  icon: Icons.check_circle_outline_rounded,
                  label: 'Tareas',
                  isSelected: _currentIndex == 2,
                  onTap: () => setState(() => _currentIndex = 2),
                ),
                _NavItem(
                  icon: Icons.flag_outlined,
                  label: 'Metas',
                  isSelected: _currentIndex == 3,
                  onTap: () => setState(() => _currentIndex = 3),
                ),
                _NavItem(
                  icon: Icons.favorite_outline_rounded,
                  label: 'Ayuda',
                  isSelected: _currentIndex == 4,
                  onTap: () => setState(() => _currentIndex = 4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    switch (_currentIndex) {
      case 0:
        return const Text(
          'Ramé',
          style: TextStyle(
            color: AppColors.gold,
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: 2,
          ),
        );
      case 1:
        return const Text(
          'Mi diario',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        );
      case 2:
        return const Text(
          'Mis tareas',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        );
      case 3:
        return const Text(
          'Mis metas',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        );
      case 4:
        return const Text(
          'Mi espacio',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        );
      default:
        return const Text('Ramé');
    }
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight:
                    isSelected ? FontWeight.bold : FontWeight.normal,
                color:
                    isSelected ? AppColors.primary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiaryWithLock extends StatefulWidget {
  const _DiaryWithLock();

  @override
  State<_DiaryWithLock> createState() => _DiaryWithLockState();
}

class _DiaryWithLockState extends State<_DiaryWithLock> {
  bool _unlocked = false;

  Future<bool> _isLockEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('diary_lock_enabled') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _isLockEnabled(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        final lockEnabled = snapshot.data!;
        if (!lockEnabled || _unlocked) {
          return const DiaryScreen();
        }
        return DiaryLockScreen(
          onUnlocked: () => setState(() => _unlocked = true),
        );
      },
    );
  }
}