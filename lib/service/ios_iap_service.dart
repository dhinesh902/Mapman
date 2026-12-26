import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class IosIapService {
  /// Configure these exact Consumable Product IDs in App Store Connect.
  static const Map<int, String> dayProductIds = {
    1: 'com.mapman.mapman.banner_1day',
    2: 'com.mapman.mapman.banner_2days',
    4: 'com.mapman.mapman.banner_4days',
    6: 'com.mapman.mapman.banner_6days',
    8: 'com.mapman.mapman.banner_8days',
    10: 'com.mapman.mapman.banner_10days',
    15: 'com.mapman.mapman.banner_15days',
    20: 'com.mapman.mapman.banner_20days',
    25: 'com.mapman.mapman.banner_25days',
    30: 'com.mapman.mapman.banner_30days',
  };

  static List<int> get supportedDays => dayProductIds.keys.toList();

  static String? productIdForDays(int days) => dayProductIds[days];

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final Map<String, ProductDetails> _cachedProducts = {};

  void Function(PurchaseDetails details)? _onPurchased;
  void Function(String message)? _onError;
  VoidCallback? _onCanceled;

  bool _isInitialized = false;

  void initialize({
    required void Function(PurchaseDetails details) onPurchased,
    required void Function(String message) onError,
    required VoidCallback onCanceled,
  }) {
    if (!Platform.isIOS) return;

    _onPurchased = onPurchased;
    _onError = onError;
    _onCanceled = onCanceled;

    if (_isInitialized) return;
    _isInitialized = true;

    _subscription = _iap.purchaseStream.listen(
      _handlePurchaseUpdates,
      onDone: () => _subscription?.cancel(),
      onError: (Object error) {
        _onError?.call(error.toString());
      },
    );
  }

  /// Fetches and caches all day-wise banner products from App Store Connect.
  Future<Map<int, ProductDetails>> fetchAllBannerProducts() async {
    if (!Platform.isIOS) return {};

    final bool available = await _iap.isAvailable();
    if (!available) return {};

    final ProductDetailsResponse response = await _iap.queryProductDetails(
      dayProductIds.values.toSet(),
    );

    if (response.error != null || response.productDetails.isEmpty) {
      return {};
    }

    for (final product in response.productDetails) {
      _cachedProducts[product.id] = product;
    }

    final Map<int, ProductDetails> result = {};
    dayProductIds.forEach((days, id) {
      final product = _cachedProducts[id];
      if (product != null) {
        result[days] = product;
      }
    });
    return result;
  }

  Future<void> purchaseBanner({required int days}) async {
    if (!Platform.isIOS) return;

    final String? productId = productIdForDays(days);
    if (productId == null) {
      _onError?.call(
        'Invalid banner days ($days). Supported days: ${supportedDays.join(", ")}',
      );
      return;
    }

    final bool available = await _iap.isAvailable();
    if (!available) {
      _onError?.call('App Store In-App Purchase is not available');
      return;
    }

    ProductDetails? productDetails = _cachedProducts[productId];
    if (productDetails == null) {
      final ProductDetailsResponse response = await _iap.queryProductDetails({
        productId,
      });

      if (response.error != null) {
        _onError?.call(response.error!.message);
        return;
      }

      if (response.productDetails.isEmpty) {
        _onError?.call(
          'Product "$productId" not found in App Store Connect',
        );
        return;
      }

      productDetails = response.productDetails.first;
      _cachedProducts[productId] = productDetails;
    }

    final PurchaseParam purchaseParam = PurchaseParam(
      productDetails: productDetails,
    );

    final bool started = await _iap.buyConsumable(
      purchaseParam: purchaseParam,
      autoConsume: true,
    );

    if (!started) {
      _onError?.call('Unable to start In-App Purchase');
    }
  }

  Future<void> _handlePurchaseUpdates(
    List<PurchaseDetails> purchaseDetailsList,
  ) async {
    for (final PurchaseDetails details in purchaseDetailsList) {
      switch (details.status) {
        case PurchaseStatus.pending:
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (details.pendingCompletePurchase) {
            await _iap.completePurchase(details);
          }
          _onPurchased?.call(details);
          break;
        case PurchaseStatus.error:
          if (details.pendingCompletePurchase) {
            await _iap.completePurchase(details);
          }
          _onError?.call(details.error?.message ?? 'In-App Purchase failed');
          break;
        case PurchaseStatus.canceled:
          if (details.pendingCompletePurchase) {
            await _iap.completePurchase(details);
          }
          _onCanceled?.call();
          break;
      }
    }
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    _isInitialized = false;
    _cachedProducts.clear();
    _onPurchased = null;
    _onError = null;
    _onCanceled = null;
  }
}
