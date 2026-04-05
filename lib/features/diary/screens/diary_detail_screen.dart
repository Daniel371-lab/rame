import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/diary_entry.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/diary_themes.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/constants/app_translations.dart';

class DiaryDetailScreen extends StatelessWidget {
  final DiaryEntry entry;

  const DiaryDetailScreen({super.key, required this.entry});

  String _formatDate(DateTime date, Map<String, String> t) {
    final months = t['months_long']!.split(',');
    final days = t['days_long']!.split(',');
    return '${days[date.weekday - 1]}, ${date.day} ${t['of']!} ${months[date.month - 1]} ${t['of']!} ${date.year} · ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildBackground({required Widget child, required DiaryTheme? theme, required Color bgColor}) {
    if (theme != null) {
      if (theme.assetImage != null) {
        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(theme.assetImage!),
              fit: BoxFit.cover,
            ),
          ),
          child: child,
        );
      }
      return Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: theme.colors,
          ),
        ),
        child: child,
      );
    }
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: bgColor,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = appTranslations[context.watch<LanguageProvider>().locale.languageCode] ?? appTranslations['es']!;

    final theme = entry.themeId != null ? DiaryThemes.findById(entry.themeId!) : null;
    final bgColor = theme != null ? theme.colors.first : entry.paperColor;
    final textColor = theme != null ? theme.textColor : AppColors.textPrimary;
    final cardColor = theme != null ? theme.textFieldColor.withOpacity(0.5) : const Color(0xFFF3E8FF);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          t['my_diary']!,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: _buildBackground(
        theme: theme,
        bgColor: bgColor,
        child: _buildContent(textColor, cardColor, t),
      ),
    );
  }

  Widget _buildContent(Color textColor, Color cardColor, Map<String, String> t) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: textColor.withOpacity(0.15)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: textColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(entry.emoji, style: const TextStyle(fontSize: 28)),
                          Text(
                            entry.emojiLabel,
                            style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: textColor),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.displayTitle,
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatDate(entry.createdAt, t),
                            style: TextStyle(fontSize: 11, color: textColor.withOpacity(0.6)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Divider(color: textColor.withOpacity(0.2)),
                const SizedBox(height: 20),
                Text(
                  entry.content,
                  style: TextStyle(fontSize: 15, color: textColor, height: 1.7),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}