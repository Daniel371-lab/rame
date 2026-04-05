import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/constants/app_translations.dart';

class DiaryLockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;

  const DiaryLockScreen({super.key, required this.onUnlocked});

  @override
  State<DiaryLockScreen> createState() => _DiaryLockScreenState();
}

class _DiaryLockScreenState extends State<DiaryLockScreen>
    with SingleTickerProviderStateMixin {
  String _pin = '';
  String? _error;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _onKeyTap(String key, Map<String, String> t) {
    if (_pin.length >= 4) return;
    setState(() {
      _pin += key;
      _error = null;
    });
    if (_pin.length == 4) {
      _verify(t);
    }
  }

  void _onDelete() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _verify(Map<String, String> t) async {
    final prefs = await SharedPreferences.getInstance();
    final savedPin = prefs.getString('diary_pin') ?? '';
    if (_pin == savedPin) {
      widget.onUnlocked();
    } else {
      _shakeController.forward(from: 0);
      setState(() {
        _error = t['wrong_pin'];
        _pin = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = appTranslations[context.watch<LanguageProvider>().locale.languageCode] ?? appTranslations['es']!;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('📖', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 16),
              Text(
                t['my_diary']!,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDeep,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t['enter_pin']!,
                style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 40),
              AnimatedBuilder(
                animation: _shakeAnimation,
                builder: (context, child) {
                  final offset = (_shakeAnimation.value * 10 * (1 - _shakeAnimation.value)).clamp(-10.0, 10.0);
                  return Transform.translate(
                    offset: Offset(offset, 0),
                    child: child,
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (index) {
                    final filled = index < _pin.length;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: filled ? AppColors.primary : Colors.transparent,
                        border: Border.all(
                          color: _error != null ? Colors.red.shade400 : AppColors.primary,
                          width: 2,
                        ),
                      ),
                    );
                  }),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(fontSize: 13, color: Colors.red.shade400),
                ),
              ],
              const SizedBox(height: 40),
              _buildKeypad(t),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeypad(Map<String, String> t) {
    return Column(
      children: [
        _buildKeyRow(['1', '2', '3'], t),
        const SizedBox(height: 16),
        _buildKeyRow(['4', '5', '6'], t),
        const SizedBox(height: 16),
        _buildKeyRow(['7', '8', '9'], t),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(width: 80),
            const SizedBox(width: 16),
            _KeyButton(label: '0', onTap: () => _onKeyTap('0', t)),
            const SizedBox(width: 16),
            SizedBox(
              width: 80,
              height: 64,
              child: GestureDetector(
                onTap: _onDelete,
                child: const Center(
                  child: Icon(Icons.backspace_outlined, color: AppColors.textMuted, size: 24),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKeyRow(List<String> keys, Map<String, String> t) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: keys
          .map((key) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: _KeyButton(label: key, onTap: () => _onKeyTap(key, t)),
              ))
          .toList(),
    );
  }
}

class _KeyButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _KeyButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        height: 64,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.06),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}