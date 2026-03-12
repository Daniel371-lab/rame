import 'package:flutter/material.dart';
import '../models/diary_entry.dart';
import '../screens/new_diary_screen.dart';
import '../screens/diary_detail_screen.dart';
import '../widgets/diary_card.dart';
import '../../../core/theme/app_theme.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  final List<DiaryEntry> _entries = [];
  bool _showAll = false;

  List<DiaryEntry> get _displayedEntries {
    if (_showAll) return _entries;
    return _entries.take(5).toList();
  }

  void _openNew() async {
    final result = await Navigator.push<DiaryEntry>(
      context,
      MaterialPageRoute(builder: (_) => const NewDiaryScreen()),
    );
    if (result != null) {
      setState(() => _entries.insert(0, result));
    }
  }

  void _openDetail(DiaryEntry entry) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => DiaryDetailScreen(entry: entry)),
    );
  }

  void _openEdit(DiaryEntry entry) async {
    final result = await Navigator.push<DiaryEntry>(
      context,
      MaterialPageRoute(
          builder: (_) => NewDiaryScreen(entry: entry)),
    );
    if (result != null) {
      setState(() {
        final index = _entries.indexWhere((e) => e.id == entry.id);
        if (index != -1) _entries[index] = result;
      });
    }
  }

  void _delete(DiaryEntry entry) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Eliminar entrada'),
        content: const Text(
            '¿Estás seguro que querés eliminar esta entrada?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              setState(() => _entries.removeWhere((e) => e.id == entry.id));
              Navigator.pop(context);
            },
            child: Text('Eliminar',
                style: TextStyle(color: Colors.red.shade400)),
          ),
        ],
      ),
    );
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
      body: _entries.isEmpty
          ? _buildEmpty()
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
              child: Column(
                children: [
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _displayedEntries.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final entry = _displayedEntries[index];
                      return DiaryCard(
                        entry: entry,
                        onTap: () => _openDetail(entry),
                        onEdit: () => _openEdit(entry),
                        onDelete: () => _delete(entry),
                      );
                    },
                  ),
                  if (_entries.length > 5)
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
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            _showAll
                                ? 'Ver menos ↑'
                                : 'Ver todos (${_entries.length}) ↓',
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
              child: Text('📖', style: TextStyle(fontSize: 40)),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Tu diario está vacío',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryDeep,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tocá el botón + para escribir\ntu primera entrada',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}