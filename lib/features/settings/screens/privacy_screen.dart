import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_theme.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  bool _diaryLockEnabled = false;
  bool _appLockEnabled = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _diaryLockEnabled = prefs.getBool('diary_lock_enabled') ?? false;
      _appLockEnabled = prefs.getBool('app_lock_enabled') ?? false;
      _loading = false;
    });
  }

  Widget _buildPinField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      maxLength: 4,
      obscureText: true,
      decoration: InputDecoration(
        hintText: hint,
        counterText: '',
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }

  void _showSetPinDialog(String type) {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();
    String? error;
    final isDiary = type == 'diary';
    final title = isDiary ? 'PIN del diario' : 'PIN de la app';
    final pinKey = isDiary ? 'diary_pin' : 'app_pin';
    final enabledKey =
        isDiary ? 'diary_lock_enabled' : 'app_lock_enabled';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: Text('Crear $title'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Elegí un PIN de 4 dígitos para proteger ${isDiary ? 'tu diario' : 'la app'}.',
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),
              _buildPinField(pinController, 'PIN'),
              const SizedBox(height: 12),
              _buildPinField(confirmController, 'Confirmar PIN'),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(error!,
                    style: TextStyle(
                        fontSize: 12, color: Colors.red.shade400)),
              ],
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
                if (pinController.text.length < 4) {
                  setDialogState(() =>
                      error = 'El PIN debe tener 4 dígitos.');
                  return;
                }
                if (pinController.text != confirmController.text) {
                  setDialogState(
                      () => error = 'Los PIN no coinciden.');
                  return;
                }
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString(pinKey, pinController.text);
                await prefs.setBool(enabledKey, true);
                if (mounted) {
                  setState(() {
                    if (isDiary) {
                      _diaryLockEnabled = true;
                    } else {
                      _appLockEnabled = true;
                    }
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content:
                            Text('$title activado ✓')),
                  );
                }
              },
              child: const Text('Guardar',
                  style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showDisablePinDialog(String type) {
    final pinController = TextEditingController();
    String? error;
    final isDiary = type == 'diary';
    final title = isDiary ? 'PIN del diario' : 'PIN de la app';
    final pinKey = isDiary ? 'diary_pin' : 'app_pin';
    final enabledKey =
        isDiary ? 'diary_lock_enabled' : 'app_lock_enabled';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: Text('Desactivar $title'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Ingresá tu PIN actual para desactivar el bloqueo.',
                style: TextStyle(
                    fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),
              _buildPinField(pinController, 'PIN actual'),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(error!,
                    style: TextStyle(
                        fontSize: 12, color: Colors.red.shade400)),
              ],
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
                final prefs = await SharedPreferences.getInstance();
                final savedPin = prefs.getString(pinKey) ?? '';
                if (pinController.text != savedPin) {
                  setDialogState(() => error = 'PIN incorrecto.');
                  return;
                }
                await prefs.setBool(enabledKey, false);
                await prefs.remove(pinKey);
                if (mounted) {
                  setState(() {
                    if (isDiary) {
                      _diaryLockEnabled = false;
                    } else {
                      _appLockEnabled = false;
                    }
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content:
                            Text('$title desactivado.')),
                  );
                }
              },
              child: Text('Desactivar',
                  style: TextStyle(
                      color: Colors.red.shade400,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePinDialog(String type) {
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
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: const Text('Cambiar PIN'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildPinField(currentController, 'PIN actual'),
              const SizedBox(height: 12),
              _buildPinField(newController, 'Nuevo PIN'),
              const SizedBox(height: 12),
              _buildPinField(confirmController, 'Confirmar nuevo PIN'),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(error!,
                    style: TextStyle(
                        fontSize: 12, color: Colors.red.shade400)),
              ],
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
                final prefs = await SharedPreferences.getInstance();
                final savedPin = prefs.getString(pinKey) ?? '';
                if (currentController.text != savedPin) {
                  setDialogState(
                      () => error = 'PIN actual incorrecto.');
                  return;
                }
                if (newController.text.length < 4) {
                  setDialogState(() =>
                      error = 'El nuevo PIN debe tener 4 dígitos.');
                  return;
                }
                if (newController.text != confirmController.text) {
                  setDialogState(
                      () => error = 'Los PIN no coinciden.');
                  return;
                }
                await prefs.setString(pinKey, newController.text);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('PIN cambiado exitosamente ✓')),
                  );
                }
              },
              child: const Text('Guardar',
                  style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLockSection({
    required String sectionTitle,
    required String lockTitle,
    required bool enabled,
    required String type,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              sectionTitle,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textMuted,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.gold.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                '👑 Premium',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: AppColors.gold,
                ),
              ),
            ),
          ],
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
              ListTile(
                leading: const Icon(Icons.lock_outline,
                    color: AppColors.primary),
                title: Text(
                  lockTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  enabled ? 'PIN activado' : 'Sin bloqueo',
                  style: TextStyle(
                    fontSize: 12,
                    color: enabled
                        ? AppColors.primary
                        : AppColors.textMuted,
                  ),
                ),
                trailing: Switch(
                  value: enabled,
                  onChanged: (val) => val
                      ? _showSetPinDialog(type)
                      : _showDisablePinDialog(type),
                  activeColor: AppColors.primary,
                ),
              ),
              if (enabled) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.pin_outlined,
                      color: AppColors.primary),
                  title: const Text(
                    'Cambiar PIN',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: AppColors.textMuted),
                  onTap: () => _showChangePinDialog(type),
                ),
              ],
            ],
          ),
        ),
      ],
    );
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
          'Privacidad',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: _loading
          ? const Center(
              child:
                  CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLockSection(
                    sectionTitle: 'APP',
                    lockTitle: 'Bloqueo de la app',
                    enabled: _appLockEnabled,
                    type: 'app',
                  ),
                  const SizedBox(height: 24),
                  _buildLockSection(
                    sectionTitle: 'DIARIO',
                    lockTitle: 'Bloqueo del diario',
                    enabled: _diaryLockEnabled,
                    type: 'diary',
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }
}