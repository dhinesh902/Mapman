import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:mapman/utils/constants/keys.dart';

abstract class ApiRoutes {
  static final BaseOptions options = BaseOptions(
    baseUrl: baseUrl,
    contentType: 'application/json',
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
  );

  final Dio dio;

  ApiRoutes()
    : dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          contentType: 'application/json',
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      ) {
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        // This is the critical fix for Data Saver on mobile networks:
        // It forces Dart's HttpClient to respect Android's system proxy settings,
        // which Samsung's Data Saver often uses to route and compress traffic.
        client.findProxy = HttpClient.findProxyFromEnvironment;
        return client;
      },
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(requestBody: true, responseBody: true, error: true),
      );
    }
  }

  Options headerWithToken(String token) {
    return Options(headers: {Keys.userToken: token});
  }

  static const String defaultShopImageUrl =
      'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80';

  static const String baseUrl = 'https://api.mapman.in';

  // static const String baseUrl = 'https://2nb22tn8-3007.inc1.devtunnels.ms';

  static const String sendOTP = '/shop/auth/sendOtp';
  static const String sendMailOTP = '/shop/auth/sendEmailOtp';
  static const String verifyOTP = '/shop/auth/verifyOtp';
  static const String verifyEmailOtp = '/shop/auth/verifyEmailOtp';
  static const String updateSendOtp = '/shop/auth/updateSendOtp';
  static const String updateVerifyOtp = '/shop/auth/updateVerifyOtp';
  static const String getVersion = '/shop/getVersion';
  static const String checkEmailExists = '/shop/auth/checkEmailExists';
  static const String nonAuthendicateHome = '/shop/nonauthendicateHome';
  static const String logout = '/shop/auth/logout';
  static const String deleteAccount = '/shop/deleteAccount';
  static const String addFcmToken = '/shop/auth/addFcmToken';
  static const String addReview = '/shop/addReview';
  static const String updateProfile = '/shop/updateProfile';
  static const String getProfile = '/shop/getProfile';
  static const String reportIssue = '/shop/reportIssue';
  static const String shopRegister = '/shop/shopRegister';
  static const String home = '/shop/home';
  static const String addNewCategory = '/shop/addNewCategory';
  static const String deleteCategory = '/shop/deleteCategory';
  static const String searchShops = '/shop/search';
  static const String nonAuthendicateSearch = '/shop/nonauthendicateSearch';
  static const String fetchShop = '/shop/fetchShop';
  static const String shopList = '/shop/fetchShop';
  static const String saveShop = '/shop/saveShop';
  static const String fetchSavedShops = '/shop/fetchSavedShops';
  static const String deleteShopImage = '/shop/deleteShopImage';
  static const String videoRegister = '/shop/videoRegister';
  static const String myVideos = '/shop/myShopVideos';
  static const String viewedVideos = '/shop/viewedVideos';
  static const String fetchMyViewedVideos = '/shop/fetchMyViewedVideos';
  static const String updateVideoDetails = '/shop/updateVideoDetails';
  static const String deleteShop = '/shop/deleteShop';
  static const String replaceVideo = '/shop/replaceVideo';
  static const String deleteVideo = '/shop/deleteVideo';
  static const String fetchVideoById = '/shop/fetchVideoById';
  static const String saveOthersVideos = '/shop/saveOthersVideos';
  static const String fetchMySavedVideos = '/shop/fetchMySavedVideos';
  static const String getCategoryVideos = '/shop/getCategoryVideos';
  static const String allVideos = '/shop/allVideos';
  static const String analytics = '/shop/analytics';
  static const String getShopById = '/shop/getShopById';
  static const String addPoints = '/shop/addPoints';
  static const String fetchPoints = '/shop/fetchPoints';
  static const String fetchNotifications = '/shop/fetchNotifications';
  static const String notificationCount = '/shop/notificationCount';
  static const String notificationPreference = '/shop/notificationPreference';
  static const String notificationOpenStatus = '/shop/notificationOpenStatus';
  static const String fetchNotificationPreference =
      '/shop/fetchNotificationPreference';

  /* Offers */
  static const String manageBannerImage = '/shop/manageBannerImage';
  static const String manageBannerText = '/shop/manageBannerText';
  static const String fetchShopBanners = '/shop/fetchShopBanners';
  static const String deleteBanner = '/shop/deleteBanner';
  static const String manageOffers = '/shop/manageOffers';
  static const String fetchShopOffers = '/shop/fetchShopOffers';
  static const String deleteOffers = '/shop/deleteOffers';
  static const String fetchBackgroundImage = '/shop/fetchBackgroundImage';
  static const String fetchAllOffers = '/shop/fetchAllOffers';
  static const String offerStatusOpen = '/shop/offerStatusOpen';
  static const String fetchMonthlyBanners = '/shop/fetchMonthlyBanners';
  static const String fetchDayBanners = '/shop/fetchDayBanners';
  static const String listAssignedCoupons = '/shop/listAssignedCoupons';
  static const String applyCoupons = '/shop/applyCoupons';
  static const String scratchCoupon = '/shop/scratchCoupon';
  static const String walletBalance = '/shop/walletBalance';
  static const String payNow = '/shop/payNow';
  static const String payViaUpi = '/shop/payViaUpi';
  static const String getTransactionHistory = '/shop/transactionHistory';
  static const String offerCouponHistory = '/shop/offerCouponHistory';
  static const String addUpi = '/shop/addUpi';
  static const String fetchMyUpi = '/shop/fetchUpi';
  static const String fetchUpi = '/shop/fetchUserUpi';
  static const String applyOfferCoupon = '/shop/applyOfferCoupon';
  static const String shopOfferCouponHistory = '/shop/shopOfferCouponHistory';
  static const String offerCouponPaymentStatus =
      '/shop/offerCouponPaymentStatus';
  static const String payShopBannerFee = '/shop/payShopBannerFee';
  static const String verifyShopBannerFee = '/shop/verifyShopBannerFee';
  static const String bannerFeeTransactionHistory =
      '/shop/bannerFeeTransactionHistory';
  static const String generateBannerInvoice = '/shop/generateBannerInvoice';
  static const String fetchBannerFee = '/shop/fetchBannerFee';
}
