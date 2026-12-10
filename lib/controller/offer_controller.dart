import 'package:flutter/cupertino.dart';
import 'package:mapman/model/coupon_model.dart';
import 'package:mapman/model/offers_model.dart';
import 'package:mapman/model/payment_model.dart';
import 'package:mapman/model/transaction_model.dart';
import 'package:mapman/service/offer_service.dart';
import 'package:mapman/utils/constants/keys.dart';
import 'package:mapman/utils/constants/strings.dart';
import 'package:mapman/utils/handlers/api_response.dart';
import 'package:mapman/utils/storage/session_manager.dart';

class OfferController extends ChangeNotifier {
  final OfferService offerService = OfferService();

  ApiResponse _apiResponse = ApiResponse.initial(Strings.noDataFound);

  ApiResponse get apiResponse => _apiResponse;

  ApiResponse<List<BannerData>> _bannerData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<List<BannerData>> get bannerData => _bannerData;

  Future<ApiResponse> manageBannerImage({required BannerData banner}) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.manageBannerImage(
        token: token,
        banner: banner,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse<List<BannerData>>> getShopBanners({
    required int shopId,
  }) async {
    _bannerData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.getShopBanners(
        token: token,
        shopId: shopId,
      );
      final bannerData = (response[Keys.data] as List)
          .map((e) => BannerData.fromJson(e))
          .toList();
      _bannerData = ApiResponse.completed(bannerData);
    } catch (e) {
      _bannerData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _bannerData;
  }

  Future<ApiResponse> deleteBanner({
    required int bannerId,
    required int shopId,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.deleteBanner(
        token: token,
        bannerId: bannerId,
        shopId: shopId,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  ApiResponse<List<OfferData>> _offerData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<List<OfferData>> get offerData => _offerData;

  Future<ApiResponse> manageOffers({required Map<String, dynamic> data}) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.manageOffers(
        token: token,
        data: data,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse<List<OfferData>>> getShopOffers({
    required int shopId,
  }) async {
    _offerData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.fetchShopOffers(
        token: token,
        shopId: shopId,
      );
      final list = (response[Keys.data] as List)
          .map((e) => OfferData.fromJson(e))
          .toList();
      _offerData = ApiResponse.completed(list);
    } catch (e) {
      _offerData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _offerData;
  }

  Future<ApiResponse> deleteOffer({
    required int offerId,
    required int shopId,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.deleteOffers(
        token: token,
        offerId: offerId,
        shopId: shopId,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  ApiResponse<List<BackgroundImageData>> _backgroundImageData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<BackgroundImageData>> get backgroundImageData =>
      _backgroundImageData;

  Future<ApiResponse<List<BackgroundImageData>>>
  fetchBackgroundImageData() async {
    _backgroundImageData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.fetchBackgroundImageData(
        token: token,
      );
      final list = (response[Keys.data] as List)
          .map((e) => BackgroundImageData.fromJson(e))
          .toList();
      _backgroundImageData = ApiResponse.completed(list);
    } catch (e) {
      _backgroundImageData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _backgroundImageData;
  }

  Future<ApiResponse> manageBannerText({required BannerData banner}) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.manageBannerText(
        token: token,
        banner: banner,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  ApiResponse<List<OffersData>> _allOffersData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<List<OffersData>> get allOffersData => _allOffersData;

  Future<ApiResponse<List<OffersData>>> fetchAllOffers() async {
    _allOffersData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.fetchAllOffers(token: token);
      final list = (response[Keys.data] as List)
          .map((e) => OffersData.fromJson(e))
          .toList();
      _allOffersData = ApiResponse.completed(list);
    } catch (e) {
      _allOffersData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _allOffersData;
  }

  Future<ApiResponse> offerStatusOpen({required int offerId}) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.offerStatusOpen(
        token: token,
        offerId: offerId,
      );
      _apiResponse = ApiResponse.completed(
        response[Keys.data] ?? response['message'],
      );
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  ApiResponse<List<String>> _monthlyBannersData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<List<String>> get monthlyBannersData => _monthlyBannersData;

  Future<ApiResponse<List<String>>> fetchMonthlyBanners({
    required String month,
  }) async {
    _monthlyBannersData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.fetchMonthlyBanners(
        token: token,
        month: month,
      );
      final list = (response[Keys.data] as List)
          .map((e) => e.toString())
          .toList();
      _monthlyBannersData = ApiResponse.completed(list);
    } catch (e) {
      _monthlyBannersData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _monthlyBannersData;
  }

  ApiResponse<AvailableSlotModel> _dayBannersData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<AvailableSlotModel> get dayBannersData => _dayBannersData;

  Future<ApiResponse<AvailableSlotModel>> fetchDayBanners({
    required String date,
  }) async {
    _dayBannersData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.fetchDayBanners(
        token: token,
        date: date,
      );
      final data = AvailableSlotModel.fromJson(response);
      _dayBannersData = ApiResponse.completed(data);
    } catch (e) {
      _dayBannersData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _dayBannersData;
  }

  ApiResponse<List<CouponData>> _couponsData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<List<CouponData>> get couponsData => _couponsData;

  Future<ApiResponse<List<CouponData>>> fetchAssignedCoupons() async {
    _couponsData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.fetchAssignedCoupons(token: token);
      final list = (response[Keys.data] as List)
          .map((e) => CouponData.fromJson(e))
          .toList();
      _couponsData = ApiResponse.completed(list);
    } catch (e) {
      _couponsData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _couponsData;
  }

  int? _copiedCouponId;

  int? get copiedCouponId => _copiedCouponId;

  String? _copiedCouponCode;

  String? get copiedCouponCode => _copiedCouponCode;

  void setCopiedCoupon({int? couponId, String? couponCode}) {
    _copiedCouponId = couponId;
    _copiedCouponCode = couponCode;
    notifyListeners();
  }

  final Set<int> _scratchedCouponIds = {};

  Set<int> get scratchedCouponIds => _scratchedCouponIds;

  bool isCouponScratched(int? id) =>
      id != null && _scratchedCouponIds.contains(id);

  void markCouponScratched(int? id) {
    if (id != null) {
      _scratchedCouponIds.add(id);
      notifyListeners();
    }
  }

  void clearCopiedCoupon() {
    _copiedCouponId = null;
    _copiedCouponCode = null;
    notifyListeners();
  }

  Future<ApiResponse> applyCoupons({
    int? couponId,
    required String couponCode,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      int? resolvedCouponId = couponId ?? _copiedCouponId;

      if (resolvedCouponId == null) {
        if (_couponsData.data == null || _couponsData.data!.isEmpty) {
          try {
            final res = await offerService.fetchAssignedCoupons(token: token);
            final list = (res[Keys.data] as List)
                .map((e) => CouponData.fromJson(e))
                .toList();
            _couponsData = ApiResponse.completed(list);
          } catch (_) {}
        }
        final list = _couponsData.data ?? [];
        for (final c in list) {
          if (c.couponCode?.trim().toUpperCase() ==
              couponCode.trim().toUpperCase()) {
            resolvedCouponId = c.couponId ?? c.id;
            break;
          }
        }
      }

      if (resolvedCouponId == null) {
        _apiResponse = ApiResponse.error('Coupon ID not found');
        notifyListeners();
        return _apiResponse;
      }

      final response = await offerService.applyCoupons(
        token: token,
        couponId: resolvedCouponId,
        couponCode: couponCode,
      );
      _apiResponse = ApiResponse.completed(
        response[Keys.data] ??
            response['message'] ??
            'Coupon applied successfully',
      );
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse> scratchCoupon({
    required int couponId,
    required String couponCode,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.scratchCoupon(
        token: token,
        couponId: couponId,
        couponCode: couponCode,
      );
      markCouponScratched(couponId);
      if (_couponsData.data != null) {
        for (var coupon in _couponsData.data!) {
          if (coupon.couponId == couponId || coupon.id == couponId) {
            coupon.scratchStatus = 'scratched';
          }
        }
      }
      _apiResponse = ApiResponse.completed(
        response[Keys.data] ?? response['message'] ?? 'Coupon scratched',
      );
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  ApiResponse _walletBalanceResponse = ApiResponse.initial(Strings.noDataFound);

  ApiResponse get walletBalanceResponse => _walletBalanceResponse;

  Future<ApiResponse> getWalletBalance() async {
    _walletBalanceResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.getWalletBalance(token: token);
      _walletBalanceResponse = ApiResponse.completed(
        response[Keys.data]['wallet'],
      );
    } catch (e) {
      _walletBalanceResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _walletBalanceResponse;
  }

  ApiResponse<List<TransactionData>> _transactionData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<List<TransactionData>> get transactionData => _transactionData;

  Future<ApiResponse<List<TransactionData>>> getTransactionHistory() async {
    _transactionData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.getTransactionHistory(token: token);
      final list = (response[Keys.data] as List)
          .map((e) => TransactionData.fromJson(e))
          .toList();
      _transactionData = ApiResponse.completed(list);
    } catch (e) {
      _transactionData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _transactionData;
  }

  ApiResponse<List<OfferHistoryData>> _offerHistoryData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<List<OfferHistoryData>> get offerHistoryData => _offerHistoryData;

  Future<ApiResponse<List<OfferHistoryData>>> getOfferCouponHistory() async {
    _offerHistoryData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.getOfferCouponHistory(token: token);
      final list = (response[Keys.data] as List)
          .map((e) => OfferHistoryData.fromJson(e))
          .toList();
      _offerHistoryData = ApiResponse.completed(list);
    } catch (e) {
      _offerHistoryData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _offerHistoryData;
  }

  ApiResponse<ApplyOfferCouponData?> _applyOfferCouponData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<ApplyOfferCouponData?> get applyOfferCouponData =>
      _applyOfferCouponData;

  void clearApplyOfferCoupon() {
    _applyOfferCouponData = ApiResponse.initial(Strings.noDataFound);
    notifyListeners();
  }

  Future<ApiResponse<ApplyOfferCouponData?>> applyOfferCoupon({
    required num amount,
    required String offerCouponCode,
    required String applyType,
  }) async {
    _applyOfferCouponData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.applyOfferCoupon(
        token: token,
        amount: amount,
        offerCouponCode: offerCouponCode,
        applyType: applyType,
      );
      if (response[Keys.data] != null &&
          response[Keys.data] is Map<String, dynamic>) {
        final data = ApplyOfferCouponData.fromJson(
          response[Keys.data] as Map<String, dynamic>,
        );
        _applyOfferCouponData = ApiResponse.completed(data);
      } else {
        _applyOfferCouponData = ApiResponse.completed(null);
      }
    } catch (e) {
      _applyOfferCouponData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _applyOfferCouponData;
  }

  ApiResponse<String?> _payNowData = ApiResponse.initial(Strings.noDataFound);

  ApiResponse<String?> get payNowData => _payNowData;

  ApiResponse<String?> _payViaUpiData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<String?> get payViaUpiData => _payViaUpiData;

  void clearPayNow() {
    _payNowData = ApiResponse.initial(Strings.noDataFound);
    notifyListeners();
  }

  Future<ApiResponse<String?>> payNow({
    required int shopId,
    required num amount,
    int? couponId,
    required String payoutMode,
    required String accountHolderName,
    required String upiId,
  }) async {
    _payNowData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.payNow(
        token: token,
        shopId: shopId,
        amount: amount,
        couponId: couponId,
        payoutMode: payoutMode,
        accountHolderName: accountHolderName,
        upiId: upiId,
      );
      final message =
          response[Keys.data]?.toString() ??
          response['message']?.toString() ??
          'Payment processed successfully';
      _payNowData = ApiResponse.completed(message);
    } catch (e) {
      _payNowData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _payNowData;
  }

  void clearPayViaUpi() {
    _payViaUpiData = ApiResponse.initial(Strings.noDataFound);
    notifyListeners();
  }

  Future<ApiResponse<String?>> payViaUpi({
    required OfferHistoryData offerHistoryData,
  }) async {
    _payViaUpiData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.payViaUpi(
        token: token,
        offerHistoryData: offerHistoryData,
      );
      _payViaUpiData = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _payViaUpiData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _payViaUpiData;
  }

  ApiResponse _updateCouponPaymentStatusResponse = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse get updateCouponPaymentStatusResponse =>
      _updateCouponPaymentStatusResponse;

  Future<ApiResponse> updateOfferCouponPaymentStatus({
    required int historyId,
    required int shopId,
    required String paymentStatus,
  }) async {
    _updateCouponPaymentStatusResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.updateOfferCouponPaymentStatus(
        token: token,
        historyId: historyId,
        shopId: shopId,
        paymentStatus: paymentStatus,
      );
      _updateCouponPaymentStatusResponse = ApiResponse.completed(
        response[Keys.data],
      );
    } catch (e) {
      _updateCouponPaymentStatusResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _updateCouponPaymentStatusResponse;
  }

  ApiResponse<List<OfferHistoryData>> _shopOfferHistoryData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<OfferHistoryData>> get shopOfferHistoryData =>
      _shopOfferHistoryData;

  Future<ApiResponse<List<OfferHistoryData>>> getShopOfferCouponHistory({
    required int shopId,
  }) async {
    _shopOfferHistoryData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.getShopOfferCouponHistory(
        token: token,
        shopId: shopId,
      );
      final list = (response[Keys.data] as List)
          .map((e) => OfferHistoryData.fromJson(e))
          .toList();
      _shopOfferHistoryData = ApiResponse.completed(list);
    } catch (e) {
      _shopOfferHistoryData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _shopOfferHistoryData;
  }

  void updateHistoryPaymentStatus({
    required OfferHistoryData item,
    required String paymentStatus,
  }) {
    final currentList = _shopOfferHistoryData.data;
    if (currentList == null || currentList.isEmpty) return;
    final index = currentList.indexWhere((element) => element.id == item.id);
    if (index == -1) return;
    final updatedList = List<OfferHistoryData>.from(currentList);
    updatedList[index].paymentStatus = paymentStatus;
    _shopOfferHistoryData = ApiResponse.completed(updatedList);
    notifyListeners();
  }

  ApiResponse<PaymentResponseData> _payBannerFeeData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<PaymentResponseData> get payBannerFeeData => _payBannerFeeData;

  Future<ApiResponse<PaymentResponseData>> payShopBannerFee({
    int chargeId = 1,
    required int shopId,
    required List<String> bannerSchedule,
  }) async {
    _payBannerFeeData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.payShopBannerFee(
        token: token,
        chargeId: chargeId,
        shopId: shopId,
        bannerSchedule: bannerSchedule,
      );
      final data = PaymentStatusModel.fromJson(response).data;
      _payBannerFeeData = ApiResponse.completed(data);
    } catch (e) {
      _payBannerFeeData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _payBannerFeeData;
  }

  ApiResponse _verifyBannerFeeData = ApiResponse.initial(Strings.noDataFound);

  ApiResponse get verifyBannerFeeData => _verifyBannerFeeData;

  Future<ApiResponse> verifyShopBannerFee({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    _verifyBannerFeeData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.verifyShopBannerFee(
        token: token,
        razorpayOrderId: razorpayOrderId,
        razorpayPaymentId: razorpayPaymentId,
        razorpaySignature: razorpaySignature,
      );
      final data =
          VerifyPaymentStatusModel.fromJson(response).data?.message ?? '';
      _verifyBannerFeeData = ApiResponse.completed(data);
    } catch (e) {
      _verifyBannerFeeData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _verifyBannerFeeData;
  }

  ApiResponse<List<BannerTransactionHistoryData>>
  _bannerTransactionHistoryData = ApiResponse.initial(Strings.noDataFound);

  ApiResponse<List<BannerTransactionHistoryData>>
  get bannerTransactionHistoryData => _bannerTransactionHistoryData;

  Future<ApiResponse<List<BannerTransactionHistoryData>>>
  getBannerFeeTransactionHistory() async {
    _bannerTransactionHistoryData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.getBannerFeeTransactionHistory(
        token: token,
      );
      final list = (response[Keys.data] as List)
          .map((e) => BannerTransactionHistoryData.fromJson(e))
          .toList();
      _bannerTransactionHistoryData = ApiResponse.completed(list);
    } catch (e) {
      _bannerTransactionHistoryData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _bannerTransactionHistoryData;
  }

  ApiResponse<String> _generateBannerInvoiceData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<String> get generateBannerInvoiceData =>
      _generateBannerInvoiceData;

  Future<ApiResponse<String>> generateBannerInvoice({
    required int bannerPaymentLog,
  }) async {
    _generateBannerInvoiceData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.generateBannerInvoice(
        token: token,
        bannerPaymentLog: bannerPaymentLog,
      );
      final invoiceUrl = response[Keys.data]?['invoiceUrl']?.toString() ?? '';
      _generateBannerInvoiceData = ApiResponse.completed(invoiceUrl);
    } catch (e) {
      _generateBannerInvoiceData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _generateBannerInvoiceData;
  }

  ApiResponse<BannerChargeData> _bannerChargeData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<BannerChargeData> get bannerChargeData => _bannerChargeData;

  Future<ApiResponse<BannerChargeData>> fetchBannerFee() async {
    _bannerChargeData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await offerService.fetchBannerFee(token: token);
      final data = BannerChargeModel.fromJson(response).data;
      _bannerChargeData = ApiResponse.completed(data);
    } catch (e) {
      _bannerChargeData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _bannerChargeData;
  }
}
