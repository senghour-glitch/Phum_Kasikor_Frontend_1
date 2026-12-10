import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:phum_kasikors/core/constants/app_constants.dart';
import 'package:phum_kasikors/core/stroage/token_stroage.dart';

import 'api_exception.dart';

/// Shared Laravel API transport. Paths may be supplied with or without `/api`
/// and a leading slash; the configured base URL owns the single `/api` prefix.
class ApiClient {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: _apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      responseType: ResponseType.json,
    ),
  );

  static String get _apiBaseUrl {
    final base = ApiConstants.baseUrl;
    final uri = Uri.parse(base);
    var path = uri.path.replaceFirst(RegExp(r'/+$'), '');
    path = path.replaceFirst(RegExp(r'(?:/api)+$'), '');
    final apiPath = '$path/api';
    // Relative request paths must resolve beneath `/api/`; without this
    // trailing slash Uri resolution treats `api` as the final file segment.
    return uri.replace(path: '$apiPath/').toString();
  }

  static String _normalizePath(String path) {
    var normalized = path.trim().replaceAll('\\', '/');
    normalized = normalized.replaceFirst(RegExp(r'^/+'), '');
    normalized = normalized.replaceFirst(RegExp(r'^(?:api/)+'), '');
    return normalized;
  }

  static Future<Options> _options({Options? options}) async {
    final headers = <String, dynamic>{...?options?.headers};
    final token = await TokenStorage.getToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return (options ?? Options()).copyWith(headers: headers);
  }

  static Future<dynamic> _request(
    String method,
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    final normalizedPath = _normalizePath(path);
    try {
      final response = await _dio.request<dynamic>(
        normalizedPath,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: (await _options(options: options)).copyWith(method: method),
      );
      _log(method, normalizedPath, response.statusCode);
      return response.data;
    } on DioException catch (error) {
      _log(method, normalizedPath, error.response?.statusCode);
      if (error.response?.statusCode == 401) {
        await TokenStorage.clear();
      }
      throw _toApiException(error);
    }
  }

  static void _log(String method, String path, int? statusCode) {
    if (kDebugMode) {
      // Request and response bodies and headers are deliberately omitted.
      debugPrint('[API] $method /$path ${statusCode ?? 'network error'}');
    }
  }

  static ApiException _toApiException(DioException error) {
    final response = error.response;
    if (response != null) {
      final decoded = response.data;
      final requestPath = response.requestOptions.path.replaceAll('\\', '/');
      final isProfileImageRequest = requestPath.endsWith('profile/image');
      final responseCode = decoded is Map ? decoded['code'] : null;
      final statusMessage = switch (response.statusCode) {
        401 => 'Your session expired. Please sign in again.',
        403 when isProfileImageRequest =>
          'You do not have permission to change this profile photo.',
        403 => 'You do not have permission to perform this action.',
        404 => 'The requested item could not be found.',
        413 => 'The image is too large. Choose an image smaller than 2 MB.',
        422 when isProfileImageRequest =>
          'The selected image is invalid. Choose a JPG, PNG, or WebP image.',
        422 => 'Some submitted information is invalid. Review the fields and try again.',
        500 =>
          isProfileImageRequest
              ? 'The server could not save the profile photo. Please try again.'
              : 'The server could not complete this request. Please try again.',
        503 when responseCode == 'database_unavailable' =>
          'The server cannot connect to its database. Please try again shortly.',
        503 => 'The server is temporarily unavailable. Please try again shortly.',
        _ => null,
      };
      var message = statusMessage ?? 'Request failed (${response.statusCode}).';
      Map<String, dynamic>? errors;
      if (decoded is Map) {
        final data = Map<String, dynamic>.from(decoded);
        final serverMessage = data['message'] ?? data['error'];
        if (statusMessage == null &&
            serverMessage != null &&
            serverMessage.toString().isNotEmpty) {
          message = serverMessage.toString();
        }
        if (data['errors'] is Map) {
          errors = Map<String, dynamic>.from(data['errors'] as Map);
          message = _validationMessage(errors) ?? message;
        }
      }
      return ApiException(response.statusCode ?? 0, message, errors: errors);
    }

    final message = switch (error.type) {
      DioExceptionType.connectionTimeout =>
        'Could not connect before the connection timed out. Check that the server is running and the API URL is correct.',
      DioExceptionType.sendTimeout =>
        'The request could not be sent before it timed out. Check your network connection and try again.',
      DioExceptionType.receiveTimeout =>
        'The server did not finish responding before the timeout. Please try again.',
      DioExceptionType.connectionError =>
        error.error.toString().toLowerCase().contains('refused')
            ? 'The server refused the connection. Confirm Laravel is running and reachable at the configured API URL.'
            : 'Unable to connect to the server. Check the API URL and network connection.',
      DioExceptionType.cancel => 'The request was cancelled.',
      _ => 'Unable to connect to the server.',
    };
    return ApiException(0, message);
  }

  static String? _validationMessage(Map<String, dynamic> errors) {
    for (final value in errors.values) {
      if (value is List && value.isNotEmpty) return value.first.toString();
      if (value != null) return value.toString();
    }
    return null;
  }

  static Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) => _request(
    'GET',
    path,
    queryParameters: queryParameters,
    cancelToken: cancelToken,
  );

  static Future<dynamic> post(
    String path, [
    Object? body,
    CancelToken? cancelToken,
  ]) => _request('POST', path, data: body, cancelToken: cancelToken);

  static Future<dynamic> put(
    String path, [
    Object? body,
    CancelToken? cancelToken,
  ]) => _request('PUT', path, data: body, cancelToken: cancelToken);

  static Future<dynamic> patch(
    String path, [
    Object? body,
    CancelToken? cancelToken,
  ]) => _request('PATCH', path, data: body, cancelToken: cancelToken);

  static Future<dynamic> delete(
    String path, [
    Object? body,
    CancelToken? cancelToken,
  ]) => _request('DELETE', path, data: body, cancelToken: cancelToken);

  static Future<dynamic> postMultipart(
    String path, {
    required Map<String, String> fields,
    required Map<String, String> files,
    CancelToken? cancelToken,
  }) async {
    final formData = FormData.fromMap({
      ...fields,
      for (final entry in files.entries)
        entry.key: await MultipartFile.fromFile(
          entry.value,
          filename: entry.value.split(RegExp(r'[\\/]')).last,
        ),
    });
    return _request(
      'POST',
      path,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
      cancelToken: cancelToken,
    );
  }
}
