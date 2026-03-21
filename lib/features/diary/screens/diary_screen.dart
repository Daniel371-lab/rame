import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/diary_entry.dart';
import '../screens/new_diary_screen.dart';
import '../screens/diary_detail_screen.dart';
import '../widgets/diary_card.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/firestore_service.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  final _firestoreService = FirestoreService();
  bool _showAll = false;
  String _searchQuery = '';
  final _searchController = TextEditingController();

  List<DiaryEntry> _filterEntries(List<DiaryEntry> entries) {
    if (_searchQuery.isEmpty) return entries;
    return entries.where((e) {
      return e.displayTitle.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          e.content.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          e.emojiLabel.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void _openNew(BuildContext context) async {
    final result = await Navigator.push<DiaryEntry>(
      context,
      MaterialPageRoute(builder: (_) => const NewDiaryScreen()),
    );
    if (result != null) {
      await _firestoreService.saveDiaryEntry(result);
    }
  }

  void _openDetail(DiaryEntry entry) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DiaryDetailScreen(entry: entry)),
    );
  }

  void _openEdit(DiaryEntry entry) async {
    final result = await Navigator.push<DiaryEntry>(
      context,
      MaterialPageRoute(builder: (_) => NewDiaryScreen(entry: entry)),
    );
    if (result != null) {
      await _firestoreService.saveDiaryEntry(result);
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
            onPressed: () async {
              await _firestoreService.deleteDiaryEntry(entry.id);
              if (context.mounted) Navigator.pop(context);
            },
            child: Text('Eliminar',
                style: TextStyle(color: Colors.red.shade400)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openNew(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<List<DiaryEntry>>(
        stream: _firestoreService.getDiaryEntries(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final entries = snapshot.data ?? [];
          final filtered = _filterEntries(entries);
          final displayed = _showAll || _searchQuery.isNotEmpty
              ? filtered
              : filtered.take(5).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Buscar en mi diario...',
                    hintStyle:
                        const TextStyle(color: AppColors.textMuted),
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
                      borderSide:
                          const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                          color: AppColors.primary, width: 2),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: entries.isEmpty
                    ? _buildEmpty()
                    : filtered.isEmpty
                        ? _buildNoResults()
                        : SingleChildScrollView(
                            padding:
                                const EdgeInsets.fromLTRB(16, 0, 16, 80),
                            child: Column(
                              children: [
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics:
                                      const NeverScrollableScrollPhysics(),
                                  itemCount: displayed.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final entry = displayed[index];
                                    return DiaryCard(
                                      entry: entry,
                                      onTap: () => _openDetail(entry),
                                      onEdit: () => _openEdit(entry),
                                      onDelete: () => _delete(entry),
                                    );
                                  },
                                ),
                                if (filtered.length > 5 &&
                                    _searchQuery.isEmpty)
                                  Padding(
                                    padding:
                                        const EdgeInsets.only(top: 16),
                                    child: GestureDetector(
                                      onTap: () => setState(
                                          () => _showAll = !_showAll),
                                      child: Container(
                                        width: double.infinity,
                                        padding:
                                            const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryLight,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                              color: AppColors.border),
                                        ),
                                        child: Text(
                                          _showAll
                                              ? 'Ver menos ↑'
                                              : 'Ver todas (${entries.length}) ↓',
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
                                const SizedBox(height: 8),
                                const Text(
                                  'Mantené presionado para editar o eliminar',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMuted,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),
                          ),
              ),
            ],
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
            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🔍', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          const Text(
            'Sin resultados',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryDeep,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No encontramos entradas con "$_searchQuery"',
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 13, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}