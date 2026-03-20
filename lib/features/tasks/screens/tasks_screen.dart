import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../models/reminder_model.dart';
import '../screens/new_task_screen.dart';
import '../screens/new_reminder_screen.dart';
import '../screens/task_detail_screen.dart';
import '../widgets/task_card.dart';
import '../widgets/reminder_card.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/services/notification_service.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _firestoreService = FirestoreService();
  final _searchController = TextEditingController();
  bool _showAll = false;
  int _selectedTab = 0;
  String _searchQuery = '';
  String _filter = 'todas';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

  List<TaskModel> _applyFilters(List<TaskModel> tasks) {
    var filtered = tasks;
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((t) =>
              t.title.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }
    switch (_filter) {
      case 'pendientes':
        filtered = filtered.where((t) => !t.isCompleted).toList();
        break;
      case 'completadas':
        filtered = filtered.where((t) => t.isCompleted).toList();
        break;
      case 'alta':
        filtered = filtered
            .where((t) => t.priority == TaskPriority.high)
            .toList();
        break;
    }
    return filtered;
  }

  Future<void> _scheduleReminderNotification(
      ReminderModel reminder) async {
    final notificationService = NotificationService();
    final times = reminder.getScheduledTimes();
    for (int i = 0; i < times.length; i++) {
      await notificationService.scheduleReminderNotification(
        id: reminder.id.hashCode + i,
        title: reminder.title,
        dateTime: times[i],
      );
    }
  }

  void _openNew() async {
    if (_selectedTab == 0) {
      final result = await Navigator.push<TaskModel>(
        context,
        MaterialPageRoute(builder: (_) => const NewTaskScreen()),
      );
      if (result != null) {
        await _firestoreService.saveTask(result);
      }
    } else {
      final result = await Navigator.push<ReminderModel>(
        context,
        MaterialPageRoute(builder: (_) => const NewReminderScreen()),
      );
      if (result != null) {
        await _firestoreService.saveReminder(result);
        await _scheduleReminderNotification(result);
      }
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

  void _openEditTask(TaskModel task) async {
    final result = await Navigator.push<TaskModel>(
      context,
      MaterialPageRoute(builder: (_) => NewTaskScreen(task: task)),
    );
    if (result != null) {
      await _firestoreService.saveTask(result);
    }
  }

  void _openEditReminder(ReminderModel reminder) async {
    final result = await Navigator.push<ReminderModel>(
      context,
      MaterialPageRoute(
          builder: (_) => NewReminderScreen(reminder: reminder)),
    );
    if (result != null) {
      await _firestoreService.saveReminder(result);
      await _scheduleReminderNotification(result);
    }
  }

  void _deleteTask(TaskModel task) {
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

  void _deleteReminder(ReminderModel reminder) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Eliminar recordatorio'),
        content: const Text(
            '¿Estás seguro que querés eliminar este recordatorio?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () async {
              await NotificationService()
                  .cancelNotification(reminder.id.hashCode);
              await _firestoreService.deleteReminder(reminder.id);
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

  void _toggleReminder(ReminderModel reminder) async {
    final updated = reminder.copyWith(isCompleted: !reminder.isCompleted);
    if (updated.isCompleted) {
      await NotificationService()
          .cancelNotification(reminder.id.hashCode);
    }
    await _firestoreService.saveReminder(updated);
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTab = 0),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding:
                            const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _selectedTab == 0
                              ? AppColors.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            'Tareas',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _selectedTab == 0
                                  ? Colors.white
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTab = 1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding:
                            const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _selectedTab == 1
                              ? AppColors.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            'Recordatorios',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _selectedTab == 1
                                  ? Colors.white
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _selectedTab == 0
                ? _buildTasks()
                : _buildReminders(),
          ),
        ],
      ),
    );
  }

  Widget _buildTasks() {
    return StreamBuilder<List<TaskModel>>(
      stream: _firestoreService.getTasks(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }
        final tasks = snapshot.data ?? [];
        final filtered = _applyFilters(tasks);
        final sorted = _sortTasks(filtered);
        final displayed = _showAll ? sorted : sorted.take(5).toList();

        return tasks.isEmpty
            ? _buildEmptyTasks()
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    TextField(
                      controller: _searchController,
                      onChanged: (val) =>
                          setState(() => _searchQuery = val),
                      decoration: InputDecoration(
                        hintText: 'Buscar tarea...',
                        hintStyle: const TextStyle(
                            color: AppColors.textMuted),
                        prefixIcon: const Icon(Icons.search,
                            color: AppColors.primary),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? GestureDetector(
                                onTap: () => setState(() {
                                  _searchQuery = '';
                                  _searchController.clear();
                                }),
                                child: const Icon(Icons.close,
                                    color: AppColors.textMuted),
                              )
                            : null,
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                              color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                              color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                              color: AppColors.primary, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _FilterChip(
                            label: 'Todas',
                            isSelected: _filter == 'todas',
                            onTap: () =>
                                setState(() => _filter = 'todas'),
                          ),
                          _FilterChip(
                            label: 'Pendientes',
                            isSelected: _filter == 'pendientes',
                            onTap: () =>
                                setState(() => _filter = 'pendientes'),
                          ),
                          _FilterChip(
                            label: 'Completadas',
                            isSelected: _filter == 'completadas',
                            onTap: () =>
                                setState(() => _filter = 'completadas'),
                          ),
                          _FilterChip(
                            label: '🔴 Alta prioridad',
                            isSelected: _filter == 'alta',
                            onTap: () =>
                                setState(() => _filter = 'alta'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    sorted.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.only(top: 40),
                            child: Column(
                              children: [
                                const Text('🔍',
                                    style: TextStyle(fontSize: 40)),
                                const SizedBox(height: 12),
                                Text(
                                  _searchQuery.isNotEmpty
                                      ? 'Sin resultados para "$_searchQuery"'
                                      : 'Sin tareas en este filtro',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textMuted,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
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
                                onEdit: () => _openEditTask(task),
                                onDelete: () => _deleteTask(task),
                                onToggle: () => _toggleTask(task),
                              );
                            },
                          ),
                    if (sorted.length > 5)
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
                                  : 'Ver todas (${sorted.length}) ↓',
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
    );
  }

  Widget _buildReminders() {
    return StreamBuilder<List<ReminderModel>>(
      stream: _firestoreService.getReminders(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }
        final reminders = snapshot.data ?? [];
        final pending =
            reminders.where((r) => !r.isCompleted).toList();
        final completed =
            reminders.where((r) => r.isCompleted).toList();

        return reminders.isEmpty
            ? _buildEmptyReminders()
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (pending.isNotEmpty) ...[
                      const Text(
                        'Pendientes',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textMuted,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: pending.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final reminder = pending[index];
                          return ReminderCard(
                            reminder: reminder,
                            onToggle: () => _toggleReminder(reminder),
                            onEdit: () => _openEditReminder(reminder),
                            onDelete: () => _deleteReminder(reminder),
                          );
                        },
                      ),
                    ],
                    if (completed.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      const Text(
                        'Completados',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textMuted,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: completed.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final reminder = completed[index];
                          return ReminderCard(
                            reminder: reminder,
                            onToggle: () => _toggleReminder(reminder),
                            onEdit: () => _openEditReminder(reminder),
                            onDelete: () => _deleteReminder(reminder),
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 8),
                    const Text(
                      'Mantené presionado para editar o eliminar',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              );
      },
    );
  }

  Widget _buildEmptyTasks() {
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

  Widget _buildEmptyReminders() {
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
              child: Text('⏰', style: TextStyle(fontSize: 40)),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Sin recordatorios',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryDeep,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tocá el botón + para crear\ntu primer recordatorio',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color:
              isSelected ? AppColors.primary : AppColors.primaryLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : AppColors.primary,
          ),
        ),
      ),
    );
  }
}