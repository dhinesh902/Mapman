import 'package:flutter/cupertino.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mapman/model/home_model.dart';
import 'package:mapman/model/notification_model.dart';
import 'package:mapman/model/shop_search_data.dart';
import 'package:mapman/service/home_service.dart';
import 'package:mapman/utils/constants/enums.dart';
import 'package:mapman/utils/constants/keys.dart';
import 'package:mapman/utils/constants/strings.dart';
import 'package:mapman/utils/handlers/api_response.dart';
import 'package:mapman/utils/storage/session_manager.dart';

class HomeController extends ChangeNotifier {
  final HomeService homeService = HomeService();
  int _currentPage = 0;

  int get currentPage => _currentPage;

  set setCurrentPage(int value) {
    _currentPage = value;
    notifyListeners();
  }

  bool _focusSearchOnMap = false;

  bool get focusSearchOnMap => _focusSearchOnMap;

  set setFocusSearchOnMap(bool value) {
    _focusSearchOnMap = value;
    notifyListeners();
  }

  String? _searchCategory;

  String? get searchCategory => _searchCategory;

  set setSearchCategory(String? value) {
    _searchCategory = value;
    notifyListeners();
  }

  double _nearByShopHeight = 0.0;

  double get nearByShopHeight => _nearByShopHeight;

  set setNearByShopHeight(double value) {
    _nearByShopHeight = value;
    notifyListeners();
  }

  int _carousalCurrentIndex = 0;

  int get carousalCurrentIndex => _carousalCurrentIndex;

  void setCarousalIndex(int index) {
    _carousalCurrentIndex = index;
    notifyListeners();
  }

  int _homeBannerCurrentIndex = 0;

  int get homeBannerCurrentIndex => _homeBannerCurrentIndex;

  void setHomeBannerCurrentIndex(int index) {
    _homeBannerCurrentIndex = index;
    notifyListeners();
  }

  bool _isShowAddNearBy = false;

  bool get isShowAddNearBy => _isShowAddNearBy;

  set setIsShowAddNearBy(bool value) {
    _isShowAddNearBy = value;
    notifyListeners();
  }

  /// Notification
  NotificationPreferenceData _initialPreferenceData =
      NotificationPreferenceData();

  NotificationPreferenceData _preferenceData = NotificationPreferenceData();

  NotificationPreferenceData get preferenceData => _preferenceData;

  void initPreferences(NotificationPreferenceData data) {
    _preferenceData = NotificationPreferenceData(
      enableNotifications: data.enableNotifications,
      savedVideo: data.savedVideo,
      newVideo: data.newVideo,
      newShop: data.newShop,
    );

    _initialPreferenceData = NotificationPreferenceData(
      enableNotifications: data.enableNotifications,
      savedVideo: data.savedVideo,
      newVideo: data.newVideo,
      newShop: data.newShop,
    );

    notifyListeners();
  }

  void updatePreferences({
    int? enableNotifications,
    int? savedVideo,
    int? newVideo,
    int? newShop,
  }) {
    if (enableNotifications != null) {
      _preferenceData.enableNotifications = enableNotifications;
    }

    if (savedVideo != null) {
      _preferenceData.savedVideo = savedVideo;
    }

    if (newVideo != null) {
      _preferenceData.newVideo = newVideo;
    }

    if (newShop != null) {
      _preferenceData.newShop = newShop;
    }

    notifyListeners();
  }

  bool get hasUnsavedChanges {
    return _preferenceData.enableNotifications !=
            _initialPreferenceData.enableNotifications ||
        _preferenceData.savedVideo != _initialPreferenceData.savedVideo ||
        _preferenceData.newVideo != _initialPreferenceData.newVideo ||
        _preferenceData.newShop != _initialPreferenceData.newShop;
  }

  String? _category;

  String? get category => _category;

  set setSelectedCategory(String? value) {
    _category = value;
    notifyListeners();
  }

  /// -------------------------- API FUNCTIONS --------------------------

  List<String> _categories = [];

  List<String> get categories => _categories;

  List<Category> _homeCategories = [];

  List<Category> get homeCategories => _homeCategories;

  /// Add response

  ApiResponse _apiResponse = ApiResponse.initial(Strings.noDataFound);

  ApiResponse get apiResponse => _apiResponse;

  ApiResponse _notificationCountResponse = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse get notificationCountResponse => _notificationCountResponse;

  ApiResponse _notificationStatusResponse = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse get notificationStatusResponse => _notificationStatusResponse;

  ApiResponse _newCategoryResponse = ApiResponse.initial(Strings.noDataFound);

  ApiResponse get newCategoryResponse => _newCategoryResponse;

  /// Home data
  ApiResponse<HomeData> _homeData = ApiResponse.initial(Strings.noDataFound);

  ApiResponse<HomeData> get homeData => _homeData;

  /// Home data
  ApiResponse<VersionData> _versionData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<VersionData> get versionData => _versionData;

  ///Maps Data
  ApiResponse<List<ShopSearchData>> _shopSearchData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<List<ShopSearchData>> get shopSearchData => _shopSearchData;

  ApiResponse<List<ShopSearchData>> _nearByShopData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<List<ShopSearchData>> get nearByShopData => _nearByShopData;

  Position? _currentPosition;

  Position? get currentPosition => _currentPosition;

  set setCurrentPosition(Position? value) {
    _currentPosition = value;
    notifyListeners();
  }

  ///Notification data
  ApiResponse<NotificationPreferenceData> _notificationPreferenceData =
      ApiResponse.initial(Strings.noDataFound);

  ApiResponse<NotificationPreferenceData> get notificationPreferenceData =>
      _notificationPreferenceData;

  ApiResponse<List<NotificationsData>> _notificationsData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<List<NotificationsData>> get notificationsData =>
      _notificationsData;

  int _page = 1;

  bool _isFetchingMore = false;

  bool get isFetchingMore => _isFetchingMore;

  bool _hasMoreData = false;

  bool get hasMoreData => _hasMoreData;

  static const int _batchSize = 30;

  Future<ApiResponse<HomeData>> getHome() async {
    _homeData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      dynamic response;
      if (token.isNotEmpty) {
        response = await homeService.getHome(token: token);
      } else {
        response = await homeService.nonAuthendiCateHome();
      }
      final data = response[Keys.data];
      if (data != null && data is Map<String, dynamic>) {
        _homeData = ApiResponse.completed(HomeData.fromJson(data));
      } else {
        _homeData = ApiResponse.completed(null);
      }
      _categories = (_homeData.data?.category ?? [])
          .where(
            (item) =>
                (item.categoryName?.isNotEmpty ?? false) &&
                item.categoryName!.toLowerCase() != 'others',
          )
          .map((item) => item.categoryName!)
          .toList();

      _homeCategories = (_homeData.data?.category ?? [])
        ..sort((a, b) {
          final aIsOthers = a.categoryName?.toLowerCase() == 'others';
          final bIsOthers = b.categoryName?.toLowerCase() == 'others';

          if (aIsOthers && !bIsOthers) return 1;
          if (!aIsOthers && bIsOthers) return -1;
          return 0;
        });

      _homeCategories = _homeCategories
          .where(
            (item) =>
                item.categoryType?.toLowerCase() == 'default' ||
                item.categoryName?.toLowerCase() == 'others',
          )
          .toList();
      SessionManager.setRating(status: _homeData.data?.reviewStatus ?? false);
    } catch (e) {
      _homeData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _homeData;
  }

  final List<String> _iconMap = [
    'theater',
    'restaurant',
    'hospital',
    'bar',
    'grocery',
    'textile',
    'resort',
    'bunk',
    'spa',
    'hotel',
    'jewellery',
    'furniture',
    'salons',
  ];

  Future<ApiResponse<List<ShopSearchData>>> getSearchShops({
    required String input,
  }) async {
    _shopSearchData = ApiResponse.loading(Strings.loading);
    notifyListeners();

    try {
      final token = SessionManager.getToken() ?? '';
      dynamic response;
      if (token.isEmpty) {
        response = await homeService.nonauthendicateSearch(
          input: input.toLowerCase() == "others" ? 'all' : input,
        );
      } else {
        response = await homeService.getSearchShops(
          token: token,
          input: input.toLowerCase() == "others" ? 'all' : input,
        );
      }
      final data = response[Keys.data];
      if (data != null && data is List) {
        final shopList = data
            .map((e) => ShopSearchData.fromJson(e as Map<String, dynamic>))
            .toList();

        final resultList = input.toLowerCase() == "others"
            ? shopList.where((shop) {
                final category = shop.category?.toLowerCase() ?? '';
                return !_iconMap.contains(category);
              }).toList()
            : shopList;
        _shopSearchData = ApiResponse.completed(resultList);
      } else {
        _shopSearchData = ApiResponse.completed([]);
      }
    } catch (e) {
      _shopSearchData = ApiResponse.error(e.toString());
    }

    notifyListeners();
    return _shopSearchData;
  }

  Future<Position> _getCurrentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) return lastKnown;
      throw Exception('Location services are disabled');
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) return lastKnown;
      throw Exception('Location permission denied');
    }

    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 5),
      );
    } catch (_) {
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) return lastKnown;
      rethrow;
    }
  }

  Future<void> filterNearbyShops() async {
    _nearByShopData = ApiResponse.loading(Strings.loading);
    notifyListeners();

    try {
      Position? position = _currentPosition;
      if (position == null) {
        try {
          position = await _getCurrentLocation();
          _currentPosition = position;
        } catch (e) {
          position = null;
          _currentPosition = null;
        }
      }

      final List<ShopSearchData> allShops = shopSearchData.data ?? [];

      final List<ShopSearchData> nearbyShops = allShops.where((shop) {
        final double? lat = double.tryParse(shop.lat ?? '');
        final double? lng = double.tryParse(shop.long ?? '');
        return lat != null && lng != null;
      }).toList();

      if (position != null) {
        nearbyShops.sort((a, b) {
          final double latA = double.parse(a.lat!);
          final double lngA = double.parse(a.long!);

          final double latB = double.parse(b.lat!);
          final double lngB = double.parse(b.long!);

          final double distanceA = Geolocator.distanceBetween(
            position!.latitude,
            position.longitude,
            latA,
            lngA,
          );

          final double distanceB = Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
            latB,
            lngB,
          );

          return distanceA.compareTo(distanceB);
        });
      }

      _nearByShopData = ApiResponse.completed(nearbyShops);
    } catch (e) {
      _nearByShopData = ApiResponse.error(e.toString());
    }

    notifyListeners();
  }

  /// Notification data
  Future<ApiResponse> addNotificationPreference({
    required NotificationPreferenceData preference,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.addNotificationPreference(
        token: token,
        preference: preference,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  /// Update notification open status locally
  void updateNotificationStatusLocally(int notificationId) {
    if (_notificationsData.status == Status.COMPLETED &&
        _notificationsData.data != null) {
      final index = _notificationsData.data!.indexWhere(
        (notification) => notification.id == notificationId,
      );
      if (index != -1) {
        _notificationsData.data![index].openStatus = 'opened';
        notifyListeners();
      }
    }
  }

  Future<ApiResponse> getNotificationOpenStatus({
    required int notificationId,
  }) async {
    // Update local state immediately
    updateNotificationStatusLocally(notificationId);

    _notificationStatusResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getNotificationOpenStatus(
        token: token,
        notificationId: notificationId,
      );
      _notificationStatusResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _notificationStatusResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _notificationStatusResponse;
  }

  Future<ApiResponse<NotificationPreferenceData>>
  getNotificationPreference() async {
    _notificationPreferenceData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getNotificationPreference(
        token: token,
      );
      final data = response[Keys.data];
      if (data != null && data is Map<String, dynamic>) {
        _notificationPreferenceData = ApiResponse.completed(
          NotificationPreferenceData.fromJson(data),
        );
      } else {
        _notificationPreferenceData = ApiResponse.completed(null);
      }
    } catch (e) {
      _notificationPreferenceData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _notificationPreferenceData;
  }

  Future<ApiResponse<List<NotificationsData>>> getNotifications({
    int page = 1,
  }) async {
    if (page == 1) {
      _notificationsData = ApiResponse.loading(Strings.loading);
      _hasMoreData = false;
      notifyListeners();
    }

    try {
      final String token = SessionManager.getToken() ?? '';
      final response = await homeService.getNotifications(
        token: token,
        page: page,
      );

      final List list = response[Keys.data] ?? [];
      final List<NotificationsData> newNotifications = list
          .map((e) => NotificationsData.fromJson(e))
          .toList();

      if (page == 1) {
        _notificationsData = ApiResponse.completed(newNotifications);
        _page = 1;
        _hasMoreData = newNotifications.length % _batchSize == 0;
      } else {
        if (newNotifications.isEmpty) {
          _hasMoreData = false;
        } else {
          final existingIds = _notificationsData.data!.map((e) => e.id).toSet();

          final uniqueNotifications = newNotifications
              .where((e) => !existingIds.contains(e.id))
              .toList();

          _notificationsData.data!.addAll(uniqueNotifications);
          _page = page;

          _hasMoreData = _notificationsData.data!.length % _batchSize == 0;
        }
      }
    } catch (e) {
      if (page == 1) {
        _notificationsData = ApiResponse.error(e.toString());
      } else {
        debugPrint('Error loading more notifications: $e');
      }
    }

    notifyListeners();
    return _notificationsData;
  }

  Future<void> loadMoreNotifications() async {
    if (_isFetchingMore || !_hasMoreData) return;

    _isFetchingMore = true;
    notifyListeners();

    await getNotifications(page: _page + 1);

    _isFetchingMore = false;
    notifyListeners();
  }

  void resetPagination() {
    _page = 1;
    _hasMoreData = false;
    _isFetchingMore = false;
  }

  Future<ApiResponse> getNotificationCount() async {
    _notificationCountResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final String token = SessionManager.getToken() ?? '';
      final response = await homeService.getNotificationCount(token: token);
      _notificationCountResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _notificationCountResponse = ApiResponse.error(e.toString());
    }

    notifyListeners();
    return _notificationCountResponse;
  }

  /// Add Shop Category
  Future<ApiResponse> addNewCategory({required String categoryName}) async {
    _newCategoryResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.addNewCategory(
        token: token,
        categoryName: categoryName,
      );
      _newCategoryResponse = ApiResponse.completed(response[Keys.data]);
      await getHome();
      setSelectedCategory = categoryName;
    } catch (e) {
      _newCategoryResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _newCategoryResponse;
  }

  Future<ApiResponse> deleteCategory({required String categoryName}) async {
    _newCategoryResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.deleteCategory(
        token: token,
        categoryName: categoryName,
      );
      _newCategoryResponse = ApiResponse.completed(response[Keys.data]);
      await getHome();
      if (_category?.toLowerCase() == categoryName.toLowerCase()) {
        _category = null;
      }
    } catch (e) {
      _newCategoryResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _newCategoryResponse;
  }

  void removeCategoryLocally(String categoryName) {
    _categories.remove(categoryName);
    if (_category?.toLowerCase() == categoryName.toLowerCase()) {
      _category = null;
    }
    notifyListeners();
  }

  Future<ApiResponse<VersionData>> getVersion() async {
    _versionData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await homeService.getVersion(token: token);
      final data = response[Keys.data];
      if (data != null && data is Map<String, dynamic>) {
        _versionData = ApiResponse.completed(VersionData.fromJson(data));
      } else {
        _versionData = ApiResponse.completed(null);
      }
    } catch (e) {
      _versionData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _versionData;
  }
}
