import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/constants/app_translations.dart';

class ExpressScreen extends StatefulWidget {
  const ExpressScreen({super.key});

  @override
  State<ExpressScreen> createState() => _ExpressScreenState();
}

class _ExpressScreenState extends State<ExpressScreen>
    with TickerProviderStateMixin {
  final _controller = TextEditingController();
  late AnimationController _burnController;
  late AnimationController _fadeController;
  bool _isBurning = false;
  bool _burned = false;
  String? _selectedPet;
  late String _guidanceMsg;
  late String _finishedMsg;

  @override
  void initState() {
    super.initState();
    _burnController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _burnController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _fadeController.forward();
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) setState(() => _burned = true);
        });
      }
    });
    _loadPet();
  }

  Future<void> _loadPet() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _selectedPet = prefs.getString('selected_pet'));
  }

  void _initMessages(Map<String, String> t) {
    final guidance = t['express_guidance']!.split('|');
    final finished = t['express_finished']!.split('|');
    _guidanceMsg = guidance[Random().nextInt(guidance.length)];
    _finishedMsg = finished[Random().nextInt(finished.length)];
  }

  @override
  void dispose() {
    _controller.dispose();
    _burnController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _confirmBurn(Map<String, String> t) {
    if (_controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t['express_write_first']!)),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text(t['express_ready']!),
        content: Text(t['express_confirm_body']!),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t['cancel']!,
                style:
                    const TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _burn();
            },
            child: Text(t['express_let_go']!,
                style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold)),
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
    _fadeController.reset();
  }

  bool _messagesInitialized = false;

  @override
  Widget build(BuildContext context) {
    final t = appTranslations[
            context.watch<LanguageProvider>().locale.languageCode] ??
        appTranslations['es']!;

    if (!_messagesInitialized) {
      _initMessages(t);
      _messagesInitialized = true;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(t['express']!,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _burned ? _buildBurned(t) : _buildEditor(t),
      ),
    );
  }

  Widget _buildEditor(Map<String, String> t) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_selectedPet != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: Lottie.asset(
                    'assets/pets/$_selectedPet.json',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      _guidanceMsg,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.primaryDeep,
                        height: 1.5,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                t['express_write_all']!,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.primaryDeep,
                  height: 1.5,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          const SizedBox(height: 20),
          AnimatedBuilder(
            animation: _burnController,
            builder: (context, child) {
              final p = _burnController.value;
              final bg = Color.lerp(
                AppColors.surface,
                const Color(0xFF1A0500),
                Curves.easeIn.transform(p),
              )!;
              final border = Color.lerp(
                AppColors.border,
                AppColors.primary.withOpacity(0.3),
                p,
              )!;
              final textColor = Color.lerp(
                AppColors.textPrimary,
                Colors.grey.shade700,
                p,
              )!;

              return Container(
                height: MediaQuery.of(context).size.height * 0.5,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: border),
                  boxShadow: [
                    BoxShadow(
                      color: p > 0
                          ? AppColors.primary.withOpacity(p * 0.3)
                          : Colors.black.withOpacity(0.04),
                      blurRadius: p > 0 ? 24 : 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    TextField(
                      controller: _controller,
                      maxLines: null,
                      expands: true,
                      enabled: !_isBurning,
                      decoration: InputDecoration(
                        hintText: t['express_hint']!,
                        hintStyle: const TextStyle(
                            color: AppColors.textMuted),
                        border: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.all(20),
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
                            painter: _BurnPainter(p),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          if (!_isBurning)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _confirmBurn(t),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  t['express_let_go_all']!,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBurned(Map<String, String> t) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_selectedPet != null) ...[
              SizedBox(
                width: 100,
                height: 100,
                child: Lottie.asset(
                  'assets/pets/$_selectedPet.json',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  _finishedMsg,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.primaryDeep,
                    height: 1.6,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ] else ...[
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                ),
                child: const Center(
                  child: Text('🌫️',
                      style: TextStyle(fontSize: 36)),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                t['express_released']!,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDeep,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                t['express_released_body']!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.7,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _reset,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(
                      color: AppColors.primary),
                  padding:
                      const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  t['express_write_again']!,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  t['go_back']!,
                  style: const TextStyle(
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
            AppColors.gold.withOpacity(0.95),
            AppColors.primary.withOpacity(0.8),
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
          Offset(x, y),
          radius,
          Paint()..color = ashColor,
        );
      }
    }

    canvas.drawRect(
      Rect.fromLTWH(0, burnLine + 35, size.width, size.height),
      Paint()
        ..color = const Color(0xFF0D0500).withOpacity(0.92),
    );

    if (progress > 0.3) {
      final ashRandom = Random(99);
      for (int i = 0; i < 30; i++) {
        final ashX = ashRandom.nextDouble() * size.width;
        final ashY =
            burnLine - (ashRandom.nextDouble() * progress * 80);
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