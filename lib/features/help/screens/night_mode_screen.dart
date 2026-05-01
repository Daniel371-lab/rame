import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/constants/app_translations.dart';
import '../../../core/services/premium_service.dart';

class NightModeScreen extends StatefulWidget {
  const NightModeScreen({super.key});

  @override
  State<NightModeScreen> createState() => _NightModeScreenState();
}

class _NightModeScreenState extends State<NightModeScreen> with TickerProviderStateMixin {
  final _player = AudioPlayer();
  String? _selectedSound;
  bool _isPlaying = false;
  int? _timerMinutes;
  int _timerSecondsLeft = 0;
  bool _timerRunning = false;
  String? _selectedPet;
  bool _isPremium = false;

  late AnimationController _starsController;
  late AnimationController _moonController;
  late Animation<double> _moonAnimation;
  late String _affirmation;

  List<Map<String, dynamic>> _buildSounds(Map<String, String> t) => [
    {'id': 'aireacond', 'label': t['sound_ac']!, 'icon': 'assets/icons/aire.png', 'asset': 'assets/sounds/aireacond.mp3', 'premium': true},
    {'id': 'aves', 'label': t['sound_birds']!, 'icon': 'assets/icons/pajaro.png', 'asset': 'assets/sounds/pajaros.mp3', 'premium': false},
    {'id': 'binaurales', 'label': t['sound_binaural']!, 'icon': 'assets/icons/binaural.png', 'asset': 'assets/sounds/binaurales.mp3', 'premium': true},
    {'id': 'blanco', 'label': t['sound_white']!, 'icon': 'assets/icons/blanco.png', 'asset': 'assets/sounds/blanco.wav', 'premium': false},
    {'id': 'cueva', 'label': t['sound_cave']!, 'icon': 'assets/icons/cueva.png', 'asset': 'assets/sounds/cueva.mp3', 'premium': true},
    {'id': 'flauta', 'label': t['sound_flute']!, 'icon': 'assets/icons/flauta.png', 'asset': 'assets/sounds/flauta.mp3', 'premium': true},
    {'id': 'fuego', 'label': t['sound_fire']!, 'icon': 'assets/icons/fuego.png', 'asset': 'assets/sounds/fuego.wav', 'premium': false},
    {'id': 'hirviendo', 'label': t['sound_boiling']!, 'icon': 'assets/icons/hierve.png', 'asset': 'assets/sounds/hirviendo.mp3', 'premium': true},
    {'id': 'olas', 'label': t['sound_waves']!, 'icon': 'assets/icons/ola.png', 'asset': 'assets/sounds/olas.wav', 'premium': false},
    {'id': 'ronroneo', 'label': t['sound_purr']!, 'icon': 'assets/icons/ronroneo.png', 'asset': 'assets/sounds/ronroneo.mp3', 'premium': true},
    {'id': 'ruisenor', 'label': t['sound_nightingale']!, 'icon': 'assets/icons/ruisenor.png', 'asset': 'assets/sounds/ruisenor.mp3', 'premium': true},
    {'id': 'te', 'label': t['sound_tea']!, 'icon': 'assets/icons/te.png', 'asset': 'assets/sounds/te.mp3', 'premium': true},
    {'id': 'tormenta', 'label': t['sound_storm']!, 'icon': 'assets/icons/tormenta.png', 'asset': 'assets/sounds/tormenta.wav', 'premium': true},
    {'id': 'grillo', 'label': t['sound_cricket']!, 'icon': 'assets/icons/grillo.png', 'asset': 'assets/sounds/grillo.mp3', 'premium': true},
    {'id': 'buceo', 'label': t['sound_diving']!, 'icon': 'assets/icons/buceo.png', 'asset': 'assets/sounds/buceo.mp3', 'premium': true},
    {'id': 'marron', 'label': t['sound_brown']!, 'icon': 'assets/icons/marron.png', 'asset': 'assets/sounds/marron.mp3', 'premium': true},
    {'id': 'ventilador', 'label': t['sound_fan']!, 'icon': 'assets/icons/ventilador.png', 'asset': 'assets/sounds/ventilador.mp3', 'premium': true},
  ];

  @override
  void initState() {
    super.initState();
    _starsController = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
    _moonController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
    _moonAnimation = Tween<double>(begin: -8, end: 8).animate(CurvedAnimation(parent: _moonController, curve: Curves.easeInOut));
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.light));
    _loadPet();
  }

  void _initAffirmation(Map<String, String> t) {
    final affirmations = t['night_affirmations']!.split('|');
    _affirmation = affirmations[Random().nextInt(affirmations.length)];
  }

  Future<void> _loadPet() async {
    final prefs = await SharedPreferences.getInstance();
    final premium = await PremiumService().isPremium();
    setState(() {
      _selectedPet = prefs.getString('selected_pet');
      _isPremium = premium;
    });
  }

  @override
  void dispose() {
    _player.dispose();
    _starsController.dispose();
    _moonController.dispose();
    super.dispose();
  }

  Future<void> _playSound(String assetPath) async {
    try {
      await _player.setAsset(assetPath);
      await _player.setLoopMode(LoopMode.one);
      await _player.play();
      setState(() => _isPlaying = true);
    } catch (e) {
      debugPrint('Error playing sound: $e');
    }
  }

  Future<void> _stopSound() async {
    await _player.stop();
    setState(() => _isPlaying = false);
  }

  Future<void> _selectSound(Map<String, dynamic> sound, Map<String, String> t) async {
    final isPremiumSound = sound['premium'] as bool;
    if (isPremiumSound && !_isPremium) {
      _showPremiumDialog(t);
      return;
    }
    if (_selectedSound == sound['id']) {
      await _stopSound();
      setState(() => _selectedSound = null);
      return;
    }
    setState(() => _selectedSound = sound['id']);
    await _playSound(sound['asset']);
  }

  void _showPremiumDialog(Map<String, String> t) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('👑 Premium'),
        content: Text(t['premium_required']!),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t['cancel']!, style: const TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t['get_premium']!, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _startTimer(int minutes) {
    setState(() {
      _timerMinutes = minutes;
      _timerSecondsLeft = minutes * 60;
      _timerRunning = true;
    });
    _runTimer();
  }

  void _runTimer() async {
    while (_timerSecondsLeft > 0 && _timerRunning && mounted) {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      setState(() => _timerSecondsLeft--);
    }
    if (_timerSecondsLeft == 0 && mounted) {
      await _stopSound();
      setState(() {
        _timerRunning = false;
        _timerMinutes = null;
        _selectedSound = null;
      });
    }
  }

  String _formatTimer(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Widget _buildSoundGrid(Map<String, String> t) {
    final sounds = _buildSounds(t);
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 0.85,
      children: sounds.map((sound) {
        final isSelected = _selectedSound == sound['id'];
        final isPremiumSound = sound['premium'] as bool;
        final isLocked = isPremiumSound && !_isPremium;
        return GestureDetector(
          onTap: () => _selectSound(sound, t),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.white.withOpacity(0.2)
                  : isLocked
                      ? Colors.white.withOpacity(0.03)
                      : Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? Colors.white54 : Colors.white.withOpacity(0.1),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Stack(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Opacity(
                        opacity: isLocked ? 0.3 : 1.0,
                        child: Image.asset(
                          sound['icon'],
                          width: 36,
                          height: 36,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        sound['label'],
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isLocked
                              ? Colors.white24
                              : isSelected
                                  ? Colors.white
                                  : Colors.white54,
                        ),
                      ),
                    ),
                  ],
                ),
                if (isPremiumSound)
                  const Positioned(top: 3, right: 3, child: Text('👑', style: TextStyle(fontSize: 8))),
                if (isLocked)
                  const Positioned(
                    bottom: 3,
                    left: 3,
                    child: Icon(Icons.lock_rounded, color: Colors.white24, size: 10),
                  ),
                if (isSelected)
                  const Positioned(
                    bottom: 3,
                    right: 3,
                    child: Icon(Icons.volume_up_rounded, color: Colors.white54, size: 10),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  bool _affirmationInitialized = false;

  @override
  Widget build(BuildContext context) {
    final t = appTranslations[context.watch<LanguageProvider>().locale.languageCode] ?? appTranslations['es']!;
    if (!_affirmationInitialized) {
      _initAffirmation(t);
      _affirmationInitialized = true;
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white70),
          onPressed: () async {
            await _stopSound();
            if (context.mounted) Navigator.pop(context);
          },
        ),
        title: Text(t['night_mode_title']!, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_selectedPet != null) ...[
                    SizedBox(width: 80, height: 80, child: Lottie.asset('assets/pets/$_selectedPet.json', fit: BoxFit.contain)),
                    const SizedBox(width: 16),
                  ],
                  AnimatedBuilder(
                    animation: _moonAnimation,
                    builder: (context, child) => Transform.translate(offset: Offset(0, _moonAnimation.value), child: const Text('🌙', style: TextStyle(fontSize: 72))),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: AnimatedBuilder(
                animation: _starsController,
                builder: (context, child) => Opacity(
                  opacity: 0.5 + (_starsController.value * 0.5),
                  child: const Text('✦  ✧  ✦  ✧  ✦', style: TextStyle(fontSize: 16, color: Colors.white54, letterSpacing: 8)),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  Text(t['close_the_day']!, style: const TextStyle(fontSize: 11, color: Colors.white38, letterSpacing: 1.5)),
                  const SizedBox(height: 12),
                  Text('"$_affirmation"', textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: Colors.white70, fontStyle: FontStyle.italic, height: 1.7)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(t['sounds_section']!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white38, letterSpacing: 1.5)),
            const SizedBox(height: 12),
            _buildSoundGrid(t),
            const SizedBox(height: 24),
            Text(t['timer_section']!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white38, letterSpacing: 1.5)),
            const SizedBox(height: 12),
            _timerRunning
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.1))),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.timer_outlined, color: Colors.white54, size: 20),
                        const SizedBox(width: 10),
                        Text(_formatTimer(_timerSecondsLeft), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white70)),
                        const SizedBox(width: 16),
                        GestureDetector(
                          onTap: () async {
                            await _stopSound();
                            setState(() {
                              _timerRunning = false;
                              _timerMinutes = null;
                              _selectedSound = null;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                            child: Text(t['cancel']!, style: const TextStyle(fontSize: 12, color: Colors.white54)),
                          ),
                        ),
                      ],
                    ),
                  )
                : Row(
                    children: [15, 30, 60].map((minutes) {
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => _startTimer(minutes),
                          child: Container(
                            margin: EdgeInsets.only(right: minutes == 60 ? 0 : 8),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withOpacity(0.1))),
                            child: Column(
                              children: [
                                Text('$minutes', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white70)),
                                Text(t['min']!, style: const TextStyle(fontSize: 10, color: Colors.white38)),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
            const SizedBox(height: 24),
            Text(t['sleep_breathing']!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white38, letterSpacing: 1.5)),
            const SizedBox(height: 12),
            _BreathingWidget(),
          ],
        ),
      ),
    );
  }
}

class _BreathingWidget extends StatefulWidget {
  @override
  State<_BreathingWidget> createState() => _BreathingWidgetState();
}

class _BreathingWidgetState extends State<_BreathingWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isRunning = false;
  int _phase = 0;
  int _countdown = 4;

  List<Map<String, dynamic>> _buildPhases(Map<String, String> t) => [
    {'label': t['breathe_in']!, 'seconds': 4, 'color': Colors.blue},
    {'label': t['hold']!, 'seconds': 7, 'color': Colors.purple},
    {'label': t['breathe_out']!, 'seconds': 8, 'color': Colors.teal},
  ];

  late List<Map<String, dynamic>> _phases;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 4));
    _animation = Tween<double>(begin: 0.6, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _phases = [];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _start(Map<String, String> t) {
    _phases = _buildPhases(t);
    setState(() => _isRunning = true);
    _runPhase(0);
  }

  void _stop() {
    _controller.stop();
    setState(() {
      _isRunning = false;
      _phase = 0;
      _countdown = 4;
    });
  }

  void _runPhase(int phase) async {
    if (!mounted || !_isRunning) return;
    final seconds = _phases[phase]['seconds'] as int;
    setState(() {
      _phase = phase;
      _countdown = seconds;
    });
    _controller.duration = Duration(seconds: seconds);
    if (phase == 0) {
      _controller.forward(from: 0);
    } else if (phase == 2) {
      _controller.reverse(from: 1);
    }
    for (int i = seconds; i > 0; i--) {
      if (!mounted || !_isRunning) return;
      setState(() => _countdown = i);
      await Future.delayed(const Duration(seconds: 1));
    }
    if (!mounted || !_isRunning) return;
    _runPhase((phase + 1) % 3);
  }

  @override
  Widget build(BuildContext context) {
    final t = appTranslations[context.watch<LanguageProvider>().locale.languageCode] ?? appTranslations['es']!;
    if (_phases.isEmpty) _phases = _buildPhases(t);
    final currentPhase = _phases[_phase];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          if (_isRunning) ...[
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _animation.value,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (currentPhase['color'] as Color).withOpacity(0.2),
                      border: Border.all(color: (currentPhase['color'] as Color).withOpacity(0.5), width: 2),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('$_countdown', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white70)),
                          Text(currentPhase['label'], style: const TextStyle(fontSize: 12, color: Colors.white54)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            const Text('4 - 7 - 8', style: TextStyle(fontSize: 11, color: Colors.white38, letterSpacing: 4)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _stop,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                child: Text(t['stop']!, style: const TextStyle(fontSize: 13, color: Colors.white54)),
              ),
            ),
          ] else ...[
            const Text('4 - 7 - 8', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white38, letterSpacing: 8)),
            const SizedBox(height: 8),
            Text(t['sleep_breathing_desc']!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.white38, height: 1.6)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => _start(t),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.2))),
                child: Text(t['start']!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white70)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}