import 'package:flutter/cupertino.dart';
import 'package:mapman/model/analytics_model.dart';
import 'package:mapman/model/profile_model.dart';
import 'package:mapman/model/shop_detail_model.dart';
import 'package:mapman/service/profile_service.dart';
import 'package:mapman/utils/constants/keys.dart';
import 'package:mapman/utils/constants/strings.dart';
import 'package:mapman/utils/handlers/api_response.dart';
import 'package:mapman/utils/storage/session_manager.dart';

class ProfileController extends ChangeNotifier {
  final ProfileService profileService = ProfileService();

  bool _isActive = false;

  bool get isActive => _isActive;

  set setIsActive(bool value) {
    _isActive = value;
    notifyListeners();
  }

  bool _isActiveWhatsappNumber = false;

  bool get isActiveWhatsappNumber => _isActiveWhatsappNumber;

  set setIsActiveWhatsappNumber(bool value) {
    _isActiveWhatsappNumber = value;
    notifyListeners();
  }

  /// SHOP DETAILS UPDATE

  List<String?> _shopImages = List.generate(4, (index) => null);

  List<String?> get shopImages => _shopImages;

  set setShopImages(List<String?> value) {
    _shopImages = value;
    notifyListeners();
  }

  void removeShopImageAt(int index) {
    if (index < 0 || index >= _shopImages.length) return;
    _shopImages[index] = null;
    notifyListeners();
  }

  /// ----------------------------- API FUNCTIONS -----------------------------
  static const int _batchSize = 30;

  ApiResponse _apiResponse = ApiResponse.initial(Strings.noDataFound);

  ApiResponse get apiResponse => _apiResponse;

  ApiResponse _deleteShopResponse = ApiResponse.initial(Strings.noDataFound);

  ApiResponse get deleteShopResponse => _deleteShopResponse;

  ApiResponse _deleteShopImageResponse = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse get deleteShopImageResponse => _deleteShopImageResponse;

  ApiResponse<ProfileData> _profileData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<ProfileData> get profileData => _profileData;

  final ApiResponse<ShopDetailData> _shopDetailData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<ShopDetailData> get shopDetailData => _shopDetailData;

  ApiResponse<AnalyticsData> _analyticsData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<AnalyticsData> get analyticsData => _analyticsData;

  /// Fetch Shops data
  ApiResponse<List<ShopDetailData>> _fetchSavedShop = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<List<ShopDetailData>> get fetchSavedShop => _fetchSavedShop;

  /// Fetch Shops List
  ApiResponse<List<ShopDetailData>> _shopListData = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<List<ShopDetailData>> get shopListData => _shopListData;

  ApiResponse _addUpiResponse = ApiResponse.initial(Strings.noDataFound);

  ApiResponse get addUpiResponse => _addUpiResponse;

  Future<ApiResponse> addUpi({required String upi}) async {
    _addUpiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await profileService.addUpi(token: token, upi: upi);
      await SessionManager.saveUpi(upi: upi);
      if (_profileData.data != null) {
        _profileData.data!.upi = upi;
      }
      _addUpiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _addUpiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _addUpiResponse;
  }

  ApiResponse<String?> _upiResponse = ApiResponse.initial(Strings.noDataFound);

  ApiResponse<String?> get upiResponse => _upiResponse;

  Future<ApiResponse<String?>> getUpi({required int getUpi}) async {
    _upiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();

    try {
      final token = SessionManager.getToken() ?? '';
      final response = await profileService.getUpi(
        token: token,
        shopId: getUpi,
      );
      _upiResponse = ApiResponse.completed(
        response[Keys.data]['upi'] as String?,
      );
    } catch (e) {
      _upiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _upiResponse;
  }

  ApiResponse<String?> _upiMyResponse = ApiResponse.initial(
    Strings.noDataFound,
  );

  ApiResponse<String?> get upiMyResponse => _upiMyResponse;

  Future<ApiResponse<String?>> getMyUpi() async {
    _upiMyResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();

    try {
      final token = SessionManager.getToken() ?? '';
      final response = await profileService.getMyUpi(token: token);
      _upiMyResponse = ApiResponse.completed(
        response[Keys.data]['upi'] as String?,
      );
    } catch (e) {
      _upiMyResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _upiMyResponse;
  }

  int _page = 1;
  bool _isFetchingMore = false;
  bool _hasMoreData = false;

  bool get isFetchingMore => _isFetchingMore;

  bool get hasMoreData => _hasMoreData;

  Future<ApiResponse<ProfileData>> getProfile() async {
    _profileData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await profileService.getProfile(token: token);
      if (response[Keys.data] != null) {
        _profileData = ApiResponse.completed(
          ProfileData.fromJson(response[Keys.data] as Map<String, dynamic>),
        );
        SessionManager.saveUpi(upi: _profileData.data?.upi ?? '');
      } else {
        _profileData = ApiResponse.completed(null);
      }
    } catch (e) {
      _profileData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _profileData;
  }

  Future<ApiResponse> updateProfile({
    required dynamic image,
    required ProfileData profileData,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await profileService.updateProfile(
        token: token,
        image: image,
        profileData: profileData,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse> reportIssue({
    required String issueType,
    required String description,
    required dynamic image,
    required String email,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await profileService.reportIssue(
        token: token,
        issueType: issueType,
        description: description,
        image: image,
        email: email,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse> registerShop({
    required ShopDetailImages shopImages,
    required ShopDetailData shopDetail,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();

    try {
      final token = SessionManager.getToken() ?? '';

      final response = await profileService.registerShop(
        token: token,
        shopImages: shopImages,
        shopDetail: shopDetail,
      );

      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }

    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse> deleteShopImage({
    required int shopId,
    required String input,
  }) async {
    _deleteShopImageResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await profileService.deleteShopImage(
        token: token,
        shopId: shopId,
        input: input,
      );
      _deleteShopImageResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _deleteShopImageResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _deleteShopImageResponse;
  }

  Future<ApiResponse> deleteShop({required int shopId}) async {
    _deleteShopResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await profileService.deleteShop(
        token: token,
        shopId: shopId,
      );
      _deleteShopResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _deleteShopResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _deleteShopResponse;
  }

  // Future<ApiResponse<ShopDetailData?>> getShopDetail() async {
  //   _shopDetailData = ApiResponse.loading(Strings.loading);
  //   notifyListeners();
  //   try {
  //     final token = SessionManager.getToken() ?? '';
  //     final response = await profileService.getShopDetail(token: token);
  //     final data = response[Keys.data];
  //     if (data != null && data is Map<String, dynamic>) {
  //       _shopDetailData = ApiResponse.completed(ShopDetailData.fromJson(data));
  //       await SessionManager.setShopId(shopId: _shopDetailData.data?.id ?? 0);
  //       await SessionManager.setShopName(
  //         shopName: _shopDetailData.data?.shopName ?? '',
  //       );
  //       await SessionManager.setShopCategory(
  //         shopCategory: _shopDetailData.data?.category ?? '',
  //       );
  //     } else {
  //       await SessionManager.setShopId(shopId: 0);
  //       _shopDetailData = ApiResponse.completed(null);
  //     }
  //   } catch (e) {
  //     _shopDetailData = ApiResponse.error(e.toString());
  //   }
  //   notifyListeners();
  //   return _shopDetailData;
  // }

  Future<ApiResponse<AnalyticsData?>> getAnalytics() async {
    _analyticsData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await profileService.getAnalytics(token: token);
      final data = response[Keys.data];
      if (data != null && data is Map<String, dynamic>) {
        _analyticsData = ApiResponse.completed(AnalyticsData.fromJson(data));
      } else {
        _analyticsData = ApiResponse.completed(null);
      }
    } catch (e) {
      _analyticsData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _analyticsData;
  }

  Future<ApiResponse> saveShop({
    required int shopId,
    required String status,
  }) async {
    _apiResponse = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await profileService.saveShop(
        token: token,
        shopId: shopId,
        status: status,
      );
      _apiResponse = ApiResponse.completed(response[Keys.data]);
    } catch (e) {
      _apiResponse = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _apiResponse;
  }

  Future<ApiResponse<List<ShopDetailData>>> getFetchSavedShops({
    required int page,
  }) async {
    if (page == 1) {
      _fetchSavedShop = ApiResponse.loading(Strings.loading);
      _hasMoreData = false;
      notifyListeners();
    }

    try {
      final token = SessionManager.getToken() ?? '';
      final response = await profileService.getFetchSavedShops(
        token: token,
        page: page,
      );

      final List list = response[Keys.data] ?? [];
      final List<ShopDetailData> newShops = list
          .map((e) => ShopDetailData.fromJson(e))
          .toList();

      if (page == 1) {
        _fetchSavedShop = ApiResponse.completed(newShops);
        _page = 1;

        _hasMoreData = newShops.length % _batchSize == 0;
      } else {
        if (newShops.isEmpty) {
          _hasMoreData = false;
        } else {
          final existingIds = _fetchSavedShop.data!.map((e) => e.id).toSet();

          final uniqueShops = newShops
              .where((e) => !existingIds.contains(e.id))
              .toList();

          _fetchSavedShop.data!.addAll(uniqueShops);
          _page = page;

          _hasMoreData = _fetchSavedShop.data!.length % _batchSize == 0;
        }
      }
    } catch (e) {
      if (page == 1) {
        _fetchSavedShop = ApiResponse.error(e.toString());
      } else {
        debugPrint('Error loading more shops: $e');
      }
    }

    notifyListeners();
    return _fetchSavedShop;
  }

  Future<void> loadMoreShops() async {
    if (_isFetchingMore || !_hasMoreData) return;

    _isFetchingMore = true;
    notifyListeners();

    await getFetchSavedShops(page: _page + 1);

    _isFetchingMore = false;
    notifyListeners();
  }

  void resetShopPagination() {
    _page = 1;
    _hasMoreData = false;
    _isFetchingMore = false;
  }

  Future<ApiResponse> getShopList() async {
    _shopListData = ApiResponse.loading(Strings.loading);
    notifyListeners();
    try {
      final token = SessionManager.getToken() ?? '';
      final response = await profileService.getShopList(token: token);
      final List list = response[Keys.data] ?? [];
      final List<ShopDetailData> shopList = list
          .map((e) => ShopDetailData.fromJson(e))
          .toList();
      await SessionManager.setShopId(shopId: shopList.length);
      _shopListData = ApiResponse.completed(shopList);
    } catch (e) {
      _shopListData = ApiResponse.error(e.toString());
    }
    notifyListeners();
    return _shopListData;
  }
}
