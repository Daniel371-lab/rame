import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/constants/app_translations.dart';
import '../../../core/services/premium_service.dart';

class PetScreen extends StatefulWidget {
  const PetScreen({super.key});

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen> {
  String? _selectedPet;
  bool _isPremium = false;

  List<Map<String, dynamic>> _buildPets(Map<String, String> t) => [
    {'id': 'perro', 'name': t['pet_dog']!, 'premium': false},
    {'id': 'gato', 'name': t['pet_cat']!, 'premium': false},
    {'id': 'panda', 'name': t['pet_panda']!, 'premium': true},
    {'id': 'tortuga', 'name': t['pet_turtle']!, 'premium': true},
    {'id': 'buho', 'name': t['pet_owl']!, 'premium': true},
    {'id': 'cuervo', 'name': t['pet_crow']!, 'premium': true},
    {'id': 'mono', 'name': t['pet_monkey']!, 'premium': true},
    {'id': 'oso', 'name': t['pet_bear']!, 'premium': true},
    {'id': 'pinguino', 'name': t['pet_penguin']!, 'premium': true},
    {'id': 'robot', 'name': t['pet_robot']!, 'premium': true},
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final premium = await PremiumService().isPremium();
      if (mounted) {
        setState(() {
          _selectedPet = prefs.getString('selected_pet');
          _isPremium = premium;
        });
      }
    } catch (e) {
      debugPrint('PetScreen load error: $e');
    }
  }

  Future<void> _selectPet(String petId, bool isPremiumPet, Map<String, String> t) async {
    if (isPremiumPet && !_isPremium) {
      _showPremiumDialog(t);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    if (_selectedPet == petId) {
      await prefs.remove('selected_pet');
      if (mounted) setState(() => _selectedPet = null);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t['pet_deselected']!)),
        );
      }
      return;
    }
    await prefs.setString('selected_pet', petId);
    if (mounted) setState(() => _selectedPet = petId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t['pet_selected']!)),
      );
    }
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
                style: const TextStyle(color: AppColors.textMuted)),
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
  Widget build(BuildContext context) {
    try {
      final t = appTranslations[
              context.watch<LanguageProvider>().locale.languageCode] ??
          appTranslations['es']!;
      final pets = _buildPets(t);

      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(t['my_pet']!,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t['pet_subtitle']!,
                style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                    height: 1.5),
              ),
              const SizedBox(height: 20),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.85,
                padding: EdgeInsets.zero,
                children: pets.map((pet) {
                  final isSelected = _selectedPet == pet['id'];
                  final isPremiumPet = pet['premium'] as bool;
                  final isLocked = isPremiumPet && !_isPremium;

                  return GestureDetector(
                    onTap: () => _selectPet(pet['id'], isPremiumPet, t),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withOpacity(0.1)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : isLocked
                                  ? AppColors.gold.withOpacity(0.3)
                                  : AppColors.border,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Column(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Lottie.asset(
                                    'assets/pets/${pet['id']}.json',
                                    fit: BoxFit.contain,
                                    frameBuilder:
                                        (context, child, composition) {
                                      if (composition == null) {
                                        return Center(
                                          child: Text(
                                            pet['id'] == 'perro'
                                                ? '🐶'
                                                : pet['id'] == 'gato'
                                                    ? '🐱'
                                                    : pet['id'] == 'panda'
                                                        ? '🐼'
                                                        : pet['id'] ==
                                                                'tortuga'
                                                            ? '🐢'
                                                            : pet['id'] ==
                                                                    'buho'
                                                                ? '🦉'
                                                                : pet['id'] ==
                                                                        'cuervo'
                                                                    ? '🐦'
                                                                    : pet['id'] ==
                                                                            'mono'
                                                                        ? '🐒'
                                                                        : pet['id'] ==
                                                                                'oso'
                                                                            ? '🐻'
                                                                            : pet['id'] ==
                                                                                    'pinguino'
                                                                                ? '🐧'
                                                                                : '🤖',
                                            style: const TextStyle(
                                                fontSize: 36),
                                          ),
                                        );
                                      }
                                      return child;
                                    },
                                  ),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 12),
                                child: Text(
                                  pet['name'],
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (isLocked)
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.gold.withOpacity(0.15),
                                  borderRadius:
                                      BorderRadius.circular(8),
                                ),
                                child: const Text('👑',
                                    style: TextStyle(fontSize: 12)),
                              ),
                            ),
                          if (isSelected)
                            const Positioned(
                              top: 8,
                              left: 8,
                              child: Icon(Icons.check_circle_rounded,
                                  color: AppColors.primary, size: 20),
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text('Mascotas',
              style: TextStyle(color: Colors.white)),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Error: $e',
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ),
        ),
      );
    }
  }
}