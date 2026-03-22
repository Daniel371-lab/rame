import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/task_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/firestore_service.dart';

class TaskCard extends StatefulWidget {
  final TaskModel task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggle;

  const TaskCard({
    super.key,
    required this.task,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _expanded = false;
  final _firestoreService = FirestoreService();

  Color get _priorityColor {
    switch (widget.task.priority) {
      case TaskPriority.high:
        return AppColors.priorityHigh;
      case TaskPriority.medium:
        return AppColors.priorityMedium;
      case TaskPriority.low:
        return AppColors.priorityLow;
    }
  }

  Color get _priorityBgColor {
    switch (widget.task.priority) {
      case TaskPriority.high:
        return AppColors.priorityHighBg;
      case TaskPriority.medium:
        return AppColors.priorityMediumBg;
      case TaskPriority.low:
        return AppColors.priorityLowBg;
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'ene', 'feb', 'mar', 'abr', 'may', 'jun',
      'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  int _daysUntilDue(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.difference(today).inDays;
  }

  Widget _buildDueDateRow(DateTime dueDate) {
    final days = _daysUntilDue(dueDate);
    Color color;
    String label;

    if (days < 0) {
      color = Colors.red.shade400;
      label = 'Venció hace ${days.abs()} día${days.abs() == 1 ? '' : 's'}';
    } else if (days == 0) {
      color = Colors.red.shade400;
      label = '¡Vence hoy!';
    } else if (days == 1) {
      color = Colors.orange.shade400;
      label = 'Vence mañana';
    } else if (days <= 3) {
      color = Colors.orange.shade300;
      label = 'Vence en $days días · ${_formatDate(dueDate)}';
    } else {
      color = AppColors.textMuted;
      label = 'Vence: ${_formatDate(dueDate)}';
    }

    return Row(
      children: [
        Icon(Icons.calendar_today_outlined, size: 12, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: days <= 1 ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  void _toggleSubtask(SubTask subtask) async {
    final index =
        widget.task.subtasks.indexWhere((s) => s.id == subtask.id);
    if (index == -1) return;

    final newSubtasks = List<SubTask>.from(widget.task.subtasks);
    newSubtasks[index] =
        subtask.copyWith(isCompleted: !subtask.isCompleted);

    final updated = widget.task.copyWith(subtasks: newSubtasks);
    HapticFeedback.lightImpact();
    await _firestoreService.saveTask(updated);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      onLongPress: () {
        showModalBottomSheet(
          context: context,
          shape: const RoundedRectangleBorder(
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (_) => Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.edit_outlined,
                        color: AppColors.primary),
                  ),
                  title: const Text('Editar',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  onTap: () {
                    Navigator.pop(context);
                    widget.onEdit();
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.delete_outline,
                        color: Colors.red.shade400),
                  ),
                  title: Text('Eliminar',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.red.shade400)),
                  onTap: () {
                    Navigator.pop(context);
                    widget.onDelete();
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: widget.task.isCompleted
              ? const Color(0xFFF9FAFB)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: widget.task.isCompleted
                ? const Color(0xFFE5E7EB)
                : _priorityBgColor,
            width: 1.5,
          ),
          boxShadow: widget.task.isCompleted
              ? []
              : [
                  BoxShadow(
                    color: _priorityColor.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: widget.onToggle,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.task.isCompleted
                          ? AppColors.gold
                          : Colors.transparent,
                      border: Border.all(
                        color: widget.task.isCompleted
                            ? AppColors.gold
                            : AppColors.border,
                        width: 2,
                      ),
                    ),
                    child: widget.task.isCompleted
                        ? const Icon(Icons.check,
                            size: 14, color: Colors.white)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.task.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: widget.task.isCompleted
                          ? AppColors.textMuted
                          : AppColors.textPrimary,
                      decoration: widget.task.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                      decorationColor: AppColors.gold,
                      decorationThickness: 2,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _priorityBgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    widget.task.priority.label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: _priorityColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: _expanded ? 0.25 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            if (_expanded) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              if (widget.task.description != null &&
                  widget.task.description!.isNotEmpty) ...[
                Text(
                  widget.task.description!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (widget.task.dueDate != null) ...[
                _buildDueDateRow(widget.task.dueDate!),
                const SizedBox(height: 12),
              ],
              if (widget.task.hasSubtasks) ...[
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: widget.task.progressValue,
                          backgroundColor: AppColors.border,
                          valueColor: const AlwaysStoppedAnimation(
                              AppColors.gold),
                          minHeight: 6,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      widget.task.progressText,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...widget.task.subtasks.map((subtask) {
                  return GestureDetector(
                    onTap: () => _toggleSubtask(subtask),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 20,
                            height: 20,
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
                                    size: 11, color: Colors.white)
                                : null,
                          ),
                          const SizedBox(width: 10),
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
                                    : TextDecoration.none,
                                decorationColor: AppColors.gold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ] else ...[
              if (widget.task.description != null &&
                  widget.task.description!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 36),
                  child: Text(
                    widget.task.description!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              if (widget.task.hasSubtasks)
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 36),
                  child: Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: widget.task.progressValue,
                            backgroundColor: AppColors.border,
                            valueColor: const AlwaysStoppedAnimation(
                                AppColors.gold),
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        widget.task.progressText,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              if (widget.task.dueDate != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 36),
                  child: _buildDueDateRow(widget.task.dueDate!),
                ),
            ],
          ],
        ),
      ),
    );
  }
}