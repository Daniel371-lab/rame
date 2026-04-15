import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  static const String _interstitialId =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _rewardedId =
      'ca-app-pub-3940256099942544/5224354917';
  static const String _bannerId =
      'ca-app-pub-3940256099942544/6300978111';

  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;
  int _adCounter = 0;

  Future<void> initialize() async {
    await MobileAds.instance.initialize();
  }

  Future<bool> _isAdFree() async {
    final prefs = await SharedPreferences.getInstance();
    final until = prefs.getInt('ad_free_until') ?? 0;
    return DateTime.now().millisecondsSinceEpoch < until;
  }

  Future<void> setAdFree(int hours) async {
    final prefs = await SharedPreferences.getInstance();
    final until = DateTime.now()
        .add(Duration(hours: hours))
        .millisecondsSinceEpoch;
    await prefs.setInt('ad_free_until', until);
  }

  Future<void> loadInterstitial() async {
    if (await _isAdFree()) return;
    await InterstitialAd.load(
      adUnitId: _interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (_) => _interstitialAd = null,
      ),
    );
  }

  Future<void> showInterstitialIfNeeded() async {
    if (await _isAdFree()) return;
    _adCounter++;
    if (_adCounter % 2 == 1 && _interstitialAd != null) {
      await _interstitialAd!.show();
      _interstitialAd = null;
      await loadInterstitial();
    }
  }

  Future<void> loadRewarded() async {
    await RewardedAd.load(
      adUnitId: _rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewardedAd = ad,
        onAdFailedToLoad: (_) => _rewardedAd = null,
      ),
    );
  }

  Future<bool> showRewarded() async {
    if (_rewardedAd == null) await loadRewarded();
    if (_rewardedAd == null) return false;

    final completer = Completer<bool>();

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        loadRewarded();
        if (!completer.isCompleted) completer.complete(false);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _rewardedAd = null;
        if (!completer.isCompleted) completer.complete(false);
      },
    );

    _rewardedAd!.show(
      onUserEarnedReward: (_, __) {
        if (!completer.isCompleted) completer.complete(true);
      },
    );

    return completer.future;
  }

  BannerAd createBanner() {
    return BannerAd(
      adUnitId: _bannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: const BannerAdListener(),
    );
  }
}