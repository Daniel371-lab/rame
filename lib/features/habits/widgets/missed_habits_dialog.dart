import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import '../../../core/theme/app_theme.dart';

class MissedHabitsDialog extends StatefulWidget {
  final List<HabitModel> missedHabits;

  const MissedHabitsDialog({super.key, required this.missedHabits});

  @override
  State<MissedHabitsDialog> createState() => _MissedHabitsDialogState();
}

class _MissedHabitsDialogState extends State<MissedHabitsDialog> {
  int _currentIndex = 0;
  bool _answered = false;

  HabitModel get _current => widget.missedHabits[_currentIndex];

  void _onYes() async {
    await context.read<HabitProvider>().markYesterday(_current.id);
    setState(() => _answered = true);
    await Future.delayed(const Duration(milliseconds: 800));
    _next();
  }

  void _onNo() {
    _next();
  }

  void _next() {
    if (_currentIndex < widget.missedHabits.length - 1) {
      setState(() {
        _currentIndex++;
        _answered = false;
      });
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _current.emoji,
              style: const TextStyle(fontSize: 48),
            ),
            const SizedBox(height: 12),
            Text(
              _current.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryDeep,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: _answered
                  ? const Column(
                      children: [
                        Text('🎉', style: TextStyle(fontSize: 32)),
                        SizedBox(height: 8),
                        Text(
                          '¡Genial! La racha sigue. 🔥',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    )
                  : const Text(
                      'Ayer no marcaste este hábito.\n¿Lo hiciste y se te olvidó marcar?',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.primaryDeep,
                        height: 1.6,
                      ),
                      textAlign: TextAlign.center,
                    ),
            ),
            if (!_answered) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _onNo,
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Center(
                          child: Text(
                            'No lo hice',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: _onYes,
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.primaryDark
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Center(
                          child: Text(
                            'Sí, lo hice ✓',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'No te preocupes, mañana es\nuna nueva oportunidad 💪',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (widget.missedHabits.length > 1) ...[
              const SizedBox(height: 12),
              Text(
                '${_currentIndex + 1} de ${widget.missedHabits.length}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}