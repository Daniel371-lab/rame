import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _habitNotifications = true;
  bool _reminderNotifications = true;
  bool _taskNotifications = true;
  bool _goalNotifications = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _habitNotifications = prefs.getBool('notif_habits') ?? true;
      _reminderNotifications = prefs.getBool('notif_reminders') ?? true;
      _taskNotifications = prefs.getBool('notif_tasks') ?? true;
      _goalNotifications = prefs.getBool('notif_goals') ?? true;
      _loading = false;
    });
  }

  Future<void> _toggle(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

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
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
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
                            'Activá o desactivá las notificaciones según tus preferencias.',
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
                    'CONFIGURACIÓN',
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
                    child: Column(
                      children: [
                        _NotifTile(
                          emoji: '💪',
                          title: 'Hábitos',
                          subtitle: 'Recordatorios de tus hábitos diarios',
                          value: _habitNotifications,
                          onChanged: (val) {
                            setState(() => _habitNotifications = val);
                            _toggle('notif_habits', val);
                          },
                        ),
                        const Divider(height: 1),
                        _NotifTile(
                          emoji: '⏰',
                          title: 'Recordatorios',
                          subtitle: 'Alertas de tus recordatorios programados',
                          value: _reminderNotifications,
                          onChanged: (val) {
                            setState(() => _reminderNotifications = val);
                            _toggle('notif_reminders', val);
                          },
                        ),
                        const Divider(height: 1),
                        _NotifTile(
                          emoji: '✅',
                          title: 'Tareas',
                          subtitle: 'Avisos de tareas próximas a vencer',
                          value: _taskNotifications,
                          onChanged: (val) {
                            setState(() => _taskNotifications = val);
                            _toggle('notif_tasks', val);
                          },
                        ),
                        const Divider(height: 1),
                        _NotifTile(
                          emoji: '🎯',
                          title: 'Metas',
                          subtitle: 'Avisos de metas próximas a vencer',
                          value: _goalNotifications,
                          onChanged: (val) {
                            setState(() => _goalNotifications = val);
                            _toggle('notif_goals', val);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.shield_outlined,
                            color: AppColors.primary, size: 18),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Si desactivás una notificación aquí, los recordatorios de esa sección dejarán de llegar.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _NotifTile extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NotifTile({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Text(emoji, style: const TextStyle(fontSize: 24)),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 11,
          color: AppColors.textMuted,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primary,
      ),
    );
  }
}