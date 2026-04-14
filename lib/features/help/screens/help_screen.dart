import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/constants/app_translations.dart';
import 'calm_screen.dart';
import 'express_screen.dart';
import 'night_mode_screen.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage('assets/images/Dia.webp'), context);
    precacheImage(const AssetImage('assets/images/noche.webp'), context);
  }

  @override
  Widget build(BuildContext context) {
    final t = appTranslations[context.watch<LanguageProvider>().locale.languageCode] ?? appTranslations['es']!;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Center(
                child: Text(
                  t['my_space']!,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 6, color: AppColors.gold),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  t['what_do_you_need']!,
                  style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 24),
              _HelpOption(
                title: t['calm']!,
                subtitle: t['calm_subtitle']!,
                filled: true,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CalmScreen())),
              ),
              const SizedBox(height: 16),
              _HelpOption(
                title: t['express']!,
                subtitle: t['express_subtitle']!,
                filled: false,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ExpressScreen())),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NightModeScreen())),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF0A0A1A), Color(0xFF1A1A3E)]),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.15), width: 1.5),
                  ),
                  child: Column(
                    children: [
                      const Text('🌙', style: TextStyle(fontSize: 28)),
                      const SizedBox(height: 6),
                      Text(
                        t['night_mode']!,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 3, color: Colors.white70),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        t['night_mode_subtitle']!,
                        style: const TextStyle(fontSize: 12, color: Colors.white38),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _HelpOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool filled;
  final VoidCallback onTap;

  const _HelpOption({required this.title, required this.subtitle, required this.filled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
        decoration: BoxDecoration(
          color: filled ? AppColors.primaryDeep : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: filled ? AppColors.primaryDeep : AppColors.textPrimary, width: 2),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 3, color: filled ? Colors.white : AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: filled ? Colors.white60 : AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}