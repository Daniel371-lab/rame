import 'dart:math';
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
  late Animation<double> _scaleAnimation;
  String? _selectedFeeling;
  bool _isRunning = false;
  bool _finished = false;
  int _currentCycle = 0;
  bool _isInhaling = true;
  String _currentPhrase = '';
  static const int _totalCycles = 10;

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
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _isInhaling = false);
        _controller.reverse();
      } else if (status == AnimationStatus.dismissed) {
        setState(() {
          _currentCycle++;
          _isInhaling = true;
        });
        if (_currentCycle >= _totalCycles) {
          setState(() {
            _isRunning = false;
            _finished = true;
          });
        } else {
          _updatePhrase();
          _controller.forward();
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _updatePhrase() {
    final phrases = _phrases[_selectedFeeling] ?? [];
    if (phrases.isEmpty) return;
    setState(() {
      _currentPhrase = phrases[_currentCycle % phrases.length];
    });
  }

  void _start(String feeling) {
    final phrases = _phrases[feeling] ?? [];
    setState(() {
      _selectedFeeling = feeling;
      _isRunning = true;
      _finished = false;
      _currentCycle = 0;
      _isInhaling = true;
      _currentPhrase = phrases.isNotEmpty ? phrases[0] : '';
    });
    _controller.forward();
  }

  void _stop() {
    _controller.stop();
    setState(() {
      _isRunning = false;
      _finished = false;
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
        child: _finished
            ? _buildFinished()
            : _isRunning
                ? _buildRunning()
                : _buildSelection(),
      ),
    );
  }

  Widget _buildSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'R E F U G I O',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 6,
            color: AppColors.gold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          '¿Qué estás sintiendo?',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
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
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Ciclo ${_currentCycle + 1} de $_totalCycles',
          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: _currentCycle / _totalCycles,
          backgroundColor: AppColors.border,
          valueColor:
              const AlwaysStoppedAnimation<Color>(AppColors.primary),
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
                    border: Border.all(color: AppColors.primary, width: 3),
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
          onTap: _stop,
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
    );
  }

  Widget _buildFinished() {
    return Column(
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
              onTap: () => _start(_selectedFeeling!),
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
              onTap: () => Navigator.pop(context),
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
    );
  }
}