import 'dart:io';

import 'package:dio/dio.dart';
import 'package:mapman/model/profile_model.dart';
import 'package:mapman/model/shop_detail_model.dart';
import 'package:mapman/routes/api_routes.dart';
import 'package:mapman/utils/handlers/api_exception.dart';

class ProfileService extends ApiRoutes {
  Future<Map<String, dynamic>> getProfile({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.getProfile,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> updateProfile({
    required String token,
    required dynamic image,
    required ProfileData profileData,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        'image': (image is File)
            ? await MultipartFile.fromFile(
                image.path,
                filename: image.path.split('/').last,
              )
            : null,
        'userName': profileData.userName,
        'phone': profileData.phone,
        'email': profileData.email,
        'state': profileData.state,
        'district': profileData.district,
        'country': profileData.country,
      });

      final response = await dio.post(
        ApiRoutes.updateProfile,
        options: headerWithToken(token),
        data: formData,
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> reportIssue({
    required String token,
    required String issueType,
    required String description,
    required dynamic image,
    required String email,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        'image': (image is File)
            ? await MultipartFile.fromFile(
                image.path,
                filename: image.path.split('/').last,
              )
            : null,
        'issueType': issueType,
        'description': description,
        'email': email,
      });

      final response = await dio.post(
        ApiRoutes.reportIssue,
        options: headerWithToken(token),
        data: formData,
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<MultipartFile> _fileFromPath(String path) async {
    return MultipartFile.fromFile(path, filename: path.split('/').last);
  }

  Future<Map<String, dynamic>> registerShop({
    required String token,
    required ShopDetailImages shopImages,
    required ShopDetailData shopDetail,
  }) async {
    try {
      final Map<String, dynamic> data = {
        'shopId': shopDetail.id,
        'shopName': shopDetail.shopName,
        'category': shopDetail.category,
        'lat': shopDetail.lat,
        'long': shopDetail.long,
        'description': shopDetail.description,
        'websiteLink': shopDetail.websiteLink,
        'openTime': shopDetail.openTime,
        'closeTime': shopDetail.closeTime,
        'address': shopDetail.address,
        'type': shopDetail.type,
        'registerNumber': shopDetail.registerNumber,
        'whatsappNumber': shopDetail.whatsappNumber,
        'shopNumber': shopDetail.shopNumber,
      };
      if (shopImages.shopImage != null) {
        data['shopImage'] = await _fileFromPath(shopImages.shopImage!.path);
      }
      if (shopImages.image1 != null) {
        data['image1'] = await _fileFromPath(shopImages.image1!.path);
      }
      if (shopImages.image2 != null) {
        data['image2'] = await _fileFromPath(shopImages.image2!.path);
      }
      if (shopImages.image3 != null) {
        data['image3'] = await _fileFromPath(shopImages.image3!.path);
      }
      if (shopImages.image4 != null) {
        data['image4'] = await _fileFromPath(shopImages.image4!.path);
      }
      final formData = FormData.fromMap(data);

      final response = await dio.post(
        ApiRoutes.shopRegister,
        options: headerWithToken(token),
        data: formData,
      );

      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getShopDetail({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.fetchShop,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> deleteShopImage({
    required String token,
    required int shopId,
    required String input,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.deleteShopImage,
        options: headerWithToken(token),
        data: {"shopId": shopId, "input": input},
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> deleteShop({
    required String token,
    required int shopId,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.deleteShop,
        options: headerWithToken(token),
        queryParameters: {"shopId": shopId},
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getAnalytics({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.analytics,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> saveShop({
    required String token,
    required int shopId,
    required String status,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.saveShop,
        options: headerWithToken(token),
        data: {'shopId': shopId, 'status': status},
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getFetchSavedShops({
    required String token,
    required int page,
  }) async {
    try {
      final response = await dio.get(
        ApiRoutes.fetchSavedShops,
        options: headerWithToken(token),
        queryParameters: {'page': page},
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getShopList({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.shopList,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> addUpi({
    required String token,
    required String upi,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.addUpi,
        options: headerWithToken(token),
        data: {'upi': upi},
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getUpi({
    required String token,
    required int shopId,
  }) async {
    try {
      final response = await dio.post(
        ApiRoutes.fetchUpi,
        options: headerWithToken(token),
        data: {"shopId": shopId},
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }

  Future<Map<String, dynamic>> getMyUpi({required String token}) async {
    try {
      final response = await dio.get(
        ApiRoutes.fetchMyUpi,
        options: headerWithToken(token),
      );
      return response.data;
    } on DioException catch (e) {
      throw ExceptionHandler.handleApiException(e);
    }
  }
}
