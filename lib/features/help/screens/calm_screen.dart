import 'dart:math';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../../core/theme/app_theme.dart';
import 'breathing_exercise_screen.dart';

class CalmScreen extends StatefulWidget {
  const CalmScreen({super.key});

  @override
  State<CalmScreen> createState() => _CalmScreenState();
}

class _CalmScreenState extends State<CalmScreen>
    with SingleTickerProviderStateMixin {
  final _player = AudioPlayer();
  bool _isPlaying = false;
  String? _selectedFeeling;
  bool _refugeRunning = false;
  bool _refugeFinished = false;
  int _currentCycle = 0;
  bool _isInhaling = true;
  String _currentPhrase = '';
  static const int _totalCycles = 10;

  late AnimationController _refugeController;
  late Animation<double> _scaleAnimation;

  final List<Map<String, String>> _feelings = [
    {'label': 'Tristeza', 'emoji': '😢'},
    {'label': 'Vacío', 'emoji': '😶'},
    {'label': 'Bloqueo', 'emoji': '🧱'},
    {'label': 'Soledad', 'emoji': '🌧️'},
    {'label': 'Agotado', 'emoji': '😴'},
    {'label': 'Perdido', 'emoji': '🌫️'},
  ];

  final Map<String, List<String>> _phrases = {
    'Tristeza': [
      'No tenés que estar bien ahora mismo.\nLlorar también es sanar.',
      'La tristeza no te define.\nSolo te está visitando.',
      'Está bien sentir lo que sentís.\nNo tenés que ocultarlo.',
      'Cada lágrima lleva algo adentro.\nDejala ir.',
      'No tenés que ser fuerte ahora.\nSolo respirá.',
      'La tristeza también pasa.\nComo todo, pasa.',
      'Sos más grande que este dolor.\nAunque no lo sientas así.',
      'Estoy aquí con vos.\nNo estás solo en esto.',
      'Permitite sentir sin juzgarte.\nEso también es valentía.',
      'Este momento va a pasar.\nY vos vas a seguir.',
    ],
    'Vacío': [
      'No necesitás sentir nada en particular.\nEl vacío también es válido.',
      'A veces el alma necesita silencio.\nEso está bien.',
      'No tenés que llenarte de nada ahora.\nSolo existir es suficiente.',
      'El vacío no es ausencia.\nEs espacio para lo nuevo.',
      'No te exijas sentir más de lo que sentís.\nEsto también pasará.',
      'Estar en blanco también es descanso.\nDejate estar.',
      'No necesitás explicar cómo te sentís.\nSolo respirá.',
      'El silencio interior también tiene valor.\nEscuchalo.',
      'No tenés que tener respuestas ahora.\nSolo este momento.',
      'Sos válido incluso cuando no sentís nada.\nAquí estás.',
    ],
    'Bloqueo': [
      'No tenés que resolver nada ahora.\nSolo este respiro.',
      'Un paso a la vez.\nNi siquiera un paso, solo respirá.',
      'El bloqueo no es para siempre.\nSolo es ahora.',
      'No necesitás tenerlo todo claro.\nSolo continuar.',
      'La mente bloqueada también necesita descanso.\nDáselo.',
      'No te forzés a avanzar.\nA veces parar es avanzar.',
      'Este momento de pausa tiene valor.\nNo es tiempo perdido.',
      'Respirá y dejá que el cuerpo guíe.\nLa mente va después.',
      'No tenés que saber el camino ahora.\nSolo el siguiente paso.',
      'El bloqueo también pasa.\nComo todo, pasa.',
    ],
    'Soledad': [
      'Aunque se sienta así, no estás solo.\nEste espacio es tuyo.',
      'La soledad a veces nos visita.\nNo tiene que quedarse.',
      'Estás acompañado en este momento.\nAquí, ahora.',
      'Incluso en silencio, no estás solo.\nSolo respirá.',
      'La soledad no dice la verdad.\nVos importás.',
      'Este momento es solo tuyo.\nY eso tiene valor.',
      'No necesitás a nadie para estar bien.\nYa tenés lo que necesitás.',
      'Sos suficiente compañía para vos mismo.\nCreelo.',
      'La conexión más importante es la que tenés con vos.\nCuidala.',
      'Estás aquí, presente.\nEso es todo lo que necesitás ahora.',
    ],
    'Agotado': [
      'Tu cuerpo hizo mucho hoy.\nMerecés descansar sin culpa.',
      'El cansancio también es una señal.\nEscuchala.',
      'No tenés que hacer más hoy.\nYa fue suficiente.',
      'Descansar no es rendirse.\nEs cuidarte.',
      'Tu energía es valiosa.\nNo la gastes en culpa.',
      'Está bien parar.\nEl mundo puede esperar.',
      'Hiciste lo que pudiste.\nEso siempre es suficiente.',
      'Permitite soltar el peso.\nAunque sea por estos minutos.',
      'El descanso también es productivo.\nTu cuerpo lo sabe.',
      'Mañana vas a tener más.\nHoy solo respirá.',
    ],
    'Perdido': [
      'No necesitás saber a dónde vas ahora.\nSolo estar aquí es suficiente.',
      'Estar perdido no es fracasar.\nEs parte del camino.',
      'No tenés que tener el mapa ahora.\nSolo el paso que sigue.',
      'La dirección se encuentra respirando.\nNo corriendo.',
      'Estar perdido significa que te animaste a moverte.\nEso vale.',
      'No necesitás certeza para seguir.\nSolo valentía.',
      'El camino se hace al andar.\nUn paso a la vez.',
      'No comparés tu camino con el de nadie.\nEl tuyo es único.',
      'Incluso perdido, estás exactamente donde tenés que estar.',
      'La confusión también es parte del proceso.\nConfiá.',
    ],
  };

  @override
  void initState() {
    super.initState();
    _refugeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _refugeController, curve: Curves.easeInOut),
    );
    _refugeController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _isInhaling = false);
        _refugeController.reverse();
      } else if (status == AnimationStatus.dismissed) {
        setState(() {
          _currentCycle++;
          _isInhaling = true;
        });
        if (_currentCycle >= _totalCycles) {
          setState(() {
            _refugeRunning = false;
            _refugeFinished = true;
          });
        } else {
          _updatePhrase();
          _refugeController.forward();
        }
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    _refugeController.dispose();
    super.dispose();
  }

  Future<void> _toggleSound() async {
    if (_isPlaying) {
      await _player.stop();
      setState(() => _isPlaying = false);
    } else {
      await _player.setAsset('assets/sounds/pajaros.wav');
      await _player.setLoopMode(LoopMode.one);
      await _player.play();
      setState(() => _isPlaying = true);
    }
  }

  void _updatePhrase() {
    final phrases = _phrases[_selectedFeeling] ?? [];
    if (phrases.isEmpty) return;
    setState(() {
      _currentPhrase = phrases[_currentCycle % phrases.length];
    });
  }

  void _startRefuge(String feeling) {
    final phrases = _phrases[feeling] ?? [];
    setState(() {
      _selectedFeeling = feeling;
      _refugeRunning = true;
      _refugeFinished = false;
      _currentCycle = 0;
      _isInhaling = true;
      _currentPhrase = phrases.isNotEmpty ? phrases[0] : '';
    });
    _refugeController.forward();
  }

  void _stopRefuge() {
    _refugeController.stop();
    setState(() {
      _refugeRunning = false;
      _refugeFinished = false;
      _selectedFeeling = null;
      _currentCycle = 0;
      _isInhaling = true;
      _currentPhrase = '';
    });
  }

  double get _wordOpacity {
    final progress = _currentCycle / _totalCycles;
    return (1.0 - progress).clamp(0.05, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () async {
            await _player.stop();
            _stopRefuge();
            if (context.mounted) Navigator.pop(context);
          },
        ),
        title: const Text(
          'Calmar la mente',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _refugeRunning
          ? _buildRefugeRunning()
          : _refugeFinished
              ? _buildRefugeFinished()
              : _buildMain(),
    );
  }

  Widget _buildMain() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          GestureDetector(
            onTap: _toggleSound,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: _isPlaying
                    ? AppColors.primary.withOpacity(0.1)
                    : AppColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _isPlaying
                      ? AppColors.primary
                      : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Text(
                    _isPlaying ? '🔊' : '🎧',
                    style: const TextStyle(fontSize: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isPlaying
                              ? 'Sonido de pájaros activo'
                              : 'Sonido de pájaros',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: _isPlaying
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _isPlaying
                              ? 'Tocá para detener'
                              : 'Poné los auriculares y tocá para activar 🎧',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _isPlaying
                        ? Icons.stop_rounded
                        : Icons.play_arrow_rounded,
                    color: _isPlaying
                        ? AppColors.primary
                        : AppColors.textMuted,
                    size: 24,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'RESPIRACIÓN',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.textMuted,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          _ExerciseCard(
            title: 'Respiración cuadrada',
            subtitle: '4 · 4 · 4 · 4',
            description: 'Inhalar · Retener · Exhalar · Retener',
            emoji: '🫁',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const BreathingExerciseScreen(
                  exercise: BreathingExercise.square,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _ExerciseCard(
            title: 'Respiración 4-7-8',
            subtitle: '4 · 7 · 8',
            description: 'Inhalar · Retener · Exhalar',
            emoji: '💨',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const BreathingExerciseScreen(
                  exercise: BreathingExercise.circle,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _ExerciseCard(
            title: 'Respiración simple',
            subtitle: '5 · 5',
            description: 'Inhalar · Exhalar',
            emoji: '🌬️',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const BreathingExerciseScreen(
                  exercise: BreathingExercise.simple,
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'REFUGIO EMOCIONAL',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.textMuted,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            '¿Qué estás sintiendo?',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.4,
            ),
            itemCount: _feelings.length,
            itemBuilder: (context, index) {
              final feeling = _feelings[index];
              return GestureDetector(
                onTap: () => _startRefuge(feeling['label']!),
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
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildRefugeRunning() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Ciclo ${_currentCycle + 1} de $_totalCycles',
            style: const TextStyle(
                fontSize: 13, color: AppColors.textMuted),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: _currentCycle / _totalCycles,
            backgroundColor: AppColors.border,
            valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary),
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 40),
          AnimatedBuilder(
            animation: _scaleAnimation,
            builder: (context, _) {
              return Center(
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withOpacity(0.1),
                      border: Border.all(
                          color: AppColors.primary, width: 3),
                    ),
                    child: Center(
                      child: Opacity(
                        opacity: _wordOpacity,
                        child: Text(
                          _selectedFeeling ?? '',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryDeep,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            child: Text(
              _isInhaling ? 'Inhalá' : 'Exhalá',
              key: ValueKey(_isInhaling),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(height: 24),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 800),
            child: Text(
              _currentPhrase,
              key: ValueKey(_currentCycle),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.7,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: _stopRefuge,
            child: Text(
              'Detener',
              style: TextStyle(
                fontSize: 13,
                color: Colors.red.shade300,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRefugeFinished() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🌿', style: TextStyle(fontSize: 60)),
          const SizedBox(height: 24),
          const Text(
            'Lo soltaste',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryDeep,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _currentPhrase,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary,
              height: 1.8,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 48),
          const Text(
            '¿Cómo te sentís ahora?',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => _startRefuge(_selectedFeeling!),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 28, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Text(
                    'Repetir',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: _stopRefuge,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 28, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                    ),
                    borderRadius: BorderRadius.circular(16),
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
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String description;
  final String emoji;
  final VoidCallback onTap;

  const _ExerciseCard({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.emoji,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child:
                    Text(emoji, style: const TextStyle(fontSize: 24)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}