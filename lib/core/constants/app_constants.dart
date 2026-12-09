import 'package:flutter/foundation.dart';

class ApiConstants {
  // Override with --dart-define=API_BASE_URL=http://<host>:8000/api.
  // 10.0.2.2 is the Android Emulator's host-machine alias; a physical
  // device should use the computer's LAN IPv4 address.
  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static String get baseUrl {
    final configured = _configuredBaseUrl.trim();
    final value = configured.isNotEmpty
        ? configured
        : defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:8000/api'
        : 'http://127.0.0.1:8000/api';
    return value.replaceFirst(RegExp(r'/+$'), '');
  }

  static String? resolveMediaUrl(String? value) {
    final mediaUrl = value?.trim() ?? '';
    if (mediaUrl.isEmpty) {
      return null;
    }

    final mediaUri = Uri.tryParse(mediaUrl);
    if (mediaUri == null) {
      return null;
    }

    final apiUri = Uri.parse(baseUrl);
    if (!mediaUri.hasScheme) {
      final path = mediaUri.path.startsWith('/')
          ? mediaUri.path
          : '/storage/${mediaUri.path}';

      return apiUri
          .resolveUri(
            Uri(
              path: path,
              query: mediaUri.hasQuery ? mediaUri.query : null,
              fragment: mediaUri.hasFragment ? mediaUri.fragment : null,
            ),
          )
          .toString();
    }

    const loopbackHosts = {'localhost', '127.0.0.1', '0.0.0.0'};
    if (loopbackHosts.contains(mediaUri.host.toLowerCase()) &&
        !loopbackHosts.contains(apiUri.host.toLowerCase())) {
      return mediaUri
          .replace(
            scheme: apiUri.scheme,
            host: apiUri.host,
            port: apiUri.hasPort ? apiUri.port : null,
          )
          .toString();
    }

    return mediaUri.toString();
  }

  // API endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String currentUser = '/auth/me';
  static const String logout = '/auth/logout';
  static const String verifyOtp = '/auth/verify';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  static const String profile = '/profile';
  static const String chooseRole = '/profile/choose-role';
  static const String setupProfile = '/profile/setup';
  static const String setupLocation = '/profile/location';
  static const String profileImage = '/profile/image';

  // Customer
  static const String customerProducts = '/customer/products';
  static const String customerProductCategories = '/customer/categories';
  static const String customerCart = '/customer/cart';
  static const String customerOrders = '/customer/orders';

  // Farmer
  static const String farmerFarms = '/farmer/farms';
  static const String farmerOrders = '/farmer/orders';
}
