import 'package:shared_preferences/shared_preferences.dart';

class PremiumService {
  static final PremiumService _instance = PremiumService._internal();
  factory PremiumService() => _instance;
  PremiumService._internal();

  static const String _premiumKey = 'is_premium';

  Future<bool> isPremium() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_premiumKey) ?? false;
  }

  Future<void> setPremium(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_premiumKey, value);
  }

  Future<bool> isAdFreeActive() async {
    final prefs = await SharedPreferences.getInstance();
    final until = prefs.getInt('ad_free_until') ?? 0;
    return DateTime.now().millisecondsSinceEpoch < until;
  }
}