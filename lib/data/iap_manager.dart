import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';

class IAPManager {
  static const String removeAdsId = 'com.gridmind.remove_ads';
  static const String premiumThemeId = 'com.gridmind.premium_theme';

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  Future<void> initialize(Function(PurchaseDetails) onPurchase) async {
    final available = await _iap.isAvailable();
    if (!available) return;

    _subscription = _iap.purchaseStream.listen((purchaseDetailsList) {
      for (var purchase in purchaseDetailsList) {
        if (purchase.status == PurchaseStatus.purchased || purchase.status == PurchaseStatus.restored) {
          onPurchase(purchase);
          if (purchase.pendingCompletePurchase) {
            _iap.completePurchase(purchase);
          }
        }
      }
    });
  }

  Future<void> buyRemoveAds() async {
    final ProductDetailsResponse response = await _iap.queryProductDetails({removeAdsId});
    if (response.productDetails.isNotEmpty) {
      final PurchaseParam purchaseParam = PurchaseParam(productDetails: response.productDetails.first);
      _iap.buyNonConsumable(purchaseParam: purchaseParam);
    }
  }

  void dispose() {
    _subscription?.cancel();
  }
}
