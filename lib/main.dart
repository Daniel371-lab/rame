import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme/app_theme.dart';
import 'core/providers/theme_provider.dart';
import 'core/providers/language_provider.dart';
import 'features/dashboard/providers/dashboard_provider.dart';
import 'features/habits/providers/habit_provider.dart';
import 'features/goals/providers/goal_provider.dart';
import 'features/auth/screens/splash_screen.dart';
import 'core/services/notification_service.dart';
import 'core/services/ad_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  await NotificationService().init();
  await AdService().initialize();
  await AdService().loadInterstitial();
  await AdService().loadRewarded();
  await _checkAutoDiaryDelete();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const RameApp());
}

Future<void> _checkAutoDiaryDelete() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final setting = prefs.getString('diary_auto_delete') ?? 'nunca';
    if (setting == 'nunca') return;

    final lastCheck = prefs.getString('diary_auto_delete_last_check');
    final now = DateTime.now();

    if (lastCheck != null) {
      final last = DateTime.parse(lastCheck);
      if (now.difference(last).inHours < 24) return;
    }

    await prefs.setString(
        'diary_auto_delete_last_check', now.toIso8601String());

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final days = int.parse(setting);
    final cutoff = now.subtract(Duration(days: days));

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('diary')
        .where('createdAt', isLessThan: cutoff.toIso8601String())
        .get();

    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  } catch (e) {
    debugPrint('Auto delete error: $e');
  }
}

class RameApp extends StatelessWidget {
  const RameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()..loadLanguage()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => HabitProvider()),
        ChangeNotifierProvider(create: (_) => GoalProvider()),
      ],
      child: Consumer2<ThemeProvider, LanguageProvider>(
        builder: (context, themeProvider, languageProvider, _) {
          return MaterialApp(
            title: 'Ramé',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.theme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.isDarkMode
                ? ThemeMode.dark
                : ThemeMode.light,
            locale: languageProvider.locale,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}