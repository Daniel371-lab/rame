import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../../../core/theme/app_theme.dart';

class TaskDetailScreen extends StatefulWidget {
  final TaskModel task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late TaskModel _task;

  @override
  void initState() {
    super.initState();
    _task = widget.task;
  }

  String _formatDate(DateTime date) {
    final months = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    final days = [
      'lunes', 'martes', 'miércoles', 'jueves',
      'viernes', 'sábado', 'domingo'
    ];
    return '${days[date.weekday - 1]}, ${date.day} de ${months[date.month - 1]} de ${date.year}';
  }

  void _toggleSubtask(SubTask subtask) {
    setState(() {
      final index = _task.subtasks.indexWhere((s) => s.id == subtask.id);
      if (index != -1) {
        _task.subtasks[index].isCompleted = !_task.subtasks[index].isCompleted;
      }
    });
  }

  void _toggleTask() {
    setState(() {
      final allCompleted = !_task.isCompleted;
      _task = _task.copyWith(
        isCompleted: allCompleted,
        subtasks: _task.subtasks
            .map((s) => s.copyWith(isCompleted: allCompleted))
            .toList(),
      );
    });
  }

  Color get _priorityColor {
    switch (_task.priority) {
      case TaskPriority.high:   return AppColors.priorityHigh;
      case TaskPriority.medium: return AppColors.priorityMedium;
      case TaskPriority.low:    return AppColors.priorityLow;
    }
  }

  Color get _priorityBgColor {
    switch (_task.priority) {
      case TaskPriority.high:   return AppColors.priorityHighBg;
      case TaskPriority.medium: return AppColors.priorityMediumBg;
      case TaskPriority.low:    return AppColors.priorityLowBg;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context, _task),
        ),
        title: const Text(
          'Detalle de tarea',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFF3E8FF), Color(0xFFFAF5FF)],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: _toggleTask,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _task.isCompleted
                                ? AppColors.gold
                                : Colors.transparent,
                            border: Border.all(
                              color: _task.isCompleted
                                  ? AppColors.gold
                                  : AppColors.border,
                              width: 2,
                            ),
                          ),
                          child: _task.isCompleted
                              ? const Icon(Icons.check,
                                  size: 16, color: Colors.white)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _task.title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _task.isCompleted
                                ? AppColors.textMuted
                                : AppColors.primaryDeep,
                            decoration: _task.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            decorationColor: AppColors.gold,
                            decorationThickness: 2,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _priorityBgColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _task.priority.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _priorityColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_task.description != null &&
                      _task.description!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12, left: 40),
                      child: Text(
                        _task.description!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ),
                  if (_task.dueDate != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12, left: 40),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined,
                              size: 14, color: AppColors.textMuted),
                          const SizedBox(width: 6),
                          Text(
                            'Vence: ${_formatDate(_task.dueDate!)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_task.hasSubtasks)
                    Padding(
                      padding: const EdgeInsets.only(top: 12, left: 40),
                      child: Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: _task.progressValue,
                                backgroundColor: AppColors.border,
                                valueColor:
                                    const AlwaysStoppedAnimation(AppColors.gold),
                                minHeight: 6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _task.progressText,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (_task.hasSubtasks) ...[
              const SizedBox(height: 24),
              const Text(
                'Subtareas',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _task.subtasks.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final subtask = _task.subtasks[index];
                  return GestureDetector(
                    onTap: () => _toggleSubtask(subtask),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: subtask.isCompleted
                            ? const Color(0xFFF9FAFB)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: subtask.isCompleted
                              ? AppColors.gold.withOpacity(0.4)
                              : AppColors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: subtask.isCompleted
                                  ? AppColors.gold
                                  : Colors.transparent,
                              border: Border.all(
                                color: subtask.isCompleted
                                    ? AppColors.gold
                                    : AppColors.border,
                                width: 2,
                              ),
                            ),
                            child: subtask.isCompleted
                                ? const Icon(Icons.check,
                                    size: 12, color: Colors.white)
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              subtask.title,
                              style: TextStyle(
                                fontSize: 13,
                                color: subtask.isCompleted
                                    ? AppColors.textMuted
                                    : AppColors.textPrimary,
                                decoration: subtask.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                decorationColor: AppColors.gold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}