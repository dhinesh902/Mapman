import 'dart:io';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mapman/controller/auth_controller.dart';
import 'package:mapman/controller/home_controller.dart';
import 'package:mapman/controller/offer_controller.dart';
import 'package:mapman/controller/place_controller.dart';
import 'package:mapman/controller/profile_controller.dart';
import 'package:mapman/controller/video_controller.dart';
import 'package:mapman/firebase_options.dart';
import 'package:mapman/routes/app_routes.dart';
import 'package:mapman/routes/router.dart';
import 'package:mapman/utils/constants/keys.dart';
import 'package:mapman/utils/storage/session_manager.dart';
import 'package:mapman/utils/storage/video_cache_manager.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// Flutter Local Notifications Plugin
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

/// Tracks notification IDs already handled in this session to prevent duplicates.
final Set<String> _handledNotificationKeys = {};
const String _lastInitialMessageKey = 'last_initial_fcm_message_id';
bool pendingNotificationNavigation = false;

/// Local notification display
Future<void> showLocalNotification(RemoteMessage message) async {
  final notification = message.notification;
  final android = message.notification?.android;

  if (notification != null && android != null) {
    final String? msgId = message.messageId;
    if (msgId != null && _handledNotificationKeys.contains('fcm_$msgId')) {
      return;
    }
    if (msgId != null) {
      _handledNotificationKeys.add('fcm_$msgId');
    }

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'default_channel_id',
          'Default Channel',
          channelDescription: 'For showing order notifications',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/launcher_icon',
          autoCancel: true,
        );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

    final String notificationId =
        (message.data['notificationId'] ?? message.data['id'] ?? '').toString();
    final String payload = notificationId.isNotEmpty
        ? 'notifications:$notificationId'
        : 'notifications';

    await flutterLocalNotificationsPlugin.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: platformDetails,
      payload: payload,
    );
  }
}

/// Initialization for local notifications
Future<void> initializeLocalNotifications() async {
  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/launcher_icon');

  final DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  final InitializationSettings settings = InitializationSettings(
    android: androidSettings,
    iOS: iosSettings,
  );

  await flutterLocalNotificationsPlugin.initialize(
    settings: settings,
    onDidReceiveNotificationResponse: (response) {
      debugPrint("Notification tapped: ${response.payload}");
      if (response.id != null) {
        flutterLocalNotificationsPlugin.cancel(id: response.id!);
      }
      _handleNotificationNavigation(response.payload);
    },
    onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
  );

  final launchDetails = await flutterLocalNotificationsPlugin
      .getNotificationAppLaunchDetails();
  if (launchDetails != null &&
      launchDetails.didNotificationLaunchApp &&
      launchDetails.notificationResponse != null) {
    final response = launchDetails.notificationResponse!;
    if (response.id != null) {
      await flutterLocalNotificationsPlugin.cancel(id: response.id!);
    }
    _handleNotificationNavigation(response.payload);
  }
}

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  _handleNotificationNavigation(response.payload);
}

void _markNotificationOpenedFromPayload(String? payload) {
  if (payload == null || !payload.contains(':')) return;
  final parts = payload.split(':');
  if (parts.length < 2) return;
  final int? notificationId = int.tryParse(parts[1]);
  if (notificationId != null && notificationId > 0) {
    final context = rootNavigatorKey.currentContext;
    if (context != null) {
      context.read<HomeController>().getNotificationOpenStatus(
        notificationId: notificationId,
      );
    }
  }
}

void _handleNotificationNavigation(String? payload) {
  if (payload == null || !payload.startsWith('notifications')) return;

  _markNotificationOpenedFromPayload(payload);

  final String currentPath =
      AppRouter.router.routerDelegate.currentConfiguration.uri.path;

  if (currentPath == '/' || currentPath.isEmpty) {
    pendingNotificationNavigation = true;
    return;
  }

  if (currentPath != '/main_dashboard/notifications') {
    AppRouter.router.pushNamed(AppRoutes.notifications);
  }
}

Future<void> _handleFcmMessageOpen(RemoteMessage message) async {
  final String? msgId = message.messageId;
  if (msgId != null) {
    final lastId = SessionManager.getString(key: _lastInitialMessageKey);
    if (lastId == msgId || _handledNotificationKeys.contains('open_$msgId')) {
      return;
    }
    _handledNotificationKeys.add('open_$msgId');
    await SessionManager.setString(key: _lastInitialMessageKey, value: msgId);
  }

  final String notificationId =
      (message.data['notificationId'] ?? message.data['id'] ?? '').toString();
  final String payload = notificationId.isNotEmpty
      ? 'notifications:$notificationId'
      : 'notifications';
  _handleNotificationNavigation(payload);
}

Future<void> requestTrackingPermission() async {
  final status = await AppTrackingTransparency.trackingAuthorizationStatus;

  if (status == TrackingStatus.notDetermined) {
    final result = await AppTrackingTransparency.requestTrackingAuthorization();

    if (result == TrackingStatus.authorized) {
      debugPrint("Tracking Allowed");
    } else {
      debugPrint("Tracking Denied");
    }
  }
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('Background message: ${message.messageId}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  PaintingBinding.instance.imageCache
    ..maximumSize = 100
    ..maximumSizeBytes = 50 * 1024 * 1024;

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final sharedPrefs = await SessionManager.initialize();
  await VideoCacheManager.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: AuthController()),
        ChangeNotifierProvider.value(value: HomeController()),
        ChangeNotifierProvider.value(value: VideoController()),
        ChangeNotifierProvider.value(value: ProfileController()),
        ChangeNotifierProvider.value(value: PlaceController()),
        ChangeNotifierProvider.value(value: OfferController()),
      ],
      child: const MyApp(),
    ),
  );

  WidgetsBinding.instance.addPostFrameCallback((_) async {
    await requestTrackingPermission();

    await initializeLocalNotifications();

    final firebaseMessaging = FirebaseMessaging.instance;

    if (Platform.isIOS) {
      NotificationSettings settings = await firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (settings.authorizationStatus != AuthorizationStatus.authorized) {
        if (kDebugMode) print("User declined notifications");
      }
    }

    /// Background & foreground handlers
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    FirebaseMessaging.onMessage.listen((message) {
      if (message.notification != null) {
        showLocalNotification(message);
      }
    });

    final initialMessage = await firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      await _handleFcmMessageOpen(initialMessage);
    }

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('App opened from notification: ${message.messageId}');
      _handleFcmMessageOpen(message);
    });

    /// FCM token refresh
    firebaseMessaging.onTokenRefresh.listen((fcmToken) async {
      await sharedPrefs.setString(Keys.fcmToken, fcmToken);
      await AuthController().addFcmToken();
    });

    /// Initial token fetch (iOS retry after small delay)
    if (Platform.isIOS) {
      Future.delayed(const Duration(seconds: 2), () async {
        try {
          final token = await firebaseMessaging.getToken();
          if (token != null) {
            await sharedPrefs.setString(Keys.fcmToken, token);
            await AuthController().addFcmToken();
          }
        } catch (e) {
          if (kDebugMode) print("TOKEN FAILED: $e");
        }
      });
    } else {
      try {
        final token = await firebaseMessaging.getToken();
        if (token != null) {
          await sharedPrefs.setString(Keys.fcmToken, token);
          await AuthController().addFcmToken();
        }
      } catch (e) {
        if (kDebugMode) print("Error getting token: $e");
      }
    }

    /// iOS foreground notification display
    await firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  });

  const fatalError = true;

  /// Non-async exceptions
  FlutterError.onError = (errorDetails) {
    if (fatalError) {
      /// If you want to record a "fatal" exception
      FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);

      /// ignore: dead_code
    } else {
      /// If you want to record a "non-fatal" exception
      FirebaseCrashlytics.instance.recordFlutterError(errorDetails);
    }
  };

  /// Async exceptions
  PlatformDispatcher.instance.onError = (error, stack) {
    if (fatalError) {
      /// If you want to record a "fatal" exception
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);

      /// ignore: dead_code
    } else {
      /// If you want to record a "non-fatal" exception
      FirebaseCrashlytics.instance.recordError(error, stack);
    }
    return true;
  };
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  static FirebaseAnalyticsObserver observer = FirebaseAnalyticsObserver(
    analytics: analytics,
  );

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Keep the screen awake when the app starts in the foreground
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      WakelockPlus.enable();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      WakelockPlus.disable();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Mapman',
      debugShowCheckedModeBanner: false,
      routerConfig: AppRouter.router,
    );
  }
}
