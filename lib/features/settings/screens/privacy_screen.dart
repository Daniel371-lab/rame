import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/constants/app_translations.dart';
import '../../../core/services/premium_service.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  bool _diaryLockEnabled = false;
  bool _appLockEnabled = false;
  bool _loading = true;
  bool _isPremium = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final premium = await PremiumService().isPremium();
    setState(() {
      _diaryLockEnabled = prefs.getBool('diary_lock_enabled') ?? false;
      _appLockEnabled = prefs.getBool('app_lock_enabled') ?? false;
      _isPremium = premium;
      _loading = false;
    });
  }

  void _showPremiumDialog(Map<String, String> t) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('👑 Premium'),
        content: Text(t['premium_required']!),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t['cancel']!, style: const TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t['get_premium']!, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildLockSection({
    required String sectionTitle,
    required String lockTitle,
    required bool enabled,
    required String type,
    required Map<String, String> t,
  }) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              sectionTitle,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colors.textMuted,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: colors.gold.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '👑 Premium',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: colors.gold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          color: colors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: colors.border, width: 1.2),
          ),
          child: Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                leading: Icon(Icons.lock_outline_rounded, color: colors.primary, size: 28),
                title: Text(
                  lockTitle,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  _isPremium
                      ? (enabled ? t['pin_active']! : t['no_lock']!)
                      : t['premium_required']!,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: enabled && _isPremium ? colors.primary : colors.textMuted,
                  ),
                ),
                trailing: _isPremium
                    ? Switch(
                        value: enabled,
                        onChanged: (val) async {
                          if (val) {
                            _showSetPinDialog(type, t);
                          } else {
                            _showDisablePinDialog(type, t);
                          }
                        },
                        activeColor: colors.primary,
                        activeTrackColor: colors.primaryLight,
                      )
                    : GestureDetector(
                        onTap: () => _showPremiumDialog(t),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                          ),
                          child: const Text(
                            '👑',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
              ),
              if (enabled && _isPremium) ...[
                const Divider(height: 1, indent: 24, endIndent: 24),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  leading: Icon(Icons.pin_outlined, color: colors.primary, size: 26),
                  title: Text(
                    t['change_pin']!,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: colors.textPrimary,
                    ),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: colors.textMuted,
                  ),
                  onTap: () => _showChangePinDialog(type, t),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPinField(TextEditingController controller, String hint) {
    final colors = context.colors;
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      maxLength: 4,
      obscureText: true,
      decoration: InputDecoration(
        hintText: hint,
        counterText: '',
        filled: true,
        fillColor: colors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
    );
  }

  void _showSetPinDialog(String type, Map<String, String> t) {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();
    String? error;
    final isDiary = type == 'diary';
    final title = isDiary ? t['diary_pin_title']! : t['app_pin_title']!;
    final pinKey = isDiary ? 'diary_pin' : 'app_pin';
    final enabledKey = isDiary ? 'diary_lock_enabled' : 'app_lock_enabled';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: context.colors.surface,
          title: Text('${t['create']!} $title'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isDiary ? t['pin_set_diary_desc']! : t['pin_set_app_desc']!,
                style: TextStyle(fontSize: 13, color: context.colors.textMuted),
              ),
              const SizedBox(height: 16),
              _buildPinField(pinController, 'PIN'),
              const SizedBox(height: 12),
              _buildPinField(confirmController, t['confirm_pin']!),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(error!, style: const TextStyle(fontSize: 12, color: Colors.red)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t['cancel']!, style: TextStyle(color: context.colors.textMuted)),
            ),
            TextButton(
              onPressed: () async {
                if (pinController.text.length < 4) {
                  setDialogState(() => error = t['pin_too_short']!);
                  return;
                }
                if (pinController.text != confirmController.text) {
                  setDialogState(() => error = t['pin_no_match']!);
                  return;
                }
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString(pinKey, pinController.text);
                await prefs.setBool(enabledKey, true);
                if (mounted) {
                  setState(() {
                    if (isDiary) _diaryLockEnabled = true;
                    else _appLockEnabled = true;
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$title ${t['activated']!}')),
                  );
                }
              },
              child: Text(t['save']!, style: TextStyle(color: context.colors.primary, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showDisablePinDialog(String type, Map<String, String> t) {
    final pinController = TextEditingController();
    String? error;
    final isDiary = type == 'diary';
    final title = isDiary ? t['diary_pin_title']! : t['app_pin_title']!;
    final pinKey = isDiary ? 'diary_pin' : 'app_pin';
    final enabledKey = isDiary ? 'diary_lock_enabled' : 'app_lock_enabled';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: context.colors.surface,
          title: Text('${t['disable']!} $title'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t['pin_disable_desc']!, style: TextStyle(fontSize: 13, color: context.colors.textMuted)),
              const SizedBox(height: 16),
              _buildPinField(pinController, t['current_pin']!),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(error!, style: const TextStyle(fontSize: 12, color: Colors.red)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t['cancel']!, style: TextStyle(color: context.colors.textMuted)),
            ),
            TextButton(
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                final savedPin = prefs.getString(pinKey) ?? '';
                if (pinController.text != savedPin) {
                  setDialogState(() => error = t['wrong_pin']!);
                  return;
                }
                await prefs.setBool(enabledKey, false);
                await prefs.remove(pinKey);
                if (mounted) {
                  setState(() {
                    if (isDiary) _diaryLockEnabled = false;
                    else _appLockEnabled = false;
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$title ${t['deactivated']!}')),
                  );
                }
              },
              child: Text(t['disable']!, style: TextStyle(color: Colors.red.shade400, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePinDialog(String type, Map<String, String> t) {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    String? error;
    final isDiary = type == 'diary';
    final pinKey = isDiary ? 'diary_pin' : 'app_pin';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: context.colors.surface,
          title: Text(t['change_pin']!),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildPinField(currentController, t['current_pin']!),
              const SizedBox(height: 12),
              _buildPinField(newController, t['new_pin']!),
              const SizedBox(height: 12),
              _buildPinField(confirmController, t['confirm_new_pin']!),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(error!, style: const TextStyle(fontSize: 12, color: Colors.red)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t['cancel']!, style: TextStyle(color: context.colors.textMuted)),
            ),
            TextButton(
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                final savedPin = prefs.getString(pinKey) ?? '';
                if (currentController.text != savedPin) {
                  setDialogState(() => error = t['pin_current_wrong']!);
                  return;
                }
                if (newController.text.length < 4) {
                  setDialogState(() => error = t['pin_new_too_short']!);
                  return;
                }
                if (newController.text != confirmController.text) {
                  setDialogState(() => error = t['pin_no_match']!);
                  return;
                }
                await prefs.setString(pinKey, newController.text);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t['pin_changed']!)),
                  );
                }
              },
              child: Text(t['save']!, style: TextStyle(color: context.colors.primary, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = appTranslations[context.watch<LanguageProvider>().locale.languageCode] ?? appTranslations['es']!;

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: context.colors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          t['privacy']!,
          style: TextStyle(
            color: context.colors.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: context.colors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLockSection(
                    sectionTitle: t['app_section']!,
                    lockTitle: t['app_lock']!,
                    enabled: _appLockEnabled,
                    type: 'app',
                    t: t,
                  ),
                  const SizedBox(height: 28),
                  _buildLockSection(
                    sectionTitle: t['diary_section']!,
                    lockTitle: t['diary_lock']!,
                    enabled: _diaryLockEnabled,
                    type: 'diary',
                    t: t,
                  ),
                ],
              ),
            ),
    );
  }
}