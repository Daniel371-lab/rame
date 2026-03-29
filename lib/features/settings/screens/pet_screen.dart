import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_theme.dart';

class PetScreen extends StatefulWidget {
  const PetScreen({super.key});

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen> {
  String? _selectedPet;

  final List<Map<String, dynamic>> _pets = [
    {'id': 'perro', 'name': 'Perro', 'emoji': '🐶', 'premium': false},
    {'id': 'gato', 'name': 'Gato', 'emoji': '🐱', 'premium': false},
    {'id': 'panda', 'name': 'Panda', 'emoji': '🐼', 'premium': true},
    {'id': 'tortuga', 'name': 'Tortuga', 'emoji': '🐢', 'premium': true},
    {'id': 'buho', 'name': 'Búho', 'emoji': '🦉', 'premium': true},
    {'id': 'cuervo', 'name': 'Cuervo', 'emoji': '🐦', 'premium': true},
    {'id': 'mono', 'name': 'Mono', 'emoji': '🐒', 'premium': true},
    {'id': 'oso', 'name': 'Oso', 'emoji': '🐻', 'premium': true},
    {'id': 'pinguino', 'name': 'Pingüino', 'emoji': '🐧', 'premium': true},
    {'id': 'robot', 'name': 'Robot', 'emoji': '🤖', 'premium': true},
  ];

  @override
  void initState() {
    super.initState();
    _loadSelectedPet();
  }

  Future<void> _loadSelectedPet() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _selectedPet = prefs.getString('selected_pet'));
  }

  Future<void> _selectPet(String petId, bool isPremium) async {
    final prefs = await SharedPreferences.getInstance();
    if (_selectedPet == petId) {
      await prefs.remove('selected_pet');
      setState(() => _selectedPet = null);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mascota deseleccionada')),
        );
      }
      return;
    }
    await prefs.setString('selected_pet', petId);
    setState(() => _selectedPet = petId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('¡Mascota seleccionada! ')),
      );
    }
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
          'Mi mascota',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_selectedPet != null) ...[
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary,
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: Lottie.asset(
                          'assets/pets/$_selectedPet.json',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _pets.firstWhere(
                              (p) => p['id'] == _selectedPet)['name'] ??
                          '',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tu compañero actual',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
            const Text(
              'ELEGÍ TU COMPAÑERO',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.textMuted,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.9,
              ),
              itemCount: _pets.length,
              itemBuilder: (context, index) {
                final pet = _pets[index];
                final isSelected = _selectedPet == pet['id'];
                final isPremium = pet['premium'] as bool;

                return GestureDetector(
                  onTap: () =>
                      _selectPet(pet['id'], isPremium),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryLight
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.border,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: isPremium
                                    ? ColorFiltered(
                                        colorFilter:
                                            const ColorFilter.matrix([
                                          0.2126, 0.7152, 0.0722, 0, 0,
                                          0.2126, 0.7152, 0.0722, 0, 0,
                                          0.2126, 0.7152, 0.0722, 0, 0,
                                          0, 0, 0, 1, 0,
                                        ]),
                                        child: Lottie.asset(
                                          'assets/pets/${pet['id']}.json',
                                          fit: BoxFit.contain,
                                        ),
                                      )
                                    : Lottie.asset(
                                        'assets/pets/${pet['id']}.json',
                                        fit: BoxFit.contain,
                                      ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                pet['name'],
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (isPremium)
                          const Positioned(
                            top: 8,
                            right: 8,
                            child: Text('👑',
                                style: TextStyle(fontSize: 16)),
                          ),
                        if (isSelected)
                          const Positioned(
                            top: 8,
                            left: 8,
                            child: Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}