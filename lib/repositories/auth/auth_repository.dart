import 'package:phum_kasikors/core/stroage/token_stroage.dart';
import 'package:phum_kasikors/core/constants/app_constants.dart';
import 'package:phum_kasikors/model/farmer/user_model.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/api_response.dart';

class AuthRepository {
  Future<ApiResponse<Map<String, dynamic>>> register({
    required String name,
    String? email,
    String? phone,
    required String password,
    required bool terms,
  }) async {
    try {
      final json = await ApiClient.post(ApiConstants.register, {
        'name': name,
        // ignore: use_null_aware_elements
        if (email != null) 'email': email,
        // ignore: use_null_aware_elements
        if (phone != null) 'phone': phone,
        'password': password,
        'password_confirmation': password,
        'terms': terms,
      });

      await TokenStorage.saveToken(json['token']);

      return ApiResponse.success({
        'user': UserModel.fromJson(json['user']),
        'token': json['token'] as String,
      });
    } on ApiException catch (e) {
      return ApiResponse.failure(e.message, errors: e.errors);
    }
  }

  Future<ApiResponse<UserModel>> verify({
    required int userId,
    required String code,
  }) async {
    try {
      final json = await ApiClient.post('auth/verify', {
        'user_id': userId,
        'code': code,
      });
      return ApiResponse.success(UserModel.fromJson(json['user']));
    } on ApiException catch (e) {
      return ApiResponse.failure(e.message, errors: e.errors);
    }
  }

  Future<ApiResponse<UserModel>> login({
    required String phone,
    required String password,
  }) async {
    try {
      final json = await ApiClient.post('auth/login', {
        'phone': phone.trim(),
        'password': password,
      });
      await TokenStorage.saveToken(json['token']);
      return ApiResponse.success(UserModel.fromJson(json['user']));
    } on ApiException catch (e) {
      return ApiResponse.failure(e.message, errors: e.errors);
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> forgotPassword({
    String? email,
    String? phone,
  }) async {
    try {
      final response = await ApiClient.post('auth/forgot-password', {
        if (email != null && email.isNotEmpty) 'email': email,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
      });
      if (response is! Map) {
        throw ApiException(500, 'Invalid password reset response.');
      }
      // The backend currently returns a reset token in the response. Keep it
      // in memory only; it is not the user's Sanctum authentication token.
      return ApiResponse.success(Map<String, dynamic>.from(response));
    } on ApiException catch (error) {
      return ApiResponse.failure(error.message, errors: error.errors);
    }
  }

  Future<ApiResponse<String>> resetPassword({
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await ApiClient.post('auth/reset-password', {
        'token': token,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });
      final message = response is Map
          ? response['message']?.toString() ?? 'Password reset successfully.'
          : 'Password reset successfully.';
      return ApiResponse.success(message);
    } on ApiException catch (error) {
      return ApiResponse.failure(error.message, errors: error.errors);
    }
  }

  Future<ApiResponse<UserModel>> chooseRole({required String role}) async {
    try {
      final json = await ApiClient.put('profile/choose-role', {'role': role});
      await TokenStorage.saveRole(role);
      return ApiResponse.success(UserModel.fromJson(json));
    } on ApiException catch (e) {
      return ApiResponse.failure(e.message, errors: e.errors);
    }
  }

  Future<ApiResponse<UserModel>> setupProfile({
    String? name,
    String? displayName,
    String? bio,
    String? gender,
    DateTime? dateOfBirth,
    String? profileImage,
    String? farmName,
  }) async {
    try {
      final json = await ApiClient.put('profile/setup', {
        // ignore: use_null_aware_elements
        if (name != null) 'name': name,
        // ignore: use_null_aware_elements
        if (displayName != null) 'display_name': displayName,
        // ignore: use_null_aware_elements
        if (bio != null) 'bio': bio,
        // ignore: use_null_aware_elements
        if (gender != null) 'gender': gender,
        if (dateOfBirth != null)
          'date_of_birth': dateOfBirth.toIso8601String().split('T').first,
        // ignore: use_null_aware_elements
        if (profileImage != null) 'profile_image': profileImage,
        // ignore: use_null_aware_elements
        if (farmName != null) 'farm_name': farmName,
      });
      return ApiResponse.success(UserModel.fromJson(json));
    } on ApiException catch (e) {
      return ApiResponse.failure(e.message, errors: e.errors);
    }
  }

  Future<ApiResponse<UserModel>> uploadProfileImage({
    required String imagePath,
  }) async {
    try {
      final response = await ApiClient.postMultipart(
        ApiConstants.profileImage,
        fields: <String, String>{},
        files: {'image': imagePath},
      );

      return ApiResponse.success(_profileUserFromResponse(response));
    } on ApiException catch (error) {
      return ApiResponse.failure(error.message, errors: error.errors);
    }
  }

  Future<ApiResponse<UserModel>> removeProfileImage() async {
    try {
      final response = await ApiClient.delete(ApiConstants.profileImage);

      return ApiResponse.success(_profileUserFromResponse(response));
    } on ApiException catch (error) {
      return ApiResponse.failure(error.message, errors: error.errors);
    }
  }

  Future<ApiResponse<UserModel>> setupLocation({
    required String province,
    String? district,
    String? commune,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final json = await ApiClient.put('profile/location', {
        'province': province,
        // ignore: use_null_aware_elements
        if (district != null) 'district': district,
        // ignore: use_null_aware_elements
        if (commune != null) 'commune': commune,
        // ignore: use_null_aware_elements
        if (latitude != null) 'latitude': latitude,
        // ignore: use_null_aware_elements
        if (longitude != null) 'longitude': longitude,
      });
      return ApiResponse.success(UserModel.fromJson(json));
    } on ApiException catch (e) {
      return ApiResponse.failure(e.message, errors: e.errors);
    }
  }

  Future<ApiResponse<UserModel>> me() async {
    try {
      final response = await ApiClient.get(ApiConstants.currentUser);
      if (response is! Map || response['user'] is! Map) {
        throw ApiException(500, 'Invalid current user response from server.');
      }
      return ApiResponse.success(
        UserModel.fromJson(Map<String, dynamic>.from(response['user'] as Map)),
      );
    } on ApiException catch (e) {
      return ApiResponse.failure(e.message, errors: e.errors);
    }
  }

  Future<void> logout() async {
    try {
      await ApiClient.post(ApiConstants.logout);
    } on ApiException {
      // Even if the server call fails (e.g. token already expired),
      // clear local state so the user isn't stuck.
    }
    await TokenStorage.clear();
  }

  UserModel _profileUserFromResponse(dynamic response) {
    if (response is! Map || response['user'] is! Map) {
      throw ApiException(500, 'Invalid profile response from server.');
    }

    return UserModel.fromJson(
      Map<String, dynamic>.from(response['user'] as Map),
    );
  }
}
