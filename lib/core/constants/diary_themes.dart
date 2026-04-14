import 'package:flutter/material.dart';

enum DiaryThemeCategory { sereno, oscuro, calido, natural, premium }

class DiaryTheme {
  final String id;
  final String name;
  final DiaryThemeCategory category;
  final List<Color> colors;
  final Color textColor;
  final Color textFieldColor;
  final bool isPremium;
  final String? assetImage;

  const DiaryTheme({
    required this.id,
    required this.name,
    required this.category,
    required this.colors,
    required this.textColor,
    required this.textFieldColor,
    this.isPremium = false,
    this.assetImage,
  });
}

class DiaryThemes {
  static const List<DiaryTheme> all = [
    // SERENO
    DiaryTheme(
      id: 'lavanda',
      name: 'Lavanda',
      category: DiaryThemeCategory.sereno,
      colors: [Color(0xFFEDE7F6), Color(0xFFD1C4E9)],
      textColor: Color(0xFF4A148C),
      textFieldColor: Color(0xFFF3E5F5),
    ),
    DiaryTheme(
      id: 'cielo',
      name: 'Cielo',
      category: DiaryThemeCategory.sereno,
      colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
      textColor: Color(0xFF0D47A1),
      textFieldColor: Color(0xFFE8F5E9),
    ),
    DiaryTheme(
      id: 'menta',
      name: 'Menta',
      category: DiaryThemeCategory.sereno,
      colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
      textColor: Color(0xFF1B5E20),
      textFieldColor: Color(0xFFF1F8E9),
    ),
    DiaryTheme(
      id: 'niebla',
      name: 'Niebla',
      category: DiaryThemeCategory.sereno,
      colors: [Color(0xFFECEFF1), Color(0xFFCFD8DC)],
      textColor: Color(0xFF263238),
      textFieldColor: Color(0xFFF5F5F5),
    ),
    DiaryTheme(
      id: 'aurora',
      name: 'Aurora',
      category: DiaryThemeCategory.sereno,
      colors: [Color(0xFFE0F7FA), Color(0xFFB2EBF2)],
      textColor: Color(0xFF006064),
      textFieldColor: Color(0xFFE0F2F1),
    ),
    // OSCURO
    DiaryTheme(
      id: 'noche',
      name: 'Noche',
      category: DiaryThemeCategory.oscuro,
      colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
      textColor: Color(0xFFE8EAF6),
      textFieldColor: Color(0xFF0F3460),
    ),
    DiaryTheme(
      id: 'carbon',
      name: 'Carbón',
      category: DiaryThemeCategory.oscuro,
      colors: [Color(0xFF212121), Color(0xFF424242)],
      textColor: Color(0xFFFFFFFF),
      textFieldColor: Color(0xFF616161),
    ),
    DiaryTheme(
      id: 'medianoche',
      name: 'Medianoche',
      category: DiaryThemeCategory.oscuro,
      colors: [Color(0xFF0A0A1A), Color(0xFF1A237E)],
      textColor: Color(0xFFB3E5FC),
      textFieldColor: Color(0xFF283593),
    ),
    // CÁLIDO
    DiaryTheme(
      id: 'coral',
      name: 'Coral',
      category: DiaryThemeCategory.calido,
      colors: [Color(0xFFFFCDD2), Color(0xFFEF9A9A)],
      textColor: Color(0xFFB71C1C),
      textFieldColor: Color(0xFFFFF3E0),
    ),
    DiaryTheme(
      id: 'arena',
      name: 'Arena',
      category: DiaryThemeCategory.calido,
      colors: [Color(0xFFFFF8E1), Color(0xFFFFECB3)],
      textColor: Color(0xFF4E342E),
      textFieldColor: Color(0xFFFFFDE7),
    ),
    DiaryTheme(
      id: 'rosa',
      name: 'Rosa',
      category: DiaryThemeCategory.calido,
      colors: [Color(0xFFFCE4EC), Color(0xFFF8BBD0)],
      textColor: Color(0xFF880E4F),
      textFieldColor: Color(0xFFFFF0F5),
    ),
    // NATURAL
    DiaryTheme(
      id: 'jade',
      name: 'Jade',
      category: DiaryThemeCategory.natural,
      colors: [Color(0xFFE0F2F1), Color(0xFFB2DFDB)],
      textColor: Color(0xFF004D40),
      textFieldColor: Color(0xFFF1F8E9),
    ),
    DiaryTheme(
      id: 'tierra',
      name: 'Tierra',
      category: DiaryThemeCategory.natural,
      colors: [Color(0xFFEFEBE9), Color(0xFFD7CCC8)],
      textColor: Color(0xFF3E2723),
      textFieldColor: Color(0xFFFAF8F5),
    ),
    DiaryTheme(
      id: 'oliva',
      name: 'Oliva',
      category: DiaryThemeCategory.natural,
      colors: [Color(0xFFF9FBE7), Color(0xFFF0F4C3)],
      textColor: Color(0xFF33691E),
      textFieldColor: Color(0xFFF1F8E9),
    ),
    // PREMIUM
    DiaryTheme(
      id: 'premium_cosmos',
      name: 'Cosmos',
      category: DiaryThemeCategory.premium,
      colors: [Color(0xFF0D0D0D), Color(0xFF1A0533)],
      textColor: Color(0xFFE1BEE7),
      textFieldColor: Color(0x4412005E),
      isPremium: true,
      assetImage: 'assets/diary_themes/cosmos.webp',
    ),
    DiaryTheme(
      id: 'premium_auroraboreal',
      name: 'Aurora Boreal',
      category: DiaryThemeCategory.premium,
      colors: [Color(0xFF004D40), Color(0xFF00BCD4)],
      textColor: Color(0xFFE0F7FA),
      textFieldColor: Color(0x4400695C),
      isPremium: true,
      assetImage: 'assets/diary_themes/auroraboreal.webp',
    ),
    DiaryTheme(
      id: 'premium_sunset',
      name: 'Sunset',
      category: DiaryThemeCategory.premium,
      colors: [Color(0xFF6A1B9A), Color(0xFFE91E63)],
      textColor: Color(0xFFFCE4EC),
      textFieldColor: Color(0x44880E4F),
      isPremium: true,
      assetImage: 'assets/diary_themes/sunset.webp',
    ),
    DiaryTheme(
      id: 'premium_atardecer',
      name: 'Atardecer',
      category: DiaryThemeCategory.premium,
      colors: [Color(0xFFFF8A65), Color(0xFFFFCC02)],
      textColor: Color(0xFF4E342E),
      textFieldColor: Color(0x44FFF8E1),
      isPremium: true,
      assetImage: 'assets/diary_themes/atardecer.webp',
    ),
    DiaryTheme(
      id: 'premium_bosque',
      name: 'Bosque',
      category: DiaryThemeCategory.premium,
      colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
      textColor: Color(0xFFE8F5E9),
      textFieldColor: Color(0x44388E3C),
      isPremium: true,
      assetImage: 'assets/diary_themes/bosque.webp',
    ),
    DiaryTheme(
      id: 'premium_invierno',
      name: 'Invierno',
      category: DiaryThemeCategory.premium,
      colors: [Color(0xFFE3F2FD), Color(0xFF90CAF9)],
      textColor: Color(0xFF0D47A1),
      textFieldColor: Color(0x44BBDEFB),
      isPremium: true,
      assetImage: 'assets/diary_themes/invierno.webp',
    ),
    DiaryTheme(
      id: 'premium_minimalista',
      name: 'Minimalista',
      category: DiaryThemeCategory.premium,
      colors: [Color(0xFFFAFAFA), Color(0xFFEEEEEE)],
      textColor: Color(0xFF212121),
      textFieldColor: Color(0x44FFFFFF),
      isPremium: true,
      assetImage: 'assets/diary_themes/minimalista.webp',
    ),
    DiaryTheme(
      id: 'premium_otono',
      name: 'Otoño',
      category: DiaryThemeCategory.premium,
      colors: [Color(0xFFE65100), Color(0xFFFFB300)],
      textColor: Color(0xFF4E342E),
      textFieldColor: Color(0x44FFF8E1),
      isPremium: true,
      assetImage: 'assets/diary_themes/otono.webp',
    ),
    DiaryTheme(
      id: 'premium_pink',
      name: 'Pink',
      category: DiaryThemeCategory.premium,
      colors: [Color(0xFFFCE4EC), Color(0xFFF48FB1)],
      textColor: Color(0xFF880E4F),
      textFieldColor: Color(0x44FCE4EC),
      isPremium: true,
      assetImage: 'assets/diary_themes/Pink.webp',
    ),
    DiaryTheme(
      id: 'premium_skyline',
      name: 'Skyline',
      category: DiaryThemeCategory.premium,
      colors: [Color(0xFF0D0D0D), Color(0xFF1A237E)],
      textColor: Color(0xFFE8EAF6),
      textFieldColor: Color(0x441A237E),
      isPremium: true,
      assetImage: 'assets/diary_themes/skyline.webp',
    ),
    DiaryTheme(
      id: 'premium_acuarela',
      name: 'Acuarela',
      category: DiaryThemeCategory.premium,
      colors: [Color(0xFFE1F5FE), Color(0xFFF8BBD0)],
      textColor: Color(0xFF4A148C),
      textFieldColor: Color(0x44E1F5FE),
      isPremium: true,
      assetImage: 'assets/diary_themes/acuarela.webp',
    ),
    DiaryTheme(
      id: 'premium_vintage',
      name: 'Vintage',
      category: DiaryThemeCategory.premium,
      colors: [Color(0xFFEFEBE9), Color(0xFFD7CCC8)],
      textColor: Color(0xFF3E2723),
      textFieldColor: Color(0x44EFEBE9),
      isPremium: true,
      assetImage: 'assets/diary_themes/vintage.webp',
    ),
  ];

  static List<DiaryTheme> byCategory(DiaryThemeCategory category) =>
      all.where((t) => t.category == category).toList();

  static DiaryTheme? findById(String id) {
    try {
      return all.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }
}