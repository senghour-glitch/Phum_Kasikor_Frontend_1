import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phum_kasikors/core/routes/app_routes.dart';
import 'package:phum_kasikors/core/constants/app_constants.dart';
import 'package:phum_kasikors/core/stroage/token_stroage.dart';
import 'package:phum_kasikors/model/farmer/user_model.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';

class AuthController extends GetxController {
  // ============================================================
  // LOGIN
  // ============================================================

  final loginPhoneController = TextEditingController();
  final loginPasswordController = TextEditingController();

  // ============================================================
  // SIGN UP
  // ============================================================

  final signUpNameController = TextEditingController();
  final signUpPhoneController = TextEditingController();
  final signUpEmailController = TextEditingController();
  final signUpPasswordController = TextEditingController();

  // ============================================================
  // FORGOT PASSWORD
  // ============================================================

  final forgotPasswordIdentifierController = TextEditingController();

  // ============================================================
  // RESET PASSWORD
  // ============================================================

  final resetPasswordController = TextEditingController();
  final resetPasswordConfirmController = TextEditingController();

  // ============================================================
  // PROFILE
  // ============================================================

  final profileNameController = TextEditingController();
  final farmNameController = TextEditingController();
  final bioController = TextEditingController();
  final addressController = TextEditingController();
  final profilePhoneController = TextEditingController();

  // ============================================================
  // LOCATION
  // ============================================================

  final provinceController = TextEditingController();

  final districtController = TextEditingController();
  final communeController = TextEditingController();

  // ============================================================
  // OTP
  // ============================================================

  final otpControllers = List.generate(6, (_) => TextEditingController());

  // ============================================================
  // STATE
  // ============================================================

  final selectedRole = UserRole.farmer.obs;

  final acceptedTerms = false.obs;

  final isLoading = false.obs;

  final resendSeconds = 45.obs;

  final errorMessage = RxnString();

  // ============================================================
  // INTERNAL DATA
  // ============================================================

  String? _pendingUserId;

  // ============================================================
  // GETTERS
  // ============================================================

  String get phone {
    final signupPhone = signUpPhoneController.text.trim();

    if (signupPhone.isNotEmpty) {
      return signupPhone;
    }

    return loginPhoneController.text.trim();
  }

  String get otp {
    return otpControllers.map((controller) => controller.text.trim()).join();
  }

  final latitude = Rxn<double>();
  final longitude = Rxn<double>();

  // ============================================================
  // INIT
  // ============================================================

  // ============================================================
  // VALIDATE PHONE
  // ============================================================

  bool _validPhone(String value) {
    final digits = value.trim().replaceAll(RegExp(r'[^0-9]'), '');

    return digits.length >= 8;
  }

  // ============================================================
  // SHOW ERROR
  // ============================================================

  void _showError(String message) {
    errorMessage.value = message;

    Get.snackbar(
      'Something went wrong',
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );
  }

  // ============================================================
  // LOGIN
  // ============================================================

  Future<void> beginLogin() async {
    if (isLoading.value) {
      return;
    }

    debugPrint('========================================');
    debugPrint('>>> beginLogin() called');
    debugPrint('========================================');

    final phone = loginPhoneController.text.trim();
    final password = loginPasswordController.text;

    // ----------------------------------------------------------
    // VALIDATION
    // ----------------------------------------------------------

    if (phone.isEmpty) {
      _showError('Please enter your phone number.');
      return;
    }

    if (!_validPhone(phone)) {
      _showError('Please enter a valid phone number.');
      return;
    }

    if (password.isEmpty) {
      _showError('Please enter your password.');
      return;
    }

    if (password.length < 8) {
      _showError('Your password must be at least 8 characters.');
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;

    try {
      // --------------------------------------------------------
      // CALL LARAVEL
      // --------------------------------------------------------

      final response = await ApiClient.post(ApiConstants.login, {
        'phone': phone,
        'password': password,
      });

      if (response is! Map) {
        throw ApiException(500, 'Invalid login response from server.');
      }

      final json = Map<String, dynamic>.from(response);

      // --------------------------------------------------------
      // TOKEN
      // --------------------------------------------------------

      final token = json['token'];

      if (token == null || token.toString().isEmpty) {
        throw ApiException(
          500,
          'Login did not return an authentication token.',
        );
      }

      await TokenStorage.saveToken(token.toString());

      // --------------------------------------------------------
      // USER
      // --------------------------------------------------------

      final userJson = json['user'];

      if (userJson is! Map) {
        throw ApiException(500, 'Login returned invalid user data.');
      }

      final user = UserModel.fromJson(Map<String, dynamic>.from(userJson));

      // --------------------------------------------------------
      // SAVE ROLE
      // --------------------------------------------------------

      await TokenStorage.saveRole(user.role.name);

      // --------------------------------------------------------
      // FINISH LOADING
      // --------------------------------------------------------

      isLoading.value = false;

      // --------------------------------------------------------
      // GO HOME
      // --------------------------------------------------------

      _goHome(user.role);
    } on ApiException catch (e) {
      isLoading.value = false;

      debugPrint('>>> Login API error: ${e.message}');

      _showError(
        e.statusCode == 401 ? 'Invalid phone number or password.' : e.message,
      );
    } catch (e, stackTrace) {
      isLoading.value = false;

      debugPrint('>>> Login unexpected error: $e');

      debugPrint('>>> Stack trace: $stackTrace');

      _showError('Login failed. Please try again.');
    }
  }

  // ============================================================
  // SIGN UP
  // ============================================================

  Future<void> beginSignUp() async {
    debugPrint('========================================');
    debugPrint('>>> beginSignUp() called');
    debugPrint('========================================');

    final name = signUpNameController.text.trim();

    final phone = signUpPhoneController.text.trim();

    final email = signUpEmailController.text.trim();

    final password = signUpPasswordController.text;

    // ----------------------------------------------------------
    // VALIDATION
    // ----------------------------------------------------------

    if (name.isEmpty) {
      _showError('Please enter your full name.');
      return;
    }

    if (phone.isEmpty && email.isEmpty) {
      _showError('Please enter a phone number or email address.');
      return;
    }

    if (phone.isNotEmpty && !_validPhone(phone)) {
      _showError('Please enter a valid phone number.');
      return;
    }

    if (password.length < 8) {
      _showError('Your password must be at least 8 characters.');
      return;
    }

    if (!acceptedTerms.value) {
      _showError('Please accept the Terms of Service and Privacy Policy.');
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;

    try {
      // --------------------------------------------------------
      // REQUEST BODY
      // --------------------------------------------------------

      final requestBody = <String, dynamic>{
        'name': name,
        'password': password,
        'password_confirmation': password,
        'terms': acceptedTerms.value,
      };

      if (phone.isNotEmpty) {
        requestBody['phone'] = phone;
      }
      if (email.isNotEmpty) {
        requestBody['email'] = email;
      }

      // --------------------------------------------------------
      // CALL LARAVEL
      // --------------------------------------------------------

      final response = await ApiClient.post(ApiConstants.register, requestBody);

      if (response is! Map) {
        throw ApiException(500, 'Invalid registration response from server.');
      }

      final json = Map<String, dynamic>.from(response);

      // --------------------------------------------------------
      // SAVE TOKEN
      // --------------------------------------------------------

      final token = json['token'];

      if (token != null && token.toString().isNotEmpty) {
        await TokenStorage.saveToken(token.toString());
      }

      // --------------------------------------------------------
      // GET USER ID
      // --------------------------------------------------------

      final userJson = json['user'];

      if (userJson is Map) {
        final user = UserModel.fromJson(Map<String, dynamic>.from(userJson));

        _pendingUserId = user.id;
      } else if (json['user_id'] != null) {
        _pendingUserId = json['user_id'].toString();
      } else if (json['id'] != null) {
        _pendingUserId = json['id'].toString();
      }

      // --------------------------------------------------------
      // STOP LOADING
      // --------------------------------------------------------

      isLoading.value = false;

      // --------------------------------------------------------
      // CHECK USER ID
      // --------------------------------------------------------

      if (_pendingUserId == null || _pendingUserId!.isEmpty) {
        _showError(
          'Account was created, but the server did not return the user ID needed for verification.',
        );
        return;
      }

      // --------------------------------------------------------
      // GO TO OTP
      // --------------------------------------------------------

      Get.toNamed(AppRoutes.verification);
    } on ApiException catch (e) {
      isLoading.value = false;

      debugPrint('>>> Registration API error: ${e.message}');

      _showError(e.message);
    } catch (e, stackTrace) {
      isLoading.value = false;

      debugPrint('>>> Registration unexpected error: $e');

      debugPrint('>>> Stack trace: $stackTrace');

      _showError('Registration failed. Please try again.');
    }
  }

  // ============================================================
  // VERIFY OTP
  // ============================================================

  Future<void> verifyOtp() async {
    debugPrint('========================================');
    debugPrint('>>> verifyOtp() called');
    debugPrint('========================================');

    // ----------------------------------------------------------
    // VALIDATE OTP
    // ----------------------------------------------------------

    if (otp.length != 6) {
      _showError('Enter the complete 6-digit verification code.');
      return;
    }

    // ----------------------------------------------------------
    // CHECK USER ID
    // ----------------------------------------------------------

    if (_pendingUserId == null || _pendingUserId!.isEmpty) {
      _showError('Something went wrong. Please sign up again.');
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;

    try {
      // --------------------------------------------------------
      // CALL LARAVEL
      // --------------------------------------------------------

      final response = await ApiClient.post(ApiConstants.verifyOtp, {
        'user_id': _pendingUserId,
        'code': otp,
      });

      // --------------------------------------------------------
      // SAVE TOKEN IF SERVER RETURNS ONE
      // --------------------------------------------------------

      if (response is Map) {
        final json = Map<String, dynamic>.from(response);

        final token = json['token'];

        if (token != null && token.toString().isNotEmpty) {
          await TokenStorage.saveToken(token.toString());
        }
      }

      isLoading.value = false;

      // --------------------------------------------------------
      // GO TO ROLE SELECTION
      // --------------------------------------------------------

      Get.offNamed(AppRoutes.roleSelection);
    } on ApiException catch (e) {
      isLoading.value = false;

      debugPrint('>>> OTP API error: ${e.message}');

      _showError(e.message);
    } catch (e, stackTrace) {
      isLoading.value = false;

      debugPrint('>>> OTP unexpected error: $e');

      debugPrint('>>> Stack trace: $stackTrace');

      _showError('Unable to verify your account. Please try again.');
    }
  }

  // ============================================================
  // RESEND OTP
  // ============================================================

  Future<void> resendOtp() async {
    Get.snackbar(
      'Resend unavailable',
      'The server does not currently provide an OTP resend endpoint.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // ============================================================
  // FORGOT PASSWORD
  // ============================================================

  Future<void> sendForgotPassword() async {
    debugPrint('========================================');
    debugPrint('>>> sendForgotPassword() called');
    debugPrint('========================================');

    final identifier = forgotPasswordIdentifierController.text.trim();

    if (identifier.isEmpty) {
      _showError('Please enter your phone number or email.');
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;

    try {
      final body = <String, dynamic>{};

      // Check if it's an email or phone
      if (identifier.contains('@')) {
        body['email'] = identifier;
      } else {
        body['phone'] = identifier;
      }

      final response = await ApiClient.post(ApiConstants.forgotPassword, body);

      isLoading.value = false;

      if (response is Map) {
        final json = Map<String, dynamic>.from(response);
        final message = json['message'];
        final token = json['token'];

        if (token != null && token.toString().isNotEmpty) {
          // Navigate to reset password screen with token
          Get.toNamed(
            AppRoutes.resetPassword,
            arguments: {'token': token.toString()},
          );
          return;
        }

        if (message != null) {
          Get.snackbar(
            'Success',
            message.toString(),
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      }
    } on ApiException catch (e) {
      isLoading.value = false;
      debugPrint('>>> Forgot password API error: ${e.message}');
      _showError(e.message);
    } catch (e, stackTrace) {
      isLoading.value = false;
      debugPrint('>>> Forgot password unexpected error: $e');
      debugPrint('>>> Stack trace: $stackTrace');
      _showError('Failed to send reset link. Please try again.');
    }
  }

  // ============================================================
  // RESET PASSWORD
  // ============================================================

  Future<void> resetPassword(String token) async {
    debugPrint('========================================');
    debugPrint('>>> resetPassword() called');
    debugPrint('========================================');

    final password = resetPasswordController.text;
    final confirmPassword = resetPasswordConfirmController.text;

    if (password.isEmpty || confirmPassword.isEmpty) {
      _showError('Please fill in all fields.');
      return;
    }

    if (password != confirmPassword) {
      _showError('Passwords do not match.');
      return;
    }

    if (password.length < 8) {
      _showError('Password must be at least 8 characters.');
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;

    try {
      final response = await ApiClient.post(ApiConstants.resetPassword, {
        'token': token,
        'password': password,
        'password_confirmation': confirmPassword,
      });

      isLoading.value = false;

      if (response is Map) {
        final json = Map<String, dynamic>.from(response);
        final message = json['message'];

        if (message != null) {
          Get.snackbar(
            'Success',
            message.toString(),
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      }

      // Navigate to login after successful reset
      Get.offAllNamed(AppRoutes.login);
    } on ApiException catch (e) {
      isLoading.value = false;
      debugPrint('>>> Reset password API error: ${e.message}');
      _showError(e.message);
    } catch (e, stackTrace) {
      isLoading.value = false;
      debugPrint('>>> Reset password unexpected error: $e');
      debugPrint('>>> Stack trace: $stackTrace');
      _showError('Failed to reset password. Please try again.');
    }
  }

  Future<void> logout() async {
    try {
      await ApiClient.post(ApiConstants.logout);
    } catch (_) {
      // Always clear local credentials, including when the token has expired.
    } finally {
      await TokenStorage.clear();
    }
    Get.offAllNamed(AppRoutes.login);
  }

  // ============================================================
  // CHOOSE ROLE
  // ============================================================

  Future<void> submitRole() async {
    debugPrint('========================================');
    debugPrint('>>> submitRole() called');
    debugPrint('>>> Role: ${selectedRole.value.name}');
    debugPrint('========================================');

    isLoading.value = true;
    errorMessage.value = null;

    try {
      // --------------------------------------------------------
      // SAVE ROLE TO LARAVEL
      // --------------------------------------------------------

      await ApiClient.put('profile/choose-role', {
        'role': selectedRole.value.name,
      });

      // --------------------------------------------------------
      // SAVE ROLE LOCALLY
      // --------------------------------------------------------

      await TokenStorage.saveRole(selectedRole.value.name);

      isLoading.value = false;

      // --------------------------------------------------------
      // FARMER
      // --------------------------------------------------------

      if (selectedRole.value == UserRole.farmer) {
        Get.toNamed(AppRoutes.profileSetup);
        return;
      }

      // --------------------------------------------------------
      // CUSTOMER
      // --------------------------------------------------------

      Get.offAllNamed(AppRoutes.costumerHomescreen);
    } on ApiException catch (e) {
      isLoading.value = false;

      debugPrint('>>> Role API error: ${e.message}');

      _showError(e.message);
    } catch (e, stackTrace) {
      isLoading.value = false;

      debugPrint('>>> Role unexpected error: $e');

      debugPrint('>>> Stack trace: $stackTrace');

      _showError('Unable to save your role. Please try again.');
    }
  }

  // ============================================================
  // SAVE PROFILE
  // ============================================================

  Future<void> saveProfile() async {
    final name = profileNameController.text.trim();

    if (name.isEmpty) {
      _showError('Your full name is required.');
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;

    try {
      final farmName = farmNameController.text.trim();

      final bio = bioController.text.trim();

      final body = <String, dynamic>{'name': name};

      if (bio.isNotEmpty) {
        body['bio'] = bio;
      }

      if (selectedRole.value == UserRole.farmer && farmName.isNotEmpty) {
        body['farm_name'] = farmName;
      }

      await ApiClient.put('profile/setup', body);

      isLoading.value = false;

      Get.toNamed(AppRoutes.locationSetup);
    } on ApiException catch (e) {
      isLoading.value = false;

      _showError(e.message);
    } catch (e, stackTrace) {
      isLoading.value = false;

      debugPrint('>>> Profile unexpected error: $e');

      debugPrint('>>> Stack trace: $stackTrace');

      _showError('Unable to save your profile. Please try again.');
    }
  }

  // ============================================================
  // COMPLETE LOCATION
  // ============================================================

  Future<void> completeLocation() async {
    errorMessage.value = null;

    final lat = latitude.value;
    final lng = longitude.value;

    if (lat == null || lng == null) {
      errorMessage.value = 'Please select your farm location on the map.';
      return;
    }

    final province = provinceController.text.trim();

    final district = districtController.text.trim();

    final commune = communeController.text.trim();

    // Province is required by the Laravel API.
    if (province.isEmpty) {
      errorMessage.value =
          'Could not detect your province. '
          'Please move the pin to your farm location.';
      return;
    }

    // ============================================================
    // REQUEST BODY
    // ============================================================

    final body = <String, dynamic>{
      'province': province,
      'latitude': lat,
      'longitude': lng,
    };

    // Only send district when available.
    if (district.isNotEmpty) {
      body['district'] = district;
    }

    // Only send commune when available.
    if (commune.isNotEmpty) {
      body['commune'] = commune;
    }

    // ============================================================
    // SEND TO LARAVEL
    // ============================================================

    try {
      await ApiClient.put('profile/location', body);

      errorMessage.value = null;

      // ==========================================================
      // GO TO NEXT SCREEN
      // ==========================================================

      Get.offAllNamed(AppRoutes.farmerHome);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (e) {
      errorMessage.value = 'Location save failed: $e';
    }
  }

  // ============================================================
  // GO TO HOME
  // ============================================================

  void _goHome(UserRole role) {
    debugPrint('>>> Going home with role: ${role.name}');

    Get.offAllNamed(
      role == UserRole.farmer
          ? AppRoutes.farmerHome
          : AppRoutes.costumerHomescreen,
    );
  }

  // ============================================================
  // CLEAN UP
  // ============================================================

  @override
  void onClose() {
    loginPhoneController.dispose();
    loginPasswordController.dispose();

    signUpNameController.dispose();
    signUpPhoneController.dispose();
    signUpEmailController.dispose();
    signUpPasswordController.dispose();

    profileNameController.dispose();
    farmNameController.dispose();
    bioController.dispose();
    addressController.dispose();
    profilePhoneController.dispose();

    provinceController.dispose();
    districtController.dispose();
    communeController.dispose();

    for (final controller in otpControllers) {
      controller.dispose();
    }

    super.onClose();
  }

  void setLocation(double lat, double lng) {
    latitude.value = lat;
    longitude.value = lng;
  }
}
