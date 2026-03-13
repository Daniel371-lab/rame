import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class RefugeScreen extends StatefulWidget {
  const RefugeScreen({super.key});

  @override
  State<RefugeScreen> createState() => _RefugeScreenState();
}

class _RefugeScreenState extends State<RefugeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  String? _selectedFeeling;
  bool _isRunning = false;

  final List<Map<String, String>> _feelings = [
    {'label': 'Tristeza', 'emoji': '😢'},
    {'label': 'Vacío', 'emoji': '😶'},
    {'label': 'Bloqueo', 'emoji': '🧱'},
    {'label': 'Soledad', 'emoji': '🌧️'},
    {'label': 'Agotado', 'emoji': '😴'},
    {'label': 'Perdido', 'emoji': '🌫️'},
  ];

  final Map<String, String> _phrases = {
    'Tristeza': 'Está bien sentir tristeza.\nEstá bien no estar bien.',
    'Vacío': 'Este momento pasará.\nNo estás solo.',
    'Bloqueo': 'Respirá.\nEl camino se abre de a poco.',
    'Soledad': 'Estás acompañado\nen este momento.',
    'Agotado': 'Tu cuerpo pide descanso.\nEscuchalo.',
    'Perdido': 'No necesitás tener todo claro.\nSolo respirá.',
  };

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _animation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _controller.reverse();
      } else if (status == AnimationStatus.dismissed) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _start(String feeling) {
    setState(() {
      _selectedFeeling = feeling;
      _isRunning = true;
    });
    _controller.forward();
  }

  void _stop() {
    _controller.stop();
    setState(() {
      _isRunning = false;
      _selectedFeeling = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () {
            _stop();
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _isRunning ? _buildRunning() : _buildSelection(),
      ),
    );
  }

  Widget _buildSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(
          child: Text(
            'R E F U G I O',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 6,
              color: AppColors.gold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            '¿Qué estás sintiendo?',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 40),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.2,
          ),
          itemCount: _feelings.length,
          itemBuilder: (context, index) {
            final feeling = _feelings[index];
            return GestureDetector(
              onTap: () => _start(feeling['label']!),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(feeling['emoji']!,
                        style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    Text(
                      feeling['label']!,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRunning() {
    final phrase = _phrases[_selectedFeeling] ?? '';
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _selectedFeeling ?? '',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryDeep,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 48),
        AnimatedBuilder(
          animation: _animation,
          builder: (context, _) {
            return Transform.scale(
              scale: _animation.value,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withOpacity(0.12),
                  border: Border.all(
                    color: AppColors.primary,
                    width: 3,
                  ),
                ),
                child: Center(
                  child: Text(
                    _selectedFeeling ?? '',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 48),
        Text(
          phrase,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            color: AppColors.textSecondary,
            height: 1.8,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 48),
        GestureDetector(
          onTap: _stop,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Text(
              'Ya estoy mejor',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ],
    );
  }
}