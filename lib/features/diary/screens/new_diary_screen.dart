import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/diary_entry.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/diary_themes.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/constants/app_translations.dart';
import '../../../core/services/premium_service.dart';

class NewDiaryScreen extends StatefulWidget {
  final DiaryEntry? entry;

  const NewDiaryScreen({super.key, this.entry});

  @override
  State<NewDiaryScreen> createState() => _NewDiaryScreenState();
}

class _NewDiaryScreenState extends State<NewDiaryScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  String _selectedEmoji = '';
  String _selectedLabel = '';
  Color _paperColor = Colors.white;
  String? _selectedThemeId;
  int _selectedCategoryIndex = 0;
  bool _isPremium = false;

  final List<Color> _paperColors = [
    Colors.white,
    const Color(0xFFEDE7F6),
    const Color(0xFFE3F2FD),
    const Color(0xFFE1F5FE),
    const Color(0xFFE8F5E9),
    const Color(0xFFE0F2F1),
    const Color(0xFFFFFDE7),
    const Color(0xFFFFF3E0),
    const Color(0xFFFCE4EC),
    const Color(0xFFFFEBEE),
    const Color(0xFFECEFF1),
  ];

  List<Map<String, dynamic>> _buildCategories(Map<String, String> t) => [
    {'label': t['theme_color']!, 'category': null},
    {'label': t['theme_serene']!, 'category': DiaryThemeCategory.sereno},
    {'label': t['theme_dark']!, 'category': DiaryThemeCategory.oscuro},
    {'label': t['theme_warm']!, 'category': DiaryThemeCategory.calido},
    {'label': t['theme_natural']!, 'category': DiaryThemeCategory.natural},
    {'label': '👑 Premium', 'category': DiaryThemeCategory.premium},
  ];

  List<Map<String, String>> _buildEmojis(Map<String, String> t) => [
    {'emoji': '😊', 'label': t['emoji_happy']!},
    {'emoji': '🥰', 'label': t['emoji_loving']!},
    {'emoji': '🤩', 'label': t['emoji_excited']!},
    {'emoji': '😌', 'label': t['emoji_calm']!},
    {'emoji': '🥳', 'label': t['emoji_celebrating']!},
    {'emoji': '😇', 'label': t['emoji_grateful']!},
    {'emoji': '🤔', 'label': t['emoji_thoughtful']!},
    {'emoji': '😮', 'label': t['emoji_surprised']!},
    {'emoji': '😎', 'label': t['emoji_confident']!},
    {'emoji': '😐', 'label': t['emoji_neutral']!},
    {'emoji': '😔', 'label': t['emoji_melancholic']!},
    {'emoji': '😢', 'label': t['emoji_sad']!},
    {'emoji': '😰', 'label': t['emoji_anxious']!},
    {'emoji': '😤', 'label': t['emoji_frustrated']!},
    {'emoji': '😠', 'label': t['emoji_angry']!},
    {'emoji': '🥺', 'label': t['emoji_vulnerable']!},
    {'emoji': '😴', 'label': t['emoji_exhausted']!},
    {'emoji': '🤒', 'label': t['emoji_sick']!},
    {'emoji': '💪', 'label': t['emoji_motivated']!},
    {'emoji': '🌧️', 'label': t['emoji_overwhelmed']!},
  ];

  List<String> _buildPrompts(Map<String, String> t) =>
      t['prompts']!.split('|');

  @override
  void initState() {
    super.initState();
    if (widget.entry != null) {
      _selectedEmoji = widget.entry!.emoji;
      _selectedLabel = widget.entry!.emojiLabel;
      _titleController.text = widget.entry!.title ?? '';
      _contentController.text = widget.entry!.content;
      _paperColor = widget.entry!.paperColor;
      _selectedThemeId = widget.entry!.themeId;
    }
    _loadPremium();
  }

  Future<void> _loadPremium() async {
    final premium = await PremiumService().isPremium();
    if (mounted) setState(() => _isPremium = premium);
  }

  void _showPremiumDialog(Map<String, String> t) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('👑 Premium'),
        content: Text(t['premium_required']!),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t['cancel']!,
                style:
                    const TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t['get_premium']!,
                style: const TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _showPrompts(BuildContext context, Map<String, String> t) {
    final prompts = _buildPrompts(t);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, scrollController) => Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              t['prompts_title']!,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryDeep,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              t['prompts_subtitle']!,
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                controller: scrollController,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16),
                itemCount: prompts.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      final current = _contentController.text;
                      if (current.isEmpty) {
                        _contentController.text =
                            prompts[index] + '\n\n';
                      } else {
                        _contentController.text = current +
                            '\n\n' +
                            prompts[index] +
                            '\n\n';
                      }
                      _contentController.selection =
                          TextSelection.fromPosition(
                        TextPosition(
                            offset:
                                _contentController.text.length),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(14),
                        border:
                            Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Text('✦',
                              style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              prompts[index],
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _save(Map<String, String> t) {
    if (_selectedEmoji.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t['diary_select_emoji']!)),
      );
      return;
    }
    if (_contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t['diary_write_something']!)),
      );
      return;
    }

    final entry = DiaryEntry(
      id: widget.entry?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      emoji: _selectedEmoji,
      emojiLabel: _selectedLabel,
      title: _titleController.text.trim().isEmpty
          ? null
          : _titleController.text.trim(),
      content: _contentController.text.trim(),
      createdAt: widget.entry?.createdAt ?? DateTime.now(),
      paperColor: _paperColor,
      themeId: _selectedThemeId,
    );

    Navigator.pop(context, entry);
  }

  Color get _textColor {
    if (_selectedThemeId != null) {
      final theme = DiaryThemes.findById(_selectedThemeId!);
      if (theme != null) return theme.textColor;
    }
    return AppColors.textPrimary;
  }

  Color get _fieldColor {
    if (_selectedThemeId != null) {
      final theme = DiaryThemes.findById(_selectedThemeId!);
      if (theme != null) return theme.textFieldColor;
    }
    return Colors.white.withOpacity(0.7);
  }

  Widget _buildBackground({required Widget child}) {
    if (_selectedThemeId != null) {
      final theme = DiaryThemes.findById(_selectedThemeId!);
      if (theme != null) {
        if (theme.assetImage != null) {
          return Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                  image: AssetImage(theme.assetImage!),
                  fit: BoxFit.cover),
            ),
            child: child,
          );
        }
        return Container(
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
    }
    return Container(color: _paperColor, child: child);
  }

  @override
  Widget build(BuildContext context) {
    final t = appTranslations[
            context.watch<LanguageProvider>().locale.languageCode] ??
        appTranslations['es']!;
    final isEditing = widget.entry != null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEditing ? t['edit_entry']! : t['new_entry']!,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () => _save(t),
            child: Text(
              t['save']!,
              style: const TextStyle(
                  color: AppColors.gold,
                  fontWeight: FontWeight.bold,
                  fontSize: 16),
            ),
          ),
        ],
      ),
      body: _buildBackground(child: _buildBody(t)),
    );
  }

  Widget _buildBody(Map<String, String> t) {
    final categories = _buildCategories(t);
    final emojis = _buildEmojis(t);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t['how_do_you_feel']!,
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _textColor),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: emojis.length,
              itemBuilder: (context, index) {
                final emoji = emojis[index]['emoji']!;
                final label = emojis[index]['label']!;
                final isSelected = _selectedEmoji == emoji;
                return GestureDetector(
                  onTap: () => setState(() {
                    _selectedEmoji = emoji;
                    _selectedLabel = label;
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 10),
                    width: 64,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.border,
                        width: 2,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                  color: AppColors.primary
                                      .withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2))
                            ]
                          : [],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(emoji,
                            style:
                                const TextStyle(fontSize: 24)),
                        const SizedBox(height: 4),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : _textColor.withOpacity(0.6),
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => _showPrompts(context, t),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Text('💡',
                      style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 10),
                  Text(
                    t['dont_know_what_to_write']!,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary),
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      size: 12, color: AppColors.textMuted),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            t['theme']!,
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _textColor),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final isSelected = _selectedCategoryIndex == index;
                return GestureDetector(
                  onTap: () {
                    if (categories[index]['category'] ==
                            DiaryThemeCategory.premium &&
                        !_isPremium) {
                      _showPremiumDialog(t);
                      return;
                    }
                    setState(() => _selectedCategoryIndex = index);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border),
                    ),
                    child: Text(
                      categories[index]['label'],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? Colors.white
                            : AppColors.primary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          if (_selectedCategoryIndex == 0)
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _paperColors.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final color = _paperColors[index];
                  final isSelected =
                      _paperColor == color && _selectedThemeId == null;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _paperColor = color;
                      _selectedThemeId = null;
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                          width: isSelected ? 3 : 1.5,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                    color: AppColors.primary
                                        .withOpacity(0.3),
                                    blurRadius: 8)
                              ]
                            : [],
                      ),
                      child: isSelected
                          ? const Icon(Icons.check,
                              color: AppColors.primary, size: 18)
                          : null,
                    ),
                  );
                },
              ),
            )
          else
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: DiaryThemes.byCategory(
                    categories[_selectedCategoryIndex]['category']).length,
                itemBuilder: (context, index) {
                  final theme = DiaryThemes.byCategory(
                      categories[_selectedCategoryIndex]['category'])[index];
                  final isSelected = _selectedThemeId == theme.id;
                  return GestureDetector(
                    onTap: () {
                      if (theme.isPremium && !_isPremium) {
                        _showPremiumDialog(t);
                        return;
                      }
                      setState(() => _selectedThemeId = theme.id);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 10),
                      width: 64,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                          width: isSelected ? 3 : 1.5,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                    color: AppColors.primary
                                        .withOpacity(0.3),
                                    blurRadius: 8)
                              ]
                            : [],
                        image: theme.assetImage != null
                            ? DecorationImage(
                                image: AssetImage(theme.assetImage!),
                                fit: BoxFit.cover)
                            : null,
                        gradient: theme.assetImage == null
                            ? LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: theme.colors)
                            : null,
                      ),
                      child: Stack(
                        children: [
                          if (isSelected)
                            const Center(
                                child: Icon(Icons.check,
                                    color: Colors.white, size: 20)),
                          if (theme.isPremium && !_isPremium)
                            const Positioned(
                              bottom: 4,
                              right: 4,
                              child: Text('👑',
                                  style: TextStyle(fontSize: 10)),
                            ),
                          Positioned(
                            bottom: 4,
                            left: 0,
                            right: theme.isPremium ? 16 : 0,
                            child: Text(
                              theme.name
                                  .replaceAll(' ✨', '')
                                  .replaceAll('👑 ', ''),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: theme.textColor
                                      .withOpacity(0.8)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 24),
          Text(
            t['title_optional']!,
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: _textColor),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _titleController,
            style: TextStyle(color: _textColor),
            decoration: InputDecoration(
              hintText: t['title_hint']!,
              hintStyle:
                  TextStyle(color: _textColor.withOpacity(0.5)),
              filled: true,
              fillColor: _fieldColor,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppColors.border)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppColors.border)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                      color: AppColors.primary, width: 2)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            t['write_about_day']!,
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: _textColor),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _contentController,
            maxLines: 12,
            style: TextStyle(color: _textColor),
            decoration: InputDecoration(
              hintText: t['content_hint']!,
              hintStyle:
                  TextStyle(color: _textColor.withOpacity(0.5)),
              filled: true,
              fillColor: _fieldColor,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppColors.border)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppColors.border)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                      color: AppColors.primary, width: 2)),
            ),
          ),
        ],
      ),
    );
  }
}