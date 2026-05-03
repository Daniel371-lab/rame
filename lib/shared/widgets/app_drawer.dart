import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/firestore_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/providers/language_provider.dart';
import '../../core/constants/app_translations.dart';
import '../../features/settings/screens/about_screen.dart';
import '../../features/settings/screens/privacy_screen.dart';
import '../../features/settings/screens/notifications_screen.dart';
import '../../core/services/ad_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/services/purchase_service.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {

  Future<void> _changePassword(BuildContext context, Map<String, String> t) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user?.email == null) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(t['change_password_title']!),
        content: Text('${t['change_password_body']} ${user!.email}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t['cancel']!, style: const TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await FirebaseAuth.instance.sendPasswordResetEmail(email: user.email!);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t['email_sent']!)),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t['email_error']!)),
                  );
                }
              }
            },
            child: Text(
              t['send_email']!,
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
  
  void _showDonateDialog(BuildContext context, Map<String, String> t) {
    final options = [
      {'label': t['donate_coffee']!, 'id': PurchaseService.donateCoffe},
      {'label': t['donate_lunch']!, 'id': PurchaseService.donateLunch},
      {'label': t['donate_dinner']!, 'id': PurchaseService.donateDinner},
      {'label': t['donate_banquet']!, 'id': PurchaseService.donateBanquet},
    ];
	
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(t['donate_title']!,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              t['donate_description']!,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textMuted, height: 1.5),
            ),
            const SizedBox(height: 20),
            ...options.map((opt) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GestureDetector(
                    onTap: () async {
                      Navigator.pop(context);
                      try {
                        final products = await PurchaseService().getProducts();
                        final product = products.firstWhere(
                          (p) => p.id == opt['id'],
                        );
                        await PurchaseService().buyDonation(product);
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('No se pudo procesar el pago')),
                          );
                        }
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            opt['label']!,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          FutureBuilder<List<ProductDetails>>(
                            future: PurchaseService().getProducts(),
                            builder: (context, snapshot) {
                              final price = snapshot.data
                                  ?.firstWhere(
                                    (p) => p.id == opt['id'],
                                    orElse: () => snapshot.data!.first,
                                  )
                                  .price ?? '';
                              return Text(
                                price,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t['cancel']!,
                style: const TextStyle(color: AppColors.textMuted)),
          ),
        ],
      ),
    );
  }
  
  Future<void> _showAdFreeDialog(BuildContext context, Map<String, String> t) async {
    final prefs = await SharedPreferences.getInstance();
    final until = prefs.getInt('ad_free_until') ?? 0;
    final isAdFree = DateTime.now().millisecondsSinceEpoch < until;

    if (isAdFree) {
      final untilTime = DateTime.fromMillisecondsSinceEpoch(until);
      final h = untilTime.hour.toString().padLeft(2, '0');
      final m = untilTime.minute.toString().padLeft(2, '0');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sin anuncios hasta las $h:$m')),
        );
      }
      return;
    }

    int rewardsEarned = 0;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: Text(t['no_ads']!),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                t['no_ads_description']!,
                style: TextStyle(
                    fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 20),
              LinearProgressIndicator(
                value: rewardsEarned / 2,
                backgroundColor: AppColors.border,
                valueColor: const AlwaysStoppedAnimation(
                    AppColors.primary),
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 8),
              Text(
                t['ads_watched']!.replaceAll('{count}', '$rewardsEarned'),
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text( t['cancel']!,
                  style: TextStyle(color: AppColors.textMuted)),
            ),
            TextButton(
              onPressed: rewardsEarned >= 2
                  ? null
                  : () async {
                      final rewarded =
                          await AdService().showRewarded();
                      if (rewarded) {
                        setDialogState(
                            () => rewardsEarned++);
                        if (rewardsEarned >= 2) {
                          await AdService().setAdFree(6);
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              SnackBar(
                                content: Text(t['ad_free_activated']!)),
                            );
                          }
                        }
                      }
                    },
              child: Text(
                rewardsEarned >= 2 ? t['done']! : t['watch_ad']!,
                style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteAccount(BuildContext context, Map<String, String> t) async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(t['delete_account_title']!),
        content: Text(t['delete_account_body']!),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t['cancel']!, style: const TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await FirebaseAuth.instance.currentUser?.delete();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t['need_relogin']!)),
                  );
                }
              }
            },
            child: Text(
              t['delete']!,
              style: TextStyle(color: Colors.red.shade400, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showDiaryAutoDeleteDialog(BuildContext context, Map<String, String> t) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getString('diary_auto_delete') ?? 'nunca';

    final options = [
      {'value': 'nunca', 'label': t['never']!},
      {'value': '15', 'label': t['every_15']!},
      {'value': '30', 'label': t['every_30']!},
      {'value': '60', 'label': t['every_60']!},
    ];

    if (!context.mounted) return;

    String selected = current;
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(t['auto_delete_title']!),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  t['auto_delete_body']!,
                  style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                ),
                const SizedBox(height: 16),
                ...options.map((opt) => RadioListTile<String>(
                      value: opt['value']!,
                      groupValue: selected,
                      onChanged: (val) => setDialogState(() => selected = val!),
                      title: Text(opt['label']!),
                      activeColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                    )),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(t['cancel']!, style: const TextStyle(color: AppColors.textMuted)),
              ),
              TextButton(
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('diary_auto_delete', selected);
                  if (selected != 'nunca') {
                    await _applyAutoDelete(selected);
                  }
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(t['delete_saved']!)),
                    );
                  }
                },
                child: Text(
                  t['save']!,
                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                ),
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
      final cutoff = DateTime.now().subtract(Duration(days: int.parse(days)));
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
    final langProvider = context.watch<LanguageProvider>();
    final t = appTranslations[langProvider.locale.languageCode] ?? appTranslations['es']!;

    final langLabels = {'es': 'Español', 'en': 'Inglés', 'pt': 'Portugués'};
    final currentLangLabel = langLabels[langProvider.locale.languageCode] ?? 'Español';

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
                    child: user?.photoURL != null && user!.photoURL!.contains('dicebear.com')
                        ? ClipOval(
                            child: Image.network(
                              user.photoURL!,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Center(
                                child: Text(
                                  user.displayName?.isNotEmpty == true
                                      ? user.displayName![0].toUpperCase()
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
                    style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _SectionLabel(title: t['settings']!),
                  _DrawerDropdownItem(
                    icon: Icons.language_outlined,
                    title: t['language']!,
                    value: currentLangLabel,
                    items: const ['Español', 'Inglés', 'Portugués'],
                    onChanged: (val) {
                      if (val == null) return;
                      final codes = {'Español': 'es', 'Inglés': 'en', 'Portugués': 'pt'};
                      langProvider.changeLanguage(codes[val]!);
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.notifications_outlined,
                    title: t['notifications']!,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.lock_outline,
                    title: t['privacy']!,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyScreen()));
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.auto_delete_outlined,
                    title: t['auto_delete']!,
                    onTap: () => _showDiaryAutoDeleteDialog(context, t),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  _DrawerItem(
                    icon: Icons.workspace_premium_outlined,
                    title: t['get_premium']!,
                    onTap: () async {
                      Navigator.pop(context);
                      final products = await PurchaseService().getProducts();
                      try {
                        final product = products.firstWhere(
                          (p) => p.id == PurchaseService.premiumId,
                        );
                        await PurchaseService().buyProduct(product);
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(t['premium_soon']!)),
                          );
                        }
                      }
                    },
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  _SectionLabel(title: t['community']!),             
				  _DrawerItem(
                    icon: Icons.card_giftcard_outlined,
                    title: t['no_ads']!,
                    onTap: () async {
                      Navigator.pop(context);
                      await _showAdFreeDialog(context, t);
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.favorite_outline,
                    title: t['donate']!,
                    onTap: () {
                      Navigator.pop(context);
                      _showDonateDialog(context, t);
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.star_outline,
                    title: t['rate_app']!,
                    onTap: () {
                      Navigator.pop(context);
                      _launchUrl(context, 'https://play.google.com/store/apps/details?id=com.jplabs.rameof');
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.share_outlined,
                    title: t['share_app']!,
                    onTap: () {
                      Navigator.pop(context);
                      _shareApp(context);
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.info_outline,
                    title: t['about']!,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen()));
                    },
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  _SectionLabel(title: t['account']!),
                  _DrawerItem(
                    icon: Icons.lock_reset_outlined,
                    title: t['change_password']!,
                    onTap: () => _changePassword(context, t),
                  ),
                  _DrawerItem(
                    icon: Icons.delete_outline,
                    title: t['delete_account']!,
                    color: Colors.red.shade400,
                    onTap: () => _deleteAccount(context, t),
                  ),
                  _DrawerItem(
                    icon: Icons.logout_rounded,
                    title: t['logout']!,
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

  Future<void> _launchUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir el enlace')),
        );
      }
    }
}
  Future<void> _shareApp(BuildContext context) async {
    await Share.share(
      '¡Organizá tu vida con Ramé! Descargala en https://play.google.com/store/apps/details?id=com.jplabs.rameof',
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
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: itemColor),
          ),
          if (badge != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badge!,
                style: const TextStyle(fontSize: 9, color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ],
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
      ),
      trailing: Switch(value: value, onChanged: onChanged, activeColor: AppColors.primary),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
          ),
          DropdownButton<String>(
            value: value,
            underline: const SizedBox(),
            isDense: true,
            style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
            items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      horizontalTitleGap: 8,
    );
  }
}