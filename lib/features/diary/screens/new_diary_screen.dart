import 'package:flutter/material.dart';
import '../models/diary_entry.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/diary_themes.dart';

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

  final List<Map<String, dynamic>> _categories = [
    {'label': 'Color', 'category': null},
    {'label': 'Sereno', 'category': DiaryThemeCategory.sereno},
    {'label': 'Oscuro', 'category': DiaryThemeCategory.oscuro},
    {'label': 'Cálido', 'category': DiaryThemeCategory.calido},
    {'label': 'Natural', 'category': DiaryThemeCategory.natural},
    {'label': '👑 Premium', 'category': DiaryThemeCategory.premium},
  ];

  final List<Map<String, String>> _emojis = [
    {'emoji': '😊', 'label': 'Feliz'},
    {'emoji': '🥰', 'label': 'Amoroso'},
    {'emoji': '🤩', 'label': 'Emocionado'},
    {'emoji': '😌', 'label': 'En calma'},
    {'emoji': '🥳', 'label': 'Celebrando'},
    {'emoji': '😇', 'label': 'Agradecido'},
    {'emoji': '🤔', 'label': 'Pensativo'},
    {'emoji': '😮', 'label': 'Sorprendido'},
    {'emoji': '😎', 'label': 'Seguro'},
    {'emoji': '😐', 'label': 'Neutral'},
    {'emoji': '😔', 'label': 'Melancólico'},
    {'emoji': '😢', 'label': 'Triste'},
    {'emoji': '😰', 'label': 'Ansioso'},
    {'emoji': '😤', 'label': 'Frustrado'},
    {'emoji': '😠', 'label': 'Enojado'},
    {'emoji': '🥺', 'label': 'Vulnerable'},
    {'emoji': '😴', 'label': 'Agotado'},
    {'emoji': '🤒', 'label': 'Enfermo'},
    {'emoji': '💪', 'label': 'Motivado'},
    {'emoji': '🌧️', 'label': 'Abrumado'},
  ];

  final List<String> _prompts = [
    '¿Qué fue lo mejor que te pasó hoy?',
    '¿Qué te preocupa en este momento?',
    '¿Qué aprendiste hoy?',
    '¿A quién querés agradecer hoy?',
    '¿Qué te gustaría soltar?',
    '¿Qué te hizo sonreír hoy?',
    '¿Qué harías diferente si pudieras?',
    '¿Cómo describís tu energía hoy?',
    '¿Qué te desafió hoy?',
    '¿Qué momento de hoy querés recordar?',
    '¿Qué necesitás escuchar hoy?',
    '¿Qué te costó trabajo hoy?',
    '¿De qué te sentís orgulloso hoy?',
    '¿Qué querés lograr mañana?',
    '¿Cómo te trataste a vos mismo hoy?',
  ];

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
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _showPrompts(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
            const Text(
              '💡 Preguntas para inspirarte',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryDeep,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tocá una para agregarla a tu diario',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _prompts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      final current = _contentController.text;
                      if (current.isEmpty) {
                        _contentController.text =
                            _prompts[index] + '\n\n';
                      } else {
                        _contentController.text =
                            current + '\n\n' + _prompts[index] + '\n\n';
                      }
                      _contentController.selection =
                          TextSelection.fromPosition(
                        TextPosition(
                            offset: _contentController.text.length),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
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
                              _prompts[index],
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

  void _save() {
    if (_selectedEmoji.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccioná cómo te sentís hoy')),
      );
      return;
    }
    if (_contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribí algo en tu diario')),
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
                fit: BoxFit.cover,
              ),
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
    final isEditing = widget.entry != null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEditing ? 'Editar entrada' : 'Nueva entrada',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              'Guardar',
              style: TextStyle(
                color: AppColors.gold,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: _buildBackground(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '¿Cómo te sentís hoy?',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _textColor,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _emojis.length,
              itemBuilder: (context, index) {
                final emoji = _emojis[index]['emoji']!;
                final label = _emojis[index]['label']!;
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
                                color: AppColors.primary.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              )
                            ]
                          : [],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(emoji,
                            style: const TextStyle(fontSize: 24)),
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
            onTap: () => _showPrompts(context),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                children: [
                  Text('💡', style: TextStyle(fontSize: 16)),
                  SizedBox(width: 10),
                  Text(
                    '¿No sabés qué escribir?',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  Spacer(),
                  Icon(Icons.arrow_forward_ios_rounded,
                      size: 12, color: AppColors.textMuted),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Tema',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _textColor,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final isSelected = _selectedCategoryIndex == index;
                return GestureDetector(
                  onTap: () =>
                      setState(() => _selectedCategoryIndex = index),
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
                            : AppColors.border,
                      ),
                    ),
                    child: Text(
                      _categories[index]['label'],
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
                separatorBuilder: (_, __) => const SizedBox(width: 10),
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
                                  color:
                                      AppColors.primary.withOpacity(0.3),
                                  blurRadius: 8,
                                )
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
                        _categories[_selectedCategoryIndex]['category'])
                    .length,
                itemBuilder: (context, index) {
                  final theme = DiaryThemes.byCategory(
                      _categories[_selectedCategoryIndex]
                          ['category'])[index];
                  final isSelected = _selectedThemeId == theme.id;
                  return GestureDetector(
                    onTap: () {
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
                                  color:
                                      AppColors.primary.withOpacity(0.3),
                                  blurRadius: 8,
                                )
                              ]
                            : [],
                        image: theme.assetImage != null
                            ? DecorationImage(
                                image: AssetImage(theme.assetImage!),
                                fit: BoxFit.cover,
                              )
                            : null,
                        gradient: theme.assetImage == null
                            ? LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: theme.colors,
                              )
                            : null,
                      ),
                      child: Stack(
                        children: [
                          if (isSelected)
                            const Center(
                              child: Icon(Icons.check,
                                  color: Colors.white, size: 20),
                            ),
                          if (theme.isPremium)
                            const Positioned(
                              bottom: 4,
                              right: 4,
                              child: Text('👑',
                                  style: TextStyle(fontSize: 12)),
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
                                color: theme.textColor.withOpacity(0.8),
                              ),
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
            'Título (opcional)',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: _textColor,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _titleController,
            style: TextStyle(color: _textColor),
            decoration: InputDecoration(
              hintText: 'Dale un nombre a esta entrada...',
              hintStyle: TextStyle(color: _textColor.withOpacity(0.5)),
              filled: true,
              fillColor: _fieldColor,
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
                borderSide: const BorderSide(
                    color: AppColors.primary, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Escribí sobre tu día',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: _textColor,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _contentController,
            maxLines: 12,
            style: TextStyle(color: _textColor),
            decoration: InputDecoration(
              hintText: 'Contá cómo fue tu día...',
              hintStyle: TextStyle(color: _textColor.withOpacity(0.5)),
              filled: true,
              fillColor: _fieldColor,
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
                borderSide: const BorderSide(
                    color: AppColors.primary, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}