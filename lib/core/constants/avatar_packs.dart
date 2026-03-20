class AvatarPack {
  final String id;
  final String name;
  final String style;
  final List<String> seeds;

  const AvatarPack({
    required this.id,
    required this.name,
    required this.style,
    required this.seeds,
  });

  String getUrl(String seed) {
    return 'https://api.dicebear.com/7.x/$style/png?seed=$seed&size=200';
  }
}

class AvatarPacks {
  static const List<AvatarPack> all = [
    AvatarPack(
      id: 'thumbs',
      name: 'Pulgares',
      style: 'thumbs',
      seeds: [
        'Luna', 'Sol', 'Estrella', 'Cielo', 'Mar',
        'Viento', 'Fuego', 'Tierra', 'Nube', 'Rio',
        'Bosque', 'Montana', 'Lago', 'Desierto', 'Isla',
      ],
    ),
    AvatarPack(
      id: 'bottts',
      name: 'Robots',
      style: 'bottts',
      seeds: [
        'R2D2', 'Wall-E', 'Bender', 'HAL', 'EVE',
        'Optimus', 'Mega', 'Terminator', 'Jarvis', 'Data',
        'C3PO', 'Baymax', 'Gundam', 'Voltron', 'Astro',
      ],
    ),
    AvatarPack(
      id: 'fun-emoji',
      name: 'Emoji',
      style: 'fun-emoji',
      seeds: [
        'Alegria', 'Amor', 'Fiesta', 'Calma', 'Fuerza',
        'Paz', 'Energia', 'Zen', 'Flow', 'Vibe',
        'Chill', 'Hype', 'Mood', 'Aura', 'Soul',
      ],
    ),
  ];

  static AvatarPack? findById(String id) {
    try {
      return all.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}