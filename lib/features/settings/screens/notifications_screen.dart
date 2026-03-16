import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/notification_service.dart';
import '../../habits/providers/habit_provider.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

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
          'Notificaciones',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<HabitProvider>(
        builder: (context, provider, _) {
          final habitsWithReminder = provider.habits
              .where((h) => h.reminderHour != null && h.reminderMinute != null)
              .toList();

          final habitsWithoutReminder = provider.habits
              .where((h) => h.reminderHour == null || h.reminderMinute == null)
              .toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline,
                          color: AppColors.primary, size: 18),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Las notificaciones se envían a la hora que configuraste en cada hábito.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primaryDeep,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'HÁBITOS CON RECORDATORIO',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMuted,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),
                habitsWithReminder.isEmpty
                    ? Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Column(
                          children: [
                            Text('🔔', style: TextStyle(fontSize: 32)),
                            SizedBox(height: 8),
                            Text(
                              'Ningún hábito tiene hora configurada',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textMuted,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Editá un hábito y agregale una hora\npara recibir recordatorios',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: habitsWithReminder.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final habit = habitsWithReminder[index];
                            return ListTile(
                              leading: Text(habit.emoji,
                                  style: const TextStyle(fontSize: 24)),
                              title: Text(
                                habit.name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                habit.reminderLabel ?? '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              trailing: Switch(
                                value: true,
                                onChanged: (val) async {
                                  if (!val) {
                                    await NotificationService()
                                        .cancelNotification(
                                            habit.id.hashCode);
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      SnackBar(
                                          content: Text(
                                              'Recordatorio de ${habit.name} desactivado')),
                                    );
                                  } else {
                                    await NotificationService()
                                        .scheduleHabitReminder(
                                      id: habit.id.hashCode,
                                      name: habit.name,
                                      emoji: habit.emoji,
                                      hour: habit.reminderHour!,
                                      minute: habit.reminderMinute!,
                                      weekDays: habit.weekDays,
                                    );
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      SnackBar(
                                          content: Text(
                                              'Recordatorio de ${habit.name} activado')),
                                    );
                                  }
                                },
                                activeColor: AppColors.primary,
                              ),
                            );
                          },
                        ),
                      ),
                if (habitsWithoutReminder.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const Text(
                    'HÁBITOS SIN HORA',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textMuted,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: habitsWithoutReminder.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final habit = habitsWithoutReminder[index];
                        return ListTile(
                          leading: Text(habit.emoji,
                              style: const TextStyle(fontSize: 24)),
                          title: Text(
                            habit.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textMuted,
                            ),
                          ),
                          subtitle: const Text(
                            'Sin hora configurada',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: AppColors.textMuted,
                          ),
                        );
                      },
                    ),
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