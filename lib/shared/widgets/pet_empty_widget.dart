import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';

class PetEmptyWidget extends StatefulWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const PetEmptyWidget({
    super.key,
    required this.emoji,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  State<PetEmptyWidget> createState() => _PetEmptyWidgetState();
}

class _PetEmptyWidgetState extends State<PetEmptyWidget> {
  String? _selectedPet;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadPet();
  }

  Future<void> _loadPet() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedPet = prefs.getString('selected_pet');
      _loaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const SizedBox();

    return GestureDetector(
      onTap: widget.onTap,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_selectedPet != null) ...[
              SizedBox(
                width: 120,
                height: 120,
                child: Lottie.asset(
                  'assets/pets/$_selectedPet.json',
                  fit: BoxFit.contain,
                ),
              ),
            ] else ...[
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Center(
                  child: Text(widget.emoji,
                      style: const TextStyle(fontSize: 40)),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              widget.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryDeep,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}