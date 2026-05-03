import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'premium_service.dart';
import 'package:flutter/foundation.dart';

class PurchaseService {
  static final PurchaseService _instance = PurchaseService._internal();
  factory PurchaseService() => _instance;
  PurchaseService._internal();

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  static const String premiumId = 'rame_premium';
  static const String donateCoffe = 'donate_coffe';
  static const String donateLunch = 'donate_lunch';
  static const String donateDinner = 'donate_dinner';
  static const String donateBanquet = 'donate_banquet';

  static const Set<String> _productIds = {
    premiumId,
    donateCoffe,
    donateLunch,
    donateDinner,
    donateBanquet,
  };

  void initialize() {
    _subscription = _iap.purchaseStream.listen(
      _onPurchaseUpdate,
      onDone: () => _subscription?.cancel(),
      onError: (e) => debugPrint('Purchase error: $e'),
    );
  }

  void dispose() {
    _subscription?.cancel();
  }

  Future<List<ProductDetails>> getProducts() async {
    final available = await _iap.isAvailable();
    if (!available) return [];
    final response = await _iap.queryProductDetails(_productIds);
    return response.productDetails;
  }

  Future<bool> buyProduct(ProductDetails product) async {
    final param = PurchaseParam(productDetails: product);
    return await _iap.buyNonConsumable(purchaseParam: param);
  }

  Future<bool> buyDonation(ProductDetails product) async {
    final param = PurchaseParam(productDetails: product);
    return await _iap.buyConsumable(purchaseParam: param);
  }

  void _onPurchaseUpdate(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        if (purchase.productID == premiumId) {
          await PremiumService().setPremium(true);
        }
        if (purchase.pendingCompletePurchase) {
          await _iap.completePurchase(purchase);
        }
      } else if (purchase.status == PurchaseStatus.error) {
        debugPrint('Purchase error: ${purchase.error}');
      }
    }
  }

  Future<void> restorePurchases() async {
    await _iap.restorePurchases();
  }
}