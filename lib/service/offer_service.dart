import 'dart:io';
import 'package:dio/dio.dart';
import 'package:mapman/model/offers_model.dart';
import 'package:mapman/model/transaction_model.dart';
import 'package:mapman/routes/api_routes.dart';
import 'package:mapman/utils/handlers/api_exception.dart';

class OfferService extends ApiRoutes {
  Future<Map<String, dynamic>> manageBannerImage({
    required String token,
    required BannerData banner,
  }) async {
    try {
      final formData = FormData.fromMap({
        "type": banner.type,
        'image': (banner.image is File)
            ? await MultipartFile.fromFile(
                banner.image.path,
                filename: banner.image.path.split('/').last,
              )
            : null,
        "shopId": banner.shopId,
        "bannerType": banner.bannerType,
        "bannerId": banner.id,
      });
      if (banner.bannerSchedule != null) {
        for (var i = 0; i < banner.bannerSchedule!.length; i++) {
          formData.fields.add(
            MapEntry('bannerSchedule', banner.bannerSchedule![i]),
          );
        }
      }
      final response = await dio.post(
        ApiRoutes.manageBannerImage,
        options: headerWithToken(token),
        data: formData,
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getShopBanners({
    required String token,
    required int shopId,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.fetchShopBanners,
        options: headerWithToken(token),
        queryParameters: {"shopId": shopId},
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> deleteBanner({
    required String token,
    required int bannerId,
    required int shopId,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.deleteBanner,
        options: headerWithToken(token),
        data: {"bannerId": bannerId, "shopId": shopId, "status": "inactive"},
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> manageOffers({
    required String token,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.manageOffers,
        options: headerWithToken(token),
        data: data,
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> fetchShopOffers({
    required String token,
    required int shopId,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.fetchShopOffers,
        options: headerWithToken(token),
        queryParameters: {"shopId": shopId},
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> deleteOffers({
    required String token,
    required int offerId,
    required int shopId,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.deleteOffers,
        options: headerWithToken(token),
        data: {"offerId": offerId, "shopId": shopId, "status": "inactive"},
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> fetchBackgroundImageData({
    required String token,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.fetchBackgroundImage,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> manageBannerText({
    required String token,
    required BannerData banner,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.manageBannerText,
        options: headerWithToken(token),
        data: {
          "shopId": banner.shopId,
          "bannerType": "text",
          "type": banner.type,
          "backgroundImage": banner.backgroundImage,
          "headerText": banner.headerText,
          "description": banner.description,
          "cta": banner.cta,
          "bannerId": banner.id,
          "bannerSchedule": banner.bannerSchedule,
          "font": banner.font,
          "fontColor": banner.fontColor,
          "headerColor": banner.headerColor,
          "backgroundColor": banner.backgroundColor,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> fetchAllOffers({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.fetchAllOffers,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> offerStatusOpen({
    required String token,
    required int offerId,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.offerStatusOpen,
        options: headerWithToken(token),
        queryParameters: {"offerId": offerId},
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> fetchMonthlyBanners({
    required String token,
    required String month,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.fetchMonthlyBanners,
        options: headerWithToken(token),
        queryParameters: {"month": month},
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> fetchDayBanners({
    required String token,
    required String date,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.fetchDayBanners,
        options: headerWithToken(token),
        queryParameters: {"date": date},
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> fetchAssignedCoupons({
    required String token,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.listAssignedCoupons,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> applyCoupons({
    required String token,
    required int couponId,
    required String couponCode,
  }) async {
    try {
      final Map<String, dynamic> data = {
        "couponId": couponId,
        "couponCode": couponCode,
      };
      final response = await dio.post(
        ApiRoutes.applyCoupons,
        options: headerWithToken(token),
        data: data,
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> scratchCoupon({
    required String token,
    required int couponId,
    required String couponCode,
  }) async {
    try {
      final Map<String, dynamic> data = {
        "couponId": couponId,
        "couponCode": couponCode,
      };
      final response = await dio.post(
        ApiRoutes.scratchCoupon,
        options: headerWithToken(token),
        data: data,
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getWalletBalance({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.walletBalance,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getTransactionHistory({
    required String token,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.getTransactionHistory,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getOfferCouponHistory({
    required String token,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.offerCouponHistory,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> applyOfferCoupon({
    required String token,
    required num amount,
    required String offerCouponCode,
    required String applyType,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.applyOfferCoupon,
        options: headerWithToken(token),
        data: {
          'amount': amount,
          'offerCouponCode': offerCouponCode,
          'applyType': applyType,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> payNow({
    required String token,
    required int shopId,
    required num amount,
    int? couponId,
    required String payoutMode,
    required String accountHolderName,
    required String upiId,
  }) async {
    try {
      final Map<String, dynamic> data = {
        'shopId': shopId,
        'amount': amount,
        if (couponId != null) 'couponId': couponId,
        'payoutMode': payoutMode,
        'accountHolderName': accountHolderName,
        'upiId': upiId,
      };
      final response = await dio.post(
        ApiRoutes.payNow,
        options: headerWithToken(token),
        data: data,
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> payViaUpi({
    required String token,
    required OfferHistoryData offerHistoryData,
  }) async {
    try {
      final Map<String, dynamic> data = {
        'shopId': offerHistoryData.shopId,
        "shopName": offerHistoryData.shopName,
        'amount': offerHistoryData.amount,
        "discount": offerHistoryData.couponDiscount,
        "totalPay": offerHistoryData.totalPay,
        "offerCouponCode": offerHistoryData.offerCouponCode,
        "paymentMethod": offerHistoryData.paymentMethod,
      };
      final response = await dio.post(
        ApiRoutes.payViaUpi,
        options: headerWithToken(token),
        data: data,
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getShopOfferCouponHistory({
    required String token,
    required int shopId,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.shopOfferCouponHistory,
        options: headerWithToken(token),
        data: {'shopId': shopId},
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> updateOfferCouponPaymentStatus({
    required String token,
    required int historyId,
    required int shopId,
    required String paymentStatus,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.offerCouponPaymentStatus,
        options: headerWithToken(token),
        data: {
          "historyId": historyId,
          "shopId": shopId,
          "paymentStatus": paymentStatus,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> payShopBannerFee({
    required String token,
    required int chargeId,
    required int shopId,
    required List<String> bannerSchedule,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.payShopBannerFee,
        options: headerWithToken(token),
        data: {
          "chargeId": chargeId,
          "shopId": shopId,
          "bannerSchedule": bannerSchedule,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> verifyShopBannerFee({
    required String token,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.verifyShopBannerFee,
        options: headerWithToken(token),
        data: {
          "razorpayOrderId": razorpayOrderId,
          "razorpayPaymentId": razorpayPaymentId,
          "razorpaySignature": razorpaySignature,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getBannerFeeTransactionHistory({
    required String token,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.bannerFeeTransactionHistory,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> generateBannerInvoice({
    required String token,
    required int bannerPaymentLog,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.generateBannerInvoice,
        options: headerWithToken(token),
        data: {"bannerPaymentLog": bannerPaymentLog},
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> fetchBannerFee({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.fetchBannerFee,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }
}
