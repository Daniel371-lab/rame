import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/constants/app_translations.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = appTranslations[context.watch<LanguageProvider>().locale.languageCode] ?? appTranslations['es']!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(t['about']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Spacer(),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFF3E8FF), Color(0xFFFAF5FF)],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  const Text(
                    'RAMÉ',
                    style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppColors.gold, letterSpacing: 10),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t['app_subtitle']!,
                    style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, letterSpacing: 2),
                  ),
                  const SizedBox(height: 24),
                  Container(height: 1, color: AppColors.border),
                  const SizedBox(height: 24),
                  _InfoRow(label: t['version']!, value: '1.0.0'),
                  const SizedBox(height: 12),
                  _InfoRow(label: t['developed_by']!, value: 'JPLABS'),
                  const SizedBox(height: 12),
                  _InfoRow(label: t['contact']!, value: 'jplabscreator@gmail.com'),
                ],
              ),
            ),
            const Spacer(),Image.asset(
              'assets/images/ramelogo.webp',
              width: 60,
              height: 60,
            ),
            const SizedBox(height: 12),
            Text(t['made_with_love']!, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primaryDeep)),
      ],
    );
  }
}