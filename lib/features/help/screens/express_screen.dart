import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_theme.dart';

class ExpressScreen extends StatefulWidget {
  const ExpressScreen({super.key});

  @override
  State<ExpressScreen> createState() => _ExpressScreenState();
}

class _ExpressScreenState extends State<ExpressScreen>
    with TickerProviderStateMixin {
  final _controller = TextEditingController();
  late AnimationController _burnController;
  bool _isBurning = false;
  bool _burned = false;
  String? _selectedPet;

  final List<String> _guidanceMessages = [
    'Escribí todo lo que sentís.\nNo te guardés nada.',
    'Este es tu espacio seguro.\nNadie más lo verá.',
    'Soltá lo que cargás.\nPalabra por palabra.',
    'No hay juicio aquí.\nSolo vos y tus pensamientos.',
    'Dejá que todo fluya.\nSin filtros.',
  ];

  final List<String> _finishedMessages = [
    'Lo soltaste.\nEse peso ya no es tuyo.',
    'Muy bien.\nEse espacio interior ahora está más libre.',
    'Lo expresaste.\nY eso requiere valentía.',
    'Respirá.\nYa no necesitás cargarlo.',
  ];

  String get _randomGuidance {
    final r = Random();
    return _guidanceMessages[r.nextInt(_guidanceMessages.length)];
  }

  String get _randomFinished {
    final r = Random();
    return _finishedMessages[r.nextInt(_finishedMessages.length)];
  }

  @override
  void initState() {
    super.initState();
    _burnController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    _burnController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _burned = true);
      }
    });
    _loadPet();
  }

  Future<void> _loadPet() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _selectedPet = prefs.getString('selected_pet'));
  }

  @override
  void dispose() {
    _controller.dispose();
    _burnController.dispose();
    super.dispose();
  }

  void _confirmBurn() {
    if (_controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Escribí algo primero para poder soltarlo')),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('¿Estás listo?'),
        content: const Text(
            'Lo que escribiste desaparecerá para siempre.\nEs tu forma de soltarlo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _burn();
            },
            child: const Text(
              'Soltarlo',
              style: TextStyle(
                  color: Colors.deepOrange,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _burn() {
    setState(() => _isBurning = true);
    _burnController.forward();
  }

  void _reset() {
    setState(() {
      _isBurning = false;
      _burned = false;
      _controller.clear();
    });
    _burnController.reset();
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
          'Expresar',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _burned ? _buildBurned() : _buildEditor(),
    );
  }

  Widget _buildEditor() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (_selectedPet != null) ...[
            Row(
              children: [
                SizedBox(
                  width: 64,
                  height: 64,
                  child: Lottie.asset(
                    'assets/pets/$_selectedPet.json',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      _randomGuidance,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.primaryDeep,
                        height: 1.5,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ] else ...[
            const Text(
              'Escribí todo lo que cargás.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const Text(
              'Nadie lo verá.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
          ],
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.55,
            child: Stack(
              children: [
                AnimatedBuilder(
                  animation: _burnController,
                  builder: (context, child) {
                    final t = _burnController.value;
                    final paperColor = Color.lerp(
                      const Color(0xFFFFFDE7),
                      const Color(0xFF1A0A00),
                      Curves.easeIn.transform(t),
                    )!;
                    final borderColor = Color.lerp(
                      AppColors.border,
                      Colors.deepOrange.shade900,
                      Curves.easeIn.transform(t),
                    )!;
                    final textColor = Color.lerp(
                      AppColors.textPrimary,
                      Colors.grey.shade800,
                      Curves.easeIn.transform(t),
                    )!;

                    return Container(
                      decoration: BoxDecoration(
                        color: paperColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: borderColor, width: 1.5),
                        boxShadow: t > 0
                            ? [
                                BoxShadow(
                                  color: Colors.deepOrange
                                      .withOpacity(t * 0.6),
                                  blurRadius: 30,
                                  spreadRadius: 5,
                                ),
                                BoxShadow(
                                  color: Colors.orange
                                      .withOpacity(t * 0.3),
                                  blurRadius: 60,
                                  spreadRadius: 10,
                                ),
                              ]
                            : [],
                      ),
                      child: Stack(
                        children: [
                          TextField(
                            controller: _controller,
                            maxLines: null,
                            expands: true,
                            enabled: !_isBurning,
                            decoration: const InputDecoration(
                              hintText:
                                  'Escribí aquí todo lo que sentís...',
                              hintStyle: TextStyle(
                                  color: AppColors.textMuted),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.all(20),
                            ),
                            style: TextStyle(
                              fontSize: 15,
                              color: textColor,
                              height: 1.7,
                            ),
                          ),
                          if (_isBurning)
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(20),
                                child: CustomPaint(
                                  painter: _BurnPainter(t),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (!_isBurning)
            GestureDetector(
              onTap: _confirmBurn,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    'Soltarlo todo',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBurned() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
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
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  _randomFinished,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.primaryDeep,
                    height: 1.6,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ] else ...[
              const Text('🌫️', style: TextStyle(fontSize: 72)),
              const SizedBox(height: 24),
              const Text(
                'Lo soltaste',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDeep,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Lo que escribiste ya no existe.\nEse peso ya no es tuyo.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                  height: 1.7,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: 48),
            GestureDetector(
              onTap: _reset,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Text(
                  'Escribir de nuevo',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'Volver',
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
      ),
    );
  }
}

class _BurnPainter extends CustomPainter {
  final double progress;
  final Random _random = Random(42);

  _BurnPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (progress < 0.05) return;

    final burnLine = size.height * (1.0 - progress);

    for (int i = 0; i < 200; i++) {
      final x = _random.nextDouble() * size.width;
      final y = _random.nextDouble() * size.height;

      if (y < burnLine) continue;

      final distFromEdge = y - burnLine;

      if (distFromEdge < 40) {
        final edgeProgress = distFromEdge / 40;
        final flickerSeed =
            (i * 7 + (progress * 30).toInt()) % 7;
        final flicker = flickerSeed / 7.0;

        final flamePaint = Paint()
          ..color = Color.lerp(
            Colors.yellow.withOpacity(0.95),
            Colors.deepOrange.withOpacity(0.8),
            flicker,
          )!;

        final flameHeight =
            (1.0 - edgeProgress) * (6 + flicker * 8);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, y - flameHeight / 2),
            width: flameHeight * 0.6,
            height: flameHeight,
          ),
          flamePaint,
        );
      } else if (distFromEdge < 100) {
        final ashProgress = (distFromEdge - 40) / 60;
        final ashColor = Color.lerp(
          Colors.grey.shade700,
          Colors.grey.shade400,
          ashProgress,
        )!.withOpacity(0.8 * (1 - ashProgress * 0.5));
        final radius = _random.nextDouble() * 3 + 0.5;
        canvas.drawCircle(
            Offset(x, y), radius, Paint()..color = ashColor);
      }
    }

    final charPaint = Paint()
      ..color = const Color(0xFF0D0500).withOpacity(0.92);
    canvas.drawRect(
      Rect.fromLTWH(0, burnLine + 35, size.width, size.height),
      charPaint,
    );

    if (progress > 0.3) {
      final ashRandom = Random(99);
      for (int i = 0; i < 30; i++) {
        final ashX = ashRandom.nextDouble() * size.width;
        final ashY = burnLine -
            (ashRandom.nextDouble() * progress * 80);
        final ashSize = ashRandom.nextDouble() * 3 + 1;
        canvas.drawCircle(
          Offset(ashX, ashY),
          ashSize,
          Paint()
            ..color =
                Colors.grey.shade500.withOpacity(0.6),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BurnPainter old) =>
      old.progress != progress;
}