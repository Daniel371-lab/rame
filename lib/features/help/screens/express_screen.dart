import 'dart:math';
import 'package:flutter/material.dart';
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

  @override
  void initState() {
    super.initState();
    _burnController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    _burnController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _burned = true);
      }
    });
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
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('¿Estás seguro?'),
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
              'Soltar',
              style: TextStyle(
                  color: Colors.deepOrange, fontWeight: FontWeight.bold),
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
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _burned ? _buildBurned() : _buildEditor(),
      ),
    );
  }

  Widget _buildEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(
          child: Text(
            'E X P R E S A R',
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
            'Escribí todo lo que cargás.\nNadie lo verá.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: AnimatedBuilder(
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
                Colors.grey.shade700,
                Curves.easeIn.transform(t),
              )!;
              final glowOpacity = (t * 0.8).clamp(0.0, 0.8);
              final scale = 1.0 - (t * 0.08);

              return Transform.scale(
                scale: scale,
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: paperColor,
                        borderRadius: BorderRadius.circular(20),
                        border:
                            Border.all(color: borderColor, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepOrange
                                .withOpacity(glowOpacity),
                            blurRadius: 40,
                            spreadRadius: 8,
                          ),
                          BoxShadow(
                            color: Colors.orange
                                .withOpacity(glowOpacity * 0.5),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _controller,
                        maxLines: null,
                        expands: true,
                        enabled: !_isBurning,
                        decoration: const InputDecoration(
                          hintText: 'Escribí aquí todo lo que sentís...',
                          hintStyle:
                              TextStyle(color: AppColors.textMuted),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(20),
                        ),
                        style: TextStyle(
                          fontSize: 15,
                          color: textColor,
                          height: 1.7,
                        ),
                      ),
                    ),
                    if (_isBurning)
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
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
        ),
        const SizedBox(height: 20),
        if (!_isBurning)
          GestureDetector(
            onTap: _confirmBurn,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.deepOrange, Colors.orange],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepOrange.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('🔥', style: TextStyle(fontSize: 20)),
                  SizedBox(width: 10),
                  Text(
                    'Soltar y quemar',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBurned() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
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
        const SizedBox(height: 48),
        GestureDetector(
          onTap: _reset,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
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
            padding:
                const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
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
    );
  }
}

class _BurnPainter extends CustomPainter {
  final double progress;
  final Random _random = Random(42);

  _BurnPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (progress < 0.1) return;

    final burnEdge = progress * (size.height + 100) - 50;

    for (int i = 0; i < 120; i++) {
      final x = _random.nextDouble() * size.width;
      final y = _random.nextDouble() * size.height;

      final distFromEdge = burnEdge - y;

      if (distFromEdge < 0) continue;

      if (distFromEdge < 30) {
        final edgeProgress = distFromEdge / 30;
        final flickerSeed =
            (i * 13 + (progress * 20).toInt()) % 5;
        final flicker = flickerSeed / 5.0;

        final flamePaint = Paint()
          ..color = Color.lerp(
            Colors.yellow.withOpacity(0.9),
            Colors.deepOrange.withOpacity(0.6),
            flicker,
          )!;
        canvas.drawCircle(
            Offset(x, y), (1 - edgeProgress) * 4 + 1, flamePaint);
      } else if (distFromEdge < 80) {
        final ashProgress = (distFromEdge - 30) / 50;
        final ashColor = Color.lerp(
          Colors.grey.shade600,
          Colors.grey.shade300,
          ashProgress,
        )!.withOpacity(0.7 * (1 - ashProgress * 0.5));
        final radius = _random.nextDouble() * 2.5 + 0.5;
        canvas.drawCircle(
            Offset(x, y), radius, Paint()..color = ashColor);
      }
    }

    final charPaint = Paint()
      ..color = const Color(0xFF1A0A00).withOpacity(0.85);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, burnEdge - 25),
      charPaint,
    );
  }

  @override
  bool shouldRepaint(_BurnPainter old) => old.progress != progress;
}