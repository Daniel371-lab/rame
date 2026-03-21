import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

enum BreathingExercise { square, circle, simple }

class BreathingExerciseScreen extends StatefulWidget {
  final BreathingExercise exercise;

  const BreathingExerciseScreen({super.key, required this.exercise});

  @override
  State<BreathingExerciseScreen> createState() =>
      _BreathingExerciseScreenState();
}

class _BreathingExerciseScreenState extends State<BreathingExerciseScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Timer? _stepTimer;
  int _currentStep = 0;
  int _secondsLeft = 0;
  bool _isRunning = false;
  bool _finished = false;
  int _cycles = 0;

  List<Map<String, dynamic>> get _steps {
    switch (widget.exercise) {
      case BreathingExercise.square:
        return [
          {'label': 'Inhalá', 'seconds': 4, 'color': AppColors.primary},
          {'label': 'Retené', 'seconds': 4, 'color': AppColors.gold},
          {'label': 'Exhalá', 'seconds': 4, 'color': AppColors.primaryDark},
          {'label': 'Retené', 'seconds': 4, 'color': AppColors.gold},
        ];
      case BreathingExercise.circle:
        return [
          {'label': 'Inhalá', 'seconds': 4, 'color': AppColors.primary},
          {'label': 'Retené', 'seconds': 7, 'color': AppColors.gold},
          {'label': 'Exhalá', 'seconds': 8, 'color': AppColors.primaryDark},
        ];
      case BreathingExercise.simple:
        return [
          {'label': 'Inhalá', 'seconds': 5, 'color': AppColors.primary},
          {'label': 'Exhalá', 'seconds': 5, 'color': AppColors.primaryDark},
        ];
    }
  }

  String get _title {
    switch (widget.exercise) {
      case BreathingExercise.square: return 'Respiración cuadrada';
      case BreathingExercise.circle: return 'Respiración 4-7-8';
      case BreathingExercise.simple: return 'Respiración simple';
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _secondsLeft = _steps[0]['seconds'];
  }

  @override
  void dispose() {
    _controller.dispose();
    _stepTimer?.cancel();
    super.dispose();
  }

  void _start() {
    setState(() {
      _isRunning = true;
      _finished = false;
      _currentStep = 0;
      _cycles = 0;
      _secondsLeft = _steps[0]['seconds'];
    });
    _runStep();
  }

  void _runStep() {
    final step = _steps[_currentStep];
    final seconds = step['seconds'] as int;
    setState(() => _secondsLeft = seconds);
    _controller.duration = Duration(seconds: seconds);
    _controller.forward(from: 0);
    _stepTimer?.cancel();
    _stepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) {
        timer.cancel();
        _nextStep();
      }
    });
  }

  void _nextStep() {
    final nextStep = _currentStep + 1;
    if (nextStep >= _steps.length) {
      _cycles++;
      if (_cycles >= 3) {
        setState(() {
          _isRunning = false;
          _finished = true;
        });
        return;
      }
      setState(() => _currentStep = 0);
    } else {
      setState(() => _currentStep = nextStep);
    }
    _runStep();
  }

  void _stop() {
    _stepTimer?.cancel();
    _controller.stop();
    setState(() {
      _isRunning = false;
      _finished = false;
      _currentStep = 0;
      _secondsLeft = _steps[0]['seconds'];
    });
  }

  Widget _buildVisual() {
    switch (widget.exercise) {
      case BreathingExercise.square:
        return _SquareBreathing(
          controller: _controller,
          currentStep: _currentStep,
          steps: _steps,
        );
      case BreathingExercise.circle:
        return _BarBreathing(
          controller: _controller,
          currentStep: _currentStep,
          steps: _steps,
        );
      case BreathingExercise.simple:
        return _LungsBreathing(
          controller: _controller,
          currentStep: _currentStep,
          steps: _steps,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentColor = _isRunning
        ? _steps[_currentStep]['color'] as Color
        : AppColors.primary;
    final currentLabel = _isRunning
        ? _steps[_currentStep]['label'] as String
        : 'Listo para empezar';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            _stop();
            Navigator.pop(context);
          },
        ),
        title: Text(
          _title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 8),
            if (_isRunning)
              Text(
                'Ciclo ${_cycles + 1} de 3',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
            const SizedBox(height: 24),
            Expanded(child: _buildVisual()),
            const SizedBox(height: 24),
            if (_isRunning) ...[
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: Text(
                  currentLabel,
                  key: ValueKey(currentLabel),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: currentColor,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$_secondsLeft',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: currentColor,
                ),
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: _stop,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 40, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(
                    'Detener',
                    style: TextStyle(
                      color: Colors.red.shade400,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ] else if (_finished) ...[
              const Text(
                '¡Bien hecho! 🌟',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDeep,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '¿Cómo te sentís ahora?',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: _start,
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
                        'Ya estoy bien',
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
            ] else ...[
              const Text(
                'Respirá profundo',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDeep,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'El ejercicio dura 3 ciclos completos',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: _start,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 48, vertical: 16),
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
                    'Comenzar',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SquareBreathing extends StatelessWidget {
  final AnimationController controller;
  final int currentStep;
  final List<Map<String, dynamic>> steps;

  const _SquareBreathing({
    required this.controller,
    required this.currentStep,
    required this.steps,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _SquarePainter(
            progress: controller.value,
            currentStep: currentStep,
            activeColor: steps[currentStep]['color'] as Color,
          ),
          child: const SizedBox(width: 280, height: 280),
        );
      },
    );
  }
}

class _SquarePainter extends CustomPainter {
  final double progress;
  final int currentStep;
  final Color activeColor;

  _SquarePainter({
    required this.progress,
    required this.currentStep,
    required this.activeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final squareSize = size.width * 0.7;
    final left = center.dx - squareSize / 2;
    final top = center.dy - squareSize / 2;
    final right = center.dx + squareSize / 2;
    final bottom = center.dy + squareSize / 2;

    final paintLine = Paint()
      ..color = AppColors.border
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTRB(left, top, right, bottom),
      const Radius.circular(12),
    );
    canvas.drawRRect(rect, paintLine);

    final perimeter = squareSize * 4;
    final totalProgress = (currentStep + progress) / 4;
    final dotDistance = totalProgress * perimeter;

    Offset dotPos;
    if (dotDistance <= squareSize) {
      dotPos = Offset(left + dotDistance, top);
    } else if (dotDistance <= squareSize * 2) {
      dotPos = Offset(right, top + (dotDistance - squareSize));
    } else if (dotDistance <= squareSize * 3) {
      dotPos = Offset(right - (dotDistance - squareSize * 2), bottom);
    } else {
      dotPos = Offset(left, bottom - (dotDistance - squareSize * 3));
    }

    final paintDot = Paint()..color = activeColor;
    canvas.drawCircle(dotPos, 10, paintDot);

    final labels = ['Inhalá', 'Retené', 'Exhalá', 'Retené'];
    const textStyle = TextStyle(color: AppColors.textMuted, fontSize: 11);
    final positions = [
      Offset(center.dx, top - 20),
      Offset(right + 36, center.dy),
      Offset(center.dx, bottom + 20),
      Offset(left - 36, center.dy),
    ];

    for (int i = 0; i < labels.length; i++) {
      final tp = TextPainter(
        text: TextSpan(text: labels[i], style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, positions[i] - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_SquarePainter old) => old.progress != progress;
}

class _BarBreathing extends StatelessWidget {
  final AnimationController controller;
  final int currentStep;
  final List<Map<String, dynamic>> steps;

  const _BarBreathing({
    required this.controller,
    required this.currentStep,
    required this.steps,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final label = steps[currentStep]['label'] as String;
        final color = steps[currentStep]['color'] as Color;
        double barHeight;
        if (label == 'Inhalá') {
          barHeight = controller.value;
        } else if (label == 'Exhalá') {
          barHeight = 1.0 - controller.value;
        } else {
          barHeight = 1.0;
        }

        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('exhalar',
                  style: TextStyle(
                      fontSize: 11, color: AppColors.textMuted)),
              const SizedBox(height: 8),
              Container(
                width: 80,
                height: 220,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(color: AppColors.border),
                ),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 100),
                      height: 220 * barHeight,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(40),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text('inhalar',
                  style: TextStyle(
                      fontSize: 11, color: AppColors.textMuted)),
            ],
          ),
        );
      },
    );
  }
}

class _LungsBreathing extends StatelessWidget {
  final AnimationController controller;
  final int currentStep;
  final List<Map<String, dynamic>> steps;

  const _LungsBreathing({
    required this.controller,
    required this.currentStep,
    required this.steps,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final label = steps[currentStep]['label'] as String;
        final color = steps[currentStep]['color'] as Color;
        final scale = label == 'Inhalá'
            ? 0.7 + controller.value * 0.3
            : 1.0 - controller.value * 0.3;

        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.scale(
                scale: scale,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _Lung(color: color, isLeft: true),
                    const SizedBox(width: 12),
                    _Lung(color: color, isLeft: false),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Lung extends StatelessWidget {
  final Color color;
  final bool isLeft;

  const _Lung({required this.color, required this.isLeft});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      height: 140,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.only(
          topLeft: isLeft
              ? const Radius.circular(50)
              : const Radius.circular(10),
          topRight: isLeft
              ? const Radius.circular(10)
              : const Radius.circular(50),
          bottomLeft: const Radius.circular(40),
          bottomRight: const Radius.circular(40),
        ),
        border: Border.all(color: color, width: 2.5),
      ),
      child: Center(
        child: Icon(
          Icons.air,
          color: color.withOpacity(0.6),
          size: 32,
        ),
      ),
    );
  }
}