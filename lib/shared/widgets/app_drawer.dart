import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/firestore_service.dart';
import '../../core/services/notification_service.dart';
import '../../features/settings/screens/about_screen.dart';
import '../../features/settings/screens/privacy_screen.dart';
import '../../features/settings/screens/notifications_screen.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  String _language = 'Español';
  final List<String> _languages = ['Español', 'Inglés', 'Portugués'];

  Future<void> _changePassword(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user?.email == null) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Cambiar contraseña'),
        content: Text(
            'Te enviaremos un correo a ${user!.email} para que puedas cambiar tu contraseña.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await FirebaseAuth.instance
                    .sendPasswordResetEmail(email: user.email!);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content:
                            Text('Correo enviado. Revisá tu bandeja.')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Error al enviar el correo.')),
                  );
                }
              }
            },
            child: const Text(
              'Enviar correo',
              style: TextStyle(
                  color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount(BuildContext context) async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Eliminar cuenta'),
        content: const Text(
            'Esta acción es irreversible. Se eliminarán todos tus datos permanentemente.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await FirebaseAuth.instance.currentUser?.delete();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                          'Necesitás volver a iniciar sesión primero.'),
                    ),
                  );
                }
              }
            },
            child: Text(
              'Eliminar',
              style: TextStyle(
                  color: Colors.red.shade400,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showDiaryAutoDeleteDialog(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getString('diary_auto_delete') ?? 'nunca';

    final options = [
      {'value': 'nunca', 'label': 'Nunca'},
      {'value': '15', 'label': 'Cada 15 días'},
      {'value': '30', 'label': 'Cada 30 días'},
      {'value': '60', 'label': 'Cada 60 días'},
    ];

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) {
          String selected = current;
          return AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            title: const Text('Borrado automático del diario'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Las entradas más antiguas que el período seleccionado se eliminarán automáticamente.',
                  style: TextStyle(
                      fontSize: 13, color: AppColors.textMuted),
                ),
                const SizedBox(height: 16),
                ...options.map((opt) => RadioListTile<String>(
                      value: opt['value']!,
                      groupValue: selected,
                      onChanged: (val) =>
                          setDialogState(() => selected = val!),
                      title: Text(opt['label']!),
                      activeColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                    )),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar',
                    style: TextStyle(color: AppColors.textMuted)),
              ),
              TextButton(
                onPressed: () async {
                  final prefs =
                      await SharedPreferences.getInstance();
                  await prefs.setString(
                      'diary_auto_delete', selected);
                  if (selected != 'nunca') {
                    await _applyAutoDelete(selected);
                  }
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(
                              'Preferencia de borrado guardada ✓')),
                    );
                  }
                },
                child: const Text('Guardar',
                    style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _applyAutoDelete(String days) async {
    try {
      final firestoreService = FirestoreService();
      final entries = await firestoreService.getDiaryEntries().first;
      final cutoff = DateTime.now()
          .subtract(Duration(days: int.parse(days)));
      for (final entry in entries) {
        if (entry.createdAt.isBefore(cutoff)) {
          await firestoreService.deleteDiaryEntry(entry.id);
        }
      }
    } catch (e) {
      debugPrint('Error auto delete: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Drawer(
      backgroundColor: AppColors.background,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primary, AppColors.primaryDark],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: user?.photoURL != null &&
                            user!.photoURL!.contains('dicebear.com')
                        ? ClipOval(
                            child: Image.network(
                              user.photoURL!,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Center(
                                child: Text(
                                  user.displayName?.isNotEmpty == true
                                      ? user.displayName![0]
                                          .toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : Center(
                            child: Text(
                              user?.displayName?.isNotEmpty == true
                                  ? user!.displayName![0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user?.displayName ?? 'Usuario',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? '',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  const _SectionLabel(title: 'AJUSTES'),
                  _DrawerDropdownItem(
                    icon: Icons.language_outlined,
                    title: 'Idioma',
                    value: _language,
                    items: _languages,
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _language = val);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Próximamente 🌍')),
                        );
                      }
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.notifications_outlined,
                    title: 'Notificaciones',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                const NotificationsScreen()),
                      );
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.lock_outline,
                    title: 'Privacidad',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const PrivacyScreen()),
                      );
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.auto_delete_outlined,
                    title: 'Borrado automático del diario',
                    onTap: () => _showDiaryAutoDeleteDialog(context),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  const _SectionLabel(title: 'COMUNIDAD'),
                  _DrawerItem(
                    icon: Icons.notifications_active_outlined,
                    title: 'Probar notificación',
                    onTap: () async {
                      Navigator.pop(context);
                      await NotificationService()
                          .showTestNotification();
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.card_giftcard_outlined,
                    title: '6 horas sin anuncios',
                    badge: 'Próximamente',
                    onTap: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Próximamente 🎁')),
                      );
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.favorite_outline,
                    title: 'Donar',
                    onTap: () {
                      Navigator.pop(context);
                      _launchUrl(
                          context, 'https://jplabs.com/donar');
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.star_outline,
                    title: 'Calificá la app',
                    onTap: () {
                      Navigator.pop(context);
                      _launchUrl(
                        context,
                        'https://play.google.com/store/apps/details?id=com.jplabs.rame',
                      );
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.share_outlined,
                    title: 'Compartir Ramé',
                    onTap: () {
                      Navigator.pop(context);
                      _shareApp(context);
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.info_outline,
                    title: 'Acerca de',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AboutScreen()),
                      );
                    },
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  const _SectionLabel(title: 'CUENTA'),
                  _DrawerItem(
                    icon: Icons.lock_reset_outlined,
                    title: 'Cambiar contraseña',
                    onTap: () => _changePassword(context),
                  ),
                  _DrawerItem(
                    icon: Icons.delete_outline,
                    title: 'Eliminar cuenta',
                    color: Colors.red.shade400,
                    onTap: () => _deleteAccount(context),
                  ),
                  _DrawerItem(
                    icon: Icons.logout_rounded,
                    title: 'Cerrar sesión',
                    color: Colors.red.shade400,
                    onTap: () async {
                      Navigator.pop(context);
                      await FirebaseAuth.instance.signOut();
                    },
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _launchUrl(BuildContext context, String url) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Abriendo: $url')),
    );
  }

  void _shareApp(BuildContext context) {
    const text =
        '¡Organizá tu vida con Ramé! Descargala en https://play.google.com/store/apps/details?id=com.jplabs.rame';
    Clipboard.setData(const ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Enlace copiado al portapapeles 📋')),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;
  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: AppColors.textMuted,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;
  final String? badge;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.color,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final itemColor = color ?? AppColors.textPrimary;
    return ListTile(
      leading: Icon(icon, color: itemColor, size: 22),
      title: Row(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: itemColor,
            ),
          ),
          if (badge != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badge!,
                style: const TextStyle(
                  fontSize: 9,
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12)),
      horizontalTitleGap: 8,
    );
  }
}

class _DrawerSwitchItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _DrawerSwitchItem({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary, size: 22),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primary,
      ),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12)),
      horizontalTitleGap: 8,
    );
  }
}

class _DrawerDropdownItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _DrawerDropdownItem({
    required this.icon,
    required this.title,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary, size: 22),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      trailing: DropdownButton<String>(
        value: value,
        underline: const SizedBox(),
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
        items: items
            .map((l) => DropdownMenuItem(value: l, child: Text(l)))
            .toList(),
        onChanged: onChanged,
      ),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12)),
      horizontalTitleGap: 8,
    );
  }
}