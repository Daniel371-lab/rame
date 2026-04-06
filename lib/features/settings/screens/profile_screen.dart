import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/constants/app_translations.dart';
import '../../../core/services/firestore_service.dart';
import '../../../features/diary/models/diary_entry.dart';
import '../../../features/tasks/models/task_model.dart';
import '../../../features/habits/providers/habit_provider.dart';
import 'avatar_screen.dart';
import 'pet_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  bool _loading = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    _nameController.text = user?.displayName ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveName(Map<String, String> t) async {
    if (_nameController.text.trim().isEmpty) return;
    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance.currentUser?.updateDisplayName(_nameController.text.trim());
      setState(() => _saved = true);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _saved = false);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t['save_error']!)),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = appTranslations[context.watch<LanguageProvider>().locale.languageCode] ?? appTranslations['es']!;
    final user = FirebaseAuth.instance.currentUser;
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
              final habits = context.watch<HabitProvider>().habits;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AvatarScreen())).then((_) => setState(() {})),
                            child: Stack(
                              children: [
                                Container(
                                  width: 90,
                                  height: 90,
                                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                                  child: user?.photoURL != null && user!.photoURL!.contains('dicebear.com')
                                      ? ClipOval(
                                          child: Image.network(user.photoURL!, width: 90, height: 90, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _buildInitial(user)),
                                        )
                                      : _buildInitial(user),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(color: AppColors.gold, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                                    child: const Icon(Icons.edit, color: Colors.white, size: 14),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(user?.email ?? '', style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(t['profile_section']!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textMuted, letterSpacing: 1)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        hintText: t['your_name']!,
                        hintStyle: const TextStyle(color: AppColors.textMuted),
                        prefixIcon: const Icon(Icons.person_outline, color: AppColors.primary),
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: _loading ? null : () => _saveName(t),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: _saved
                                ? [Colors.green.shade400, Colors.green.shade600]
                                : [AppColors.primary, AppColors.primaryDark],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: _loading
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : Text(
                                  _saved ? t['saved']! : t['save_name']!,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(t['pet_section']!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textMuted, letterSpacing: 1)),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PetScreen())),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                        child: Row(
                          children: [
                            const Text('🐾', style: TextStyle(fontSize: 24)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(t['pick_your_pet']!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                                  Text(t['pet_companion']!, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textMuted),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(t['achievements_wall']!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textMuted, letterSpacing: 1)),
                    const SizedBox(height: 4),
                    Text(t['achievements_hint']!, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    const SizedBox(height: 16),
                    _AchievementsWall(entries: entries, tasks: tasks, habits: habits, t: t),
                    const SizedBox(height: 32),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInitial(User? user) {
    final name = user?.displayName ?? '';
    return Center(
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }
}

class _AchievementsWall extends StatelessWidget {
  final List<DiaryEntry> entries;
  final List<TaskModel> tasks;
  final List habits;
  final Map<String, String> t;

  const _AchievementsWall({required this.entries, required this.tasks, required this.habits, required this.t});

  bool _hasEarlyEntry() => entries.any((e) => e.createdAt.hour < 7);
  bool _hasLateEntry() => entries.any((e) => e.createdAt.hour >= 23);

  bool _hasConsecutiveDiary() {
    if (entries.length < 7) return false;
    final sorted = entries.map((e) => DateTime(e.createdAt.year, e.createdAt.month, e.createdAt.day)).toSet().toList()..sort((a, b) => b.compareTo(a));
    int streak = 1;
    for (int i = 1; i < sorted.length; i++) {
      if (sorted[i - 1].difference(sorted[i]).inDays == 1) {
        streak++;
        if (streak >= 7) return true;
      } else {
        streak = 1;
      }
    }
    return false;
  }

  bool _hasCompletedTasks(int count) => tasks.where((t) => t.isCompleted).length >= count;
  bool _hasHabitStreak(int days) => habits.isNotEmpty && habits.any((h) => h.streak >= days);
  bool _hasFirstHabit() => habits.isNotEmpty;
  bool _hasFirstEntry() => entries.isNotEmpty;
  bool _has30Entries() => entries.length >= 30;
  bool _hasFirstGoal() => false;

  @override
  Widget build(BuildContext context) {
    final achievements = [
      _Achievement(emoji: '📖', title: t['ach_first_page']!, description: t['ach_first_page_desc']!, unlocked: _hasFirstEntry()),
      _Achievement(emoji: '✍️', title: t['ach_consistent']!, description: t['ach_consistent_desc']!, unlocked: _hasConsecutiveDiary()),
      _Achievement(emoji: '📚', title: t['ach_chronicler']!, description: t['ach_chronicler_desc']!, unlocked: _has30Entries()),
      _Achievement(emoji: '🌅', title: t['ach_early_bird']!, description: t['ach_early_bird_desc']!, unlocked: _hasEarlyEntry()),
      _Achievement(emoji: '🌙', title: t['ach_night_owl']!, description: t['ach_night_owl_desc']!, unlocked: _hasLateEntry()),
      _Achievement(emoji: '✅', title: t['ach_first_step']!, description: t['ach_first_step_desc']!, unlocked: _hasCompletedTasks(1)),
      _Achievement(emoji: '⚡', title: t['ach_organizer']!, description: t['ach_organizer_desc']!, unlocked: _hasCompletedTasks(10)),
      _Achievement(emoji: '🚀', title: t['ach_unstoppable']!, description: t['ach_unstoppable_desc']!, unlocked: _hasCompletedTasks(50)),
      _Achievement(emoji: '💪', title: t['ach_first_habit']!, description: t['ach_first_habit_desc']!, unlocked: _hasFirstHabit()),
      _Achievement(emoji: '🔥', title: t['ach_one_week']!, description: t['ach_one_week_desc']!, unlocked: _hasHabitStreak(7)),
      _Achievement(emoji: '💎', title: t['ach_one_month']!, description: t['ach_one_month_desc']!, unlocked: _hasHabitStreak(30)),
      _Achievement(emoji: '🎯', title: t['ach_dreamer']!, description: t['ach_dreamer_desc']!, unlocked: _hasFirstGoal()),
    ];

    final unlocked = achievements.where((a) => a.unlocked).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(20)),
          child: Text(
            '$unlocked ${t['of']!} ${achievements.length} ${t['unlocked_count']!}',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.85),
          itemCount: achievements.length,
          itemBuilder: (context, index) {
            final a = achievements[index];
            return GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(a.emoji, style: const TextStyle(fontSize: 48)),
                        const SizedBox(height: 12),
                        Text(a.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: a.unlocked ? AppColors.primaryDeep : AppColors.textMuted)),
                        const SizedBox(height: 8),
                        Text(a.description, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                        const SizedBox(height: 12),
                        Text(
                          a.unlocked ? t['achievement_unlocked']! : t['achievement_locked']!,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: a.unlocked ? Colors.green.shade500 : AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  color: a.unlocked ? AppColors.primaryLight : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: a.unlocked ? AppColors.primary.withOpacity(0.3) : AppColors.border, width: a.unlocked ? 1.5 : 1),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ColorFiltered(
                      colorFilter: a.unlocked
                          ? const ColorFilter.mode(Colors.transparent, BlendMode.multiply)
                          : const ColorFilter.matrix([0.2126, 0.7152, 0.0722, 0, 0, 0.2126, 0.7152, 0.0722, 0, 0, 0.2126, 0.7152, 0.0722, 0, 0, 0, 0, 0, 1, 0]),
                      child: Text(a.emoji, style: TextStyle(fontSize: a.unlocked ? 32 : 28)),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(a.title, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: a.unlocked ? AppColors.primaryDeep : AppColors.textMuted)),
                    ),
                    if (a.unlocked) ...[
                      const SizedBox(height: 4),
                      const Text('✦', style: TextStyle(fontSize: 10, color: AppColors.gold)),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _Achievement {
  final String emoji;
  final String title;
  final String description;
  final bool unlocked;

  const _Achievement({required this.emoji, required this.title, required this.description, required this.unlocked});
}