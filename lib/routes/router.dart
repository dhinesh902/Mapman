import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:go_router/go_router.dart';
import 'package:mapman/main.dart';
import 'package:mapman/model/profile_model.dart';
import 'package:mapman/model/shop_detail_model.dart';
import 'package:mapman/model/video_model.dart';
import 'package:mapman/routes/app_routes.dart';
import 'package:mapman/utils/constants/keys.dart';
import 'package:mapman/views/auth_screens/login.dart';
import 'package:mapman/views/auth_screens/login_profile.dart';
import 'package:mapman/views/auth_screens/onboard.dart';
import 'package:mapman/views/auth_screens/splash.dart';
import 'package:mapman/model/offers_model.dart';
import 'package:mapman/views/main_dashboard/profile/banner_offers/banner_schedule.dart';
import 'package:mapman/views/main_dashboard/profile/banner_offers/banner_transaction_history.dart';
import 'package:mapman/views/main_dashboard/profile/banner_offers/banners_offers.dart';
import 'package:mapman/views/main_dashboard/profile/banner_offers/create_make_your_banner.dart';
import 'package:mapman/views/main_dashboard/profile/banner_offers/invoice_pdf.dart';
import 'package:mapman/views/main_dashboard/profile/banner_offers/make_your_banner.dart';
import 'package:mapman/views/main_dashboard/profile/banner_offers/make_your_offer.dart';
import 'package:mapman/views/main_dashboard/profile/banner_offers/select_banners.dart';
import 'package:mapman/views/main_dashboard/profile/banner_offers/upload_make_your_banner.dart';
import 'package:mapman/views/main_dashboard/profile/payment_screen.dart';
import 'package:mapman/views/main_dashboard/profile/shop_detail/edit_shop_details.dart';
import 'package:mapman/views/main_dashboard/profile/shop_detail/pay_now.dart';
import 'package:mapman/views/main_dashboard/profile/shop_detail/shop_list.dart';
import 'package:mapman/views/main_dashboard/home/home.dart';
import 'package:mapman/views/main_dashboard/home/saved_videos.dart';
import 'package:mapman/views/main_dashboard/main_dashboard.dart';
import 'package:mapman/views/main_dashboard/map/maps.dart';
import 'package:mapman/views/main_dashboard/profile/profile.dart';
import 'package:mapman/views/main_dashboard/profile/shop_detail/shop_transaction_history.dart';
import 'package:mapman/views/main_dashboard/profile/shop_detail/view_coupons.dart';
import 'package:mapman/views/main_dashboard/video/videos.dart';
import 'package:mapman/views/main_dashboard/notification/notification_settings.dart';
import 'package:mapman/views/main_dashboard/notification/notification_video.dart';
import 'package:mapman/views/main_dashboard/notification/notifications.dart';
import 'package:mapman/views/main_dashboard/notification/viewed_videos.dart';
import 'package:mapman/views/main_dashboard/profile/edit_profile.dart';
import 'package:mapman/views/main_dashboard/profile/help_and_support.dart';
import 'package:mapman/views/main_dashboard/profile/report_issue.dart';
import 'package:mapman/views/main_dashboard/profile/add_shop_detail.dart';
import 'package:mapman/views/main_dashboard/profile/privacy_policy.dart';
import 'package:mapman/views/main_dashboard/profile/shop_detail/enter_location.dart';
import 'package:mapman/views/main_dashboard/profile/shop_detail/enter_your_location.dart';
import 'package:mapman/views/main_dashboard/profile/shop_detail/register_shop_detail.dart';
import 'package:mapman/views/main_dashboard/profile/shop_detail/search_location.dart';
import 'package:mapman/views/main_dashboard/profile/shop_detail/shop_analytics.dart';
import 'package:mapman/views/main_dashboard/profile/shop_detail/shop_detail.dart';
import 'package:mapman/views/main_dashboard/profile/terms_and_conditions.dart';
import 'package:mapman/views/main_dashboard/video/all_videos.dart';
import 'package:mapman/views/main_dashboard/video/replace_video.dart';
import 'package:mapman/views/main_dashboard/video/single_video_screen.dart';
import 'package:mapman/views/main_dashboard/video/upload_video.dart';
import 'package:mapman/views/main_dashboard/home/all_offers.dart';
import 'package:mapman/views/main_dashboard/home/coupons.dart';
import 'package:mapman/views/main_dashboard/profile/transaction_history.dart';
import 'package:mapman/views/main_dashboard/profile/wallets.dart';

class AppRouter {
  static FirebaseAnalytics? get analytics {
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseAnalytics.instance;
      }
    } catch (_) {}
    return null;
  }

  static FirebaseAnalyticsObserver? get observer {
    final analyticsInstance = analytics;
    if (analyticsInstance != null) {
      return FirebaseAnalyticsObserver(analytics: analyticsInstance);
    }
    return null;
  }

  static final router = GoRouter(
    observers: [if (observer != null) observer!],
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: AppRoutes.splashScreen,
        builder: (context, state) => SplashScreen(),
      ),
      GoRoute(
        path: '/onboard_screen',
        name: AppRoutes.onboardScreen,
        builder: (context, state) => OnboardScreen(),
        routes: [
          GoRoute(
            path: '/privacy_policy',
            name: AppRoutes.privacyPolicy,
            builder: (context, state) => PrivacyPolicy(),
          ),
        ],
      ),
      GoRoute(
        path: '/login',
        name: AppRoutes.login,
        builder: (context, state) => Login(),
        routes: [
          GoRoute(
            path: '/terms_and_conditions',
            name: AppRoutes.termsAndConditions,
            builder: (context, state) => TermsAndConditions(),
          ),
        ],
      ),
      GoRoute(
        path: '/login_profile',
        name: AppRoutes.loginProfile,
        builder: (context, state) => LoginProfile(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          final bool isLogin = state.extra is bool
              ? state.extra as bool
              : false;
          return MainDashboard(
            navigationShell: navigationShell,
            isLogin: isLogin,
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/main_dashboard',
                name: AppRoutes.mainDashboard,
                builder: (context, state) => const Home(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/main_dashboard/maps',
                builder: (context, state) => const Maps(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/main_dashboard/videos',
                builder: (context, state) => const Videos(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/main_dashboard/profile',
                builder: (context, state) => const Profile(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/main_dashboard/notifications',
        name: AppRoutes.notifications,
        builder: (context, state) => Notifications(),
        routes: [
          GoRoute(
            path: 'notification_settings',
            name: AppRoutes.notificationSettings,
            builder: (context, state) => NotificationSettings(),
            routes: [
              GoRoute(
                path: 'viewed_videos',
                name: AppRoutes.viewedVideos,
                builder: (context, state) => ViewedVideos(),
              ),
              GoRoute(
                path: 'notification_video_screen',
                name: AppRoutes.notificationVideoScreen,
                builder: (context, state) {
                  final data = state.extra as Map<String, dynamic>;
                  return NotificationVideoScreen(
                    videosData: data[Keys.notificationVideo] as VideosData,
                    isMyVideos: data[Keys.isMyVideos] as bool,
                  );
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/main_dashboard/saved_videos',
        name: AppRoutes.savedVideos,
        builder: (context, state) => SavedVideos(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/main_dashboard/all_offers',
        name: AppRoutes.allOffers,
        builder: (context, state) => const AllOffersPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/main_dashboard/upload_video',
        name: AppRoutes.uploadVideo,
        builder: (context, state) =>
            UploadVideo(videosData: state.extra as VideosData),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/main_dashboard/replace_video',
        name: AppRoutes.replaceVideo,
        builder: (context, state) =>
            ReplaceVideo(videosData: state.extra as VideosData),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/main_dashboard/single_video_screen',
        name: AppRoutes.singleVideoScreen,
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>;
          final videosDataValue = data[Keys.videosData];

          List<VideosData> videosList;
          int initialIndex = 0;

          if (videosDataValue is List<VideosData>) {
            videosList = videosDataValue;
            initialIndex = (data[Keys.initialIndex] as int?) ?? 0;
          } else if (videosDataValue is VideosData) {
            videosList = [videosDataValue];
            initialIndex = 0;
          } else {
            videosList = [];
            initialIndex = 0;
          }

          initialIndex = initialIndex.clamp(
            0,
            videosList.isNotEmpty ? videosList.length - 1 : 0,
          );

          return SingleVideoScreen(
            videosData: videosList,
            isMyVideos: (data[Keys.isMyVideos] as bool?) ?? false,
            initialIndex: initialIndex,
          );
        },
        routes: [
          GoRoute(
            path: 'shop_detail',
            name: AppRoutes.shopDetail,
            builder: (context, state) => ShopDetail(shopId: state.extra as int),
            routes: [
              GoRoute(
                path: 'pay_now',
                name: AppRoutes.payNow,
                builder: (context, state) {
                  final map = state.extra as Map<String, dynamic>;
                  int shopId = map["shopId"] as int;
                  String shopName = map["shopName"] as String;
                  return PayNow(shopId: shopId, shopName: shopName);
                },
                routes: [
                  GoRoute(
                    path: 'view_coupons',
                    name: AppRoutes.viewCoupons,
                    builder: (context, state) {
                      int? shopId;
                      num? amount;
                      if (state.extra is int) {
                        shopId = state.extra as int;
                      } else if (state.extra is Map) {
                        final map = state.extra as Map;
                        shopId = map['shopId'] as int?;
                        amount = map['amount'] as num?;
                      }
                      return ViewCoupons(shopId: shopId, amount: amount);
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/main_dashboard/edit_profile',
        name: AppRoutes.editProfile,
        builder: (context, state) =>
            EditProfile(profileData: state.extra as ProfileData),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/main_dashboard/wallets',
        name: AppRoutes.wallets,
        builder: (context, state) {
          return WalletsPage();
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/main_dashboard/transaction_history',
        name: AppRoutes.transactionHistory,
        builder: (context, state) {
          return const TransactionHistoryPage();
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/main_dashboard/coupons',
        name: AppRoutes.coupons,
        builder: (context, state) => const CouponsPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/main_dashboard/all_videos',
        name: AppRoutes.allVideos,
        builder: (context, state) => AllVideos(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/main_dashboard/help_and_support',
        name: AppRoutes.helpAndSupport,
        builder: (context, state) => HelpAndSupport(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/main_dashboard/report_issue',
        name: AppRoutes.reportIssue,
        builder: (context, state) => const ReportIssue(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/main_dashboard/payment_screen',
        name: AppRoutes.paymentScreen,
        builder: (context, state) {
          return PaymentScreen(amount: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/main_dashboard/banners_offers',
        name: AppRoutes.bannersOffers,
        builder: (context, state) => BannersOffers(),
        routes: [
          GoRoute(
            path: 'make_your_offer',
            name: AppRoutes.makeYourOffer,
            builder: (context, state) =>
                MakeYourOffer(offerData: state.extra as OfferData?),
          ),
          GoRoute(
            path: 'make_your_own_banner',
            name: AppRoutes.makeYourOwnBanner,
            builder: (context, state) => MakeYourOwnBanner(),
            routes: [
              GoRoute(
                path: 'create_make_your_own_banner',
                name: AppRoutes.createMakeYourOwnBanner,
                builder: (context, state) =>
                    CreateMakeYourBanner(banner: state.extra as BannerData?),
                routes: [
                  GoRoute(
                    path: 'select_banner',
                    name: AppRoutes.selectBanner,
                    builder: (context, state) => SelectBanners(),
                  ),
                ],
              ),
              GoRoute(
                path: 'upload_make_your_own_banner',
                name: AppRoutes.uploadMakeYourOwnBanner,
                builder: (context, state) =>
                    UploadMakeYourBanner(banner: state.extra as BannerData?),
              ),
              GoRoute(
                path: 'bannerSchedule',
                name: AppRoutes.bannerSchedule,
                builder: (context, state) => BannerSchedule(),
              ),
              GoRoute(
                path: 'banner_transaction_history',
                name: AppRoutes.bannerTransactionHistory,
                builder: (context, state) => BannerTransactionHistory(),
                routes: [
                  GoRoute(
                    path: 'invoice_pdf',
                    name: AppRoutes.invoicePdf,
                    builder: (context, state) =>
                        InvoicePdf(pdfUrl: state.extra as String),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/main_dashboard/add_shop_detail',
        name: AppRoutes.addShopDetail,
        builder: (context, state) => AddShopDetail(),
        routes: [
          GoRoute(
            path: 'register_shop_detail',
            name: AppRoutes.registerShopDetail,
            builder: (context, state) => RegisterShopDetail(),
            routes: [
              GoRoute(
                path: 'enter_location',
                name: AppRoutes.enterLocation,
                builder: (context, state) => EnterLocation(),
                routes: [
                  GoRoute(
                    path: 'enter_your_location',
                    name: AppRoutes.enterYourLocation,
                    builder: (context, state) => EnterYourLocation(),
                    routes: [
                      GoRoute(
                        path: 'search_location',
                        name: AppRoutes.searchLocation,
                        builder: (context, state) => SearchLocation(),
                      ),
                    ],
                  ),
                ],
              ),
              GoRoute(
                path: 'analytics',
                name: AppRoutes.analytics,
                builder: (context, state) => ShopAnalytics(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/main_dashboard/shop_list',
        name: AppRoutes.shopList,
        builder: (context, state) => const ShopListScreen(),
        routes: [
          GoRoute(
            path: 'edit_shop_detail',
            name: AppRoutes.editShopDetail,
            builder: (context, state) {
              final shopDetail = state.extra as ShopDetailData;
              return EditShopDetail(shopDetailData: shopDetail);
            },
          ),
          GoRoute(
            path: 'shop_transaction_history',
            name: AppRoutes.shopTransactionHistory,
            builder: (context, state) {
              return ShopTransactionHistory(shopId: state.extra as int);
            },
          ),
        ],
      ),
    ],
  );
}
