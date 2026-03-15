import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../screens/new_task_screen.dart';
import '../screens/task_detail_screen.dart';
import '../widgets/task_card.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/firestore_service.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _firestoreService = FirestoreService();
  bool _showAll = false;

  List<TaskModel> _sortTasks(List<TaskModel> tasks) {
    final sorted = List<TaskModel>.from(tasks);
    sorted.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      return a.priority.order.compareTo(b.priority.order);
    });
    return sorted;
  }

  void _openNew() async {
    final result = await Navigator.push<TaskModel>(
      context,
      MaterialPageRoute(builder: (_) => const NewTaskScreen()),
    );
    if (result != null) {
      await _firestoreService.saveTask(result);
    }
  }

  void _openDetail(TaskModel task) async {
    final result = await Navigator.push<TaskModel>(
      context,
      MaterialPageRoute(builder: (_) => TaskDetailScreen(task: task)),
    );
    if (result != null) {
      await _firestoreService.saveTask(result);
    }
  }

  void _openEdit(TaskModel task) async {
    final result = await Navigator.push<TaskModel>(
      context,
      MaterialPageRoute(builder: (_) => NewTaskScreen(task: task)),
    );
    if (result != null) {
      await _firestoreService.saveTask(result);
    }
  }

  void _delete(TaskModel task) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Eliminar tarea'),
        content:
            const Text('¿Estás seguro que querés eliminar esta tarea?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () async {
              await _firestoreService.deleteTask(task.id);
              if (context.mounted) Navigator.pop(context);
            },
            child: Text('Eliminar',
                style: TextStyle(color: Colors.red.shade400)),
          ),
        ],
      ),
    );
  }

  void _toggleTask(TaskModel task) async {
    final allCompleted = !task.isCompleted;
    final updated = task.copyWith(
      isCompleted: allCompleted,
      subtasks: task.subtasks
          .map((s) => s.copyWith(isCompleted: allCompleted))
          .toList(),
    );
    await _firestoreService.saveTask(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: _openNew,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<List<TaskModel>>(
        stream: _firestoreService.getTasks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final tasks = snapshot.data ?? [];
          final sorted = _sortTasks(tasks);
          final displayed =
              _showAll ? sorted : sorted.take(5).toList();

          return tasks.isEmpty
              ? _buildEmpty()
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                  child: Column(
                    children: [
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: displayed.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final task = displayed[index];
                          return TaskCard(
                            task: task,
                            onTap: () => _openDetail(task),
                            onEdit: () => _openEdit(task),
                            onDelete: () => _delete(task),
                            onToggle: () => _toggleTask(task),
                          );
                        },
                      ),
                      if (tasks.length > 5)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _showAll = !_showAll),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(14),
                                border:
                                    Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                _showAll
                                    ? 'Ver menos ↑'
                                    : 'Ver todas (${tasks.length}) ↓',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
        },
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Center(
              child: Text('✓',
                  style: TextStyle(
                      fontSize: 40, color: AppColors.primary)),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No tenés tareas pendientes',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryDeep,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tocá el botón + para agregar\ntu primera tarea',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}