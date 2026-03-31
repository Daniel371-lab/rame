import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';
import '../../../core/theme/app_theme.dart';

class NightModeScreen extends StatefulWidget {
  const NightModeScreen({super.key});

  @override
  State<NightModeScreen> createState() => _NightModeScreenState();
}

class _NightModeScreenState extends State<NightModeScreen>
    with TickerProviderStateMixin {
  final _player = AudioPlayer();
  String? _selectedSound;
  bool _isPlaying = false;
  int? _timerMinutes;
  int _timerSecondsLeft = 0;
  bool _timerRunning = false;
  String? _selectedPet;

  late AnimationController _starsController;
  late AnimationController _moonController;
  late Animation<double> _moonAnimation;

  final List<Map<String, dynamic>> _freeSounds = [
    {'id': 'blanco', 'label': 'Ruido blanco', 'emoji': '🤍', 'asset': 'assets/sounds/blanco.wav'},
    {'id': 'olas', 'label': 'Olas', 'emoji': '🌊', 'asset': 'assets/sounds/olas.wav'},
    {'id': 'fuego', 'label': 'Fuego', 'emoji': '🔥', 'asset': 'assets/sounds/fuego.wav'},
    {'id': 'pajaros', 'label': 'Pájaros', 'emoji': '🐦', 'asset': 'assets/sounds/pajaros.mp3'},
  ];

  final List<Map<String, dynamic>> _premiumSounds = [
    {'id': 'tormenta', 'label': 'Tormenta', 'emoji': '⛈️', 'asset': 'assets/sounds/tormenta.wav'},
    {'id': 'ronroneo', 'label': 'Ronroneo', 'emoji': '🐱', 'asset': 'assets/sounds/ronroneo.mp3'},
    {'id': 'aireacond', 'label': 'Aire acond.', 'emoji': '❄️', 'asset': 'assets/sounds/aireacond.mp3'},
    {'id': 'binaurales', 'label': 'Binaurales', 'emoji': '🎧', 'asset': 'assets/sounds/binaurales.mp3'},
    {'id': 'cueva', 'label': 'Cueva', 'emoji': '🦇', 'asset': 'assets/sounds/cueva.mp3'},
    {'id': 'flauta', 'label': 'Flauta', 'emoji': '🎵', 'asset': 'assets/sounds/flauta.mp3'},
    {'id': 'hirviendo', 'label': 'Hirviendo', 'emoji': '♨️', 'asset': 'assets/sounds/hirviendo.mp3'},
    {'id': 'ruisenor', 'label': 'Ruiseñor', 'emoji': '🎶', 'asset': 'assets/sounds/ruisenor.mp3'},
    {'id': 'te', 'label': 'Té', 'emoji': '🍵', 'asset': 'assets/sounds/te.mp3'},
    {'id': 'ventilador', 'label': 'Ventilador', 'emoji': '🌀', 'asset': 'assets/sounds/ventilador.mp3'},
  ];

  final List<String> _affirmations = [
    'Hoy hiciste lo mejor que pudiste. Eso es suficiente.',
    'Merecés descansar. Tu cuerpo y tu mente lo necesitan.',
    'Mañana es una nueva oportunidad. Por ahora, suelta.',
    'Respirá profundo. Estás a salvo. Todo está bien.',
    'Fuiste valiente hoy. Cerrá los ojos con paz.',
    'El descanso también es productivo. Dormí tranquilo.',
    'Sos más fuerte de lo que creés. Descansá en esa certeza.',
  ];

  late String _affirmation;

  @override
  void initState() {
    super.initState();
    _affirmation = _affirmations[Random().nextInt(_affirmations.length)];
    _starsController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _moonController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _moonAnimation = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: _moonController, curve: Curves.easeInOut),
    );
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    _loadPet();
  }

  Future<void> _loadPet() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _selectedPet = prefs.getString('selected_pet'));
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

  Future<void> _selectSound(Map<String, dynamic> sound) async {
    if (_selectedSound == sound['id']) {
      await _stopSound();
      setState(() => _selectedSound = null);
      return;
    }
    setState(() => _selectedSound = sound['id']);
    await _playSound(sound['asset']);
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

  Widget _buildSoundGrid(List<Map<String, dynamic>> sounds,
      {bool premium = false}) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      children: sounds.map((sound) {
        final isSelected = _selectedSound == sound['id'];
        return GestureDetector(
          onTap: () => _selectSound(sound),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.white.withOpacity(0.2)
                  : Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? Colors.white54
                    : Colors.white.withOpacity(0.1),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Stack(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(sound['emoji'],
                        style: const TextStyle(fontSize: 24)),
                    const SizedBox(height: 4),
                    Text(
                      sound['label'],
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isSelected
                            ? Colors.white
                            : Colors.white54,
                      ),
                    ),
                    if (isSelected) ...[
                      const SizedBox(height: 2),
                      const Icon(Icons.volume_up_rounded,
                          color: Colors.white54, size: 10),
                    ],
                  ],
                ),
                if (premium)
                  const Positioned(
                    top: 4,
                    right: 4,
                    child: Text('👑',
                        style: TextStyle(fontSize: 8)),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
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
        title: const Text(
          'Modo noche',
          style: TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.bold,
          ),
        ),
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
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: Lottie.asset(
                        'assets/pets/$_selectedPet.json',
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  AnimatedBuilder(
                    animation: _moonAnimation,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, _moonAnimation.value),
                        child: const Text('🌙',
                            style: TextStyle(fontSize: 72)),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: AnimatedBuilder(
                animation: _starsController,
                builder: (context, child) {
                  return Opacity(
                    opacity: 0.5 + (_starsController.value * 0.5),
                    child: const Text(
                      '✦  ✧  ✦  ✧  ✦',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white54,
                        letterSpacing: 8,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: Colors.white.withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  const Text(
                    '✦  Para cerrar el día',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white38,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '"$_affirmation"',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.white70,
                      fontStyle: FontStyle.italic,
                      height: 1.7,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'SONIDOS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white38,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            _buildSoundGrid(_freeSounds),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text(
                  'PREMIUM',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white38,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(width: 6),
                const Text('👑',
                    style: TextStyle(fontSize: 11)),
              ],
            ),
            const SizedBox(height: 12),
            _buildSoundGrid(_premiumSounds, premium: true),
            const SizedBox(height: 24),
            const Text(
              'TEMPORIZADOR',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white38,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            _timerRunning
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.timer_outlined,
                            color: Colors.white54, size: 20),
                        const SizedBox(width: 10),
                        Text(
                          _formatTimer(_timerSecondsLeft),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white70,
                          ),
                        ),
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
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius:
                                  BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Cancelar',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white54,
                              ),
                            ),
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
                            margin: EdgeInsets.only(
                                right: minutes == 60 ? 0 : 8),
                            padding: const EdgeInsets.symmetric(
                                vertical: 12),
                            decoration: BoxDecoration(
                              color:
                                  Colors.white.withOpacity(0.06),
                              borderRadius:
                                  BorderRadius.circular(14),
                              border: Border.all(
                                  color: Colors.white
                                      .withOpacity(0.1)),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  '$minutes',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white70,
                                  ),
                                ),
                                const Text(
                                  'min',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.white38,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
            const SizedBox(height: 24),
            const Text(
              'RESPIRACIÓN PARA DORMIR',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white38,
                letterSpacing: 1.5,
              ),
            ),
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

class _BreathingWidgetState extends State<_BreathingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isRunning = false;
  int _phase = 0;
  int _countdown = 4;

  final List<Map<String, dynamic>> _phases = [
    {'label': 'Inhalá', 'seconds': 4, 'color': Colors.blue},
    {'label': 'Aguantá', 'seconds': 7, 'color': Colors.purple},
    {'label': 'Exhalá', 'seconds': 8, 'color': Colors.teal},
  ];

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
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _start() {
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
                      color: (currentPhase['color'] as Color)
                          .withOpacity(0.2),
                      border: Border.all(
                        color: (currentPhase['color'] as Color)
                            .withOpacity(0.5),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$_countdown',
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.white70,
                            ),
                          ),
                          Text(
                            currentPhase['label'],
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            const Text(
              '4 - 7 - 8',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white38,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _stop,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Detener',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white54,
                  ),
                ),
              ),
            ),
          ] else ...[
            const Text(
              '4 - 7 - 8',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white38,
                letterSpacing: 8,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Inhalá 4 · Aguantá 7 · Exhalá 8\nIdeal para conciliar el sueño',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white38,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _start,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.2)),
                ),
                child: const Text(
                  'Comenzar',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white70,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}