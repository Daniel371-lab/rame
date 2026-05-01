import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/avatar_packs.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/constants/app_translations.dart';
import '../../../core/services/premium_service.dart';

class AvatarScreen extends StatefulWidget {
  const AvatarScreen({super.key});

  @override
  State<AvatarScreen> createState() => _AvatarScreenState();
}

class _AvatarScreenState extends State<AvatarScreen> {
  int _selectedPackIndex = 0;
  String? _selectedAvatarUrl;
  bool _saving = false;
  bool _isPremium = false;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user?.photoURL != null && user!.photoURL!.contains('dicebear.com')) {
      _selectedAvatarUrl = user.photoURL;
    }
    _loadPremium();
  }

  Future<void> _loadPremium() async {
    final premium = await PremiumService().isPremium();
    if (mounted) setState(() => _isPremium = premium);
  }

  Future<void> _save(Map<String, String> t) async {
    setState(() => _saving = true);
    try {
      await FirebaseAuth.instance.currentUser?.updatePhotoURL(_selectedAvatarUrl);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_selectedAvatarUrl != null ? t['avatar_updated']! : t['avatar_removed']!)),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t['avatar_error']!)),
        );
      }
    } finally {
      setState(() => _saving = false);
    }
  }

  void _showPremiumDialog(Map<String, String> t) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('👑 Premium'),
        content: Text(t['premium_required']!),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t['cancel']!, style: const TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t['get_premium']!, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = appTranslations[context.watch<LanguageProvider>().locale.languageCode] ?? appTranslations['es']!;
    final pack = AvatarPacks.all[_selectedPackIndex];
    final isPackPremium = _selectedPackIndex > 0;
    final isLocked = isPackPremium && !_isPremium;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(t['pick_avatar']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => _save(t),
            child: Text(t['save']!, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_selectedAvatarUrl != null) ...[
            const SizedBox(height: 20),
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 3),
                  boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 12)],
                ),
                child: ClipOval(
                  child: Image.network(
                    _selectedAvatarUrl!,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2));
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(t['preview']!, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ] else ...[
            const SizedBox(height: 20),
            Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              child: Center(
                child: Text(
                  FirebaseAuth.instance.currentUser?.displayName?.isNotEmpty == true
                      ? FirebaseAuth.instance.currentUser!.displayName![0].toUpperCase()
                      : '?',
                  style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(t['no_avatar']!, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ],
          const SizedBox(height: 16),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(14)),
            padding: const EdgeInsets.all(4),
            child: Row(
              children: List.generate(AvatarPacks.all.length, (index) {
                final isSelected = _selectedPackIndex == index;
                final packIsPremium = index > 0;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (packIsPremium && !_isPremium) {
                        _showPremiumDialog(t);
                        return;
                      }
                      setState(() => _selectedPackIndex = index);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            AvatarPacks.all[index].name,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : AppColors.primary),
                          ),
                          if (packIsPremium) ...[
                            const SizedBox(width: 3),
                            const Text('👑', style: TextStyle(fontSize: 10)),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 12),
          if (isLocked)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.gold.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.gold.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Text('👑', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      t['premium_required']!,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: isLocked
                ? GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1,
                    ),
                    itemCount: pack.seeds.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => _showPremiumDialog(t),
                        child: Stack(
                          children: [
                            ClipOval(
                              child: ColorFiltered(
                                colorFilter: const ColorFilter.matrix([
                                  0.2126, 0.7152, 0.0722, 0, 0,
                                  0.2126, 0.7152, 0.0722, 0, 0,
                                  0.2126, 0.7152, 0.0722, 0, 0,
                                  0, 0, 0, 0.4, 0,
                                ]),
                                child: Image.network(
                                  pack.getUrl(pack.seeds[index]),
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: AppColors.primaryLight,
                                    child: const Icon(Icons.person, color: AppColors.primary),
                                  ),
                                ),
                              ),
                            ),
                            const Center(
                              child: Icon(Icons.lock_rounded, color: AppColors.gold, size: 20),
                            ),
                          ],
                        ),
                      );
                    },
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1,
                    ),
                    itemCount: pack.seeds.length,
                    itemBuilder: (context, index) {
                      final url = pack.getUrl(pack.seeds[index]);
                      final isSelected = _selectedAvatarUrl == url;
                      return GestureDetector(
                        onTap: () => setState(() {
                          _selectedAvatarUrl = _selectedAvatarUrl == url ? null : url;
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: isSelected ? 3 : 1.5),
                            boxShadow: isSelected ? [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 8)] : [],
                          ),
                          child: ClipOval(
                            child: Image.network(
                              url,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return Container(
                                  color: AppColors.primaryLight,
                                  child: const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2)),
                                );
                              },
                              errorBuilder: (_, __, ___) => Container(
                                color: AppColors.primaryLight,
                                child: const Icon(Icons.person, color: AppColors.primary),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}