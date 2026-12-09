import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../dependency_locator.dart';
import 'app_interceptor.dart';
import 'end_point.dart';

class ApiException implements Exception {
  final String message;
  final String? errorCode;
  final int? statusCode;

  const ApiException({
    required this.message,
    this.errorCode,
    this.statusCode,
  });

  @override
  String toString() => message;
}

class NetworkService {
  NetworkService() {
    _dio = Dio(_getOptions())..interceptors.addAll({appInterceptor});
  }

  final AppInterceptor appInterceptor = getIt<AppInterceptor>();
  late final Dio _dio;

  String get _baseUrl => EndPoint.appBaseUrl;
  String get _reportUrl => EndPoint.reportBaseUrlApi;

  void updateAuthToken(String token) {
    if (token.isEmpty) {
      _dio.options.headers.remove('Authorization');
    } else {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  BaseOptions _getOptions() => BaseOptions(
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        connectTimeout: const Duration(seconds: 45),
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 60),
      );

  static String extractErrorMessage(
    dynamic error, {
    String fallback = 'Request failed. Please try again.',
  }) {
    if (error is ApiException) return error.message;
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final details = data['details'];
        if (details is List && details.isNotEmpty && details.first is Map) {
          final firstMsg = details.first['message'];
          if (firstMsg is String && firstMsg.trim().isNotEmpty) {
            return firstMsg.trim();
          }
        }
        final msg = data['message'];
        if (msg is String && msg.trim().isNotEmpty) {
          return msg.trim();
        }
      }
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout) {
        return 'Cannot reach OnionCare server. Check internet or backend URL.';
      }
      if (error.message != null && error.message!.trim().isNotEmpty) {
        return error.message!.trim();
      }
    }
    return fallback;
  }

  Never _rethrowApiError(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      String? errorCode;
      if (data is Map && data['error_code'] is String) {
        errorCode = data['error_code'] as String;
      }
      throw ApiException(
        message: extractErrorMessage(error),
        errorCode: errorCode,
        statusCode: error.response?.statusCode,
      );
    }
    if (error is ApiException) throw error;
    throw ApiException(message: error.toString());
  }

  Uri _buildUri(
    String url, {
    String? baseUrl,
    Map<String, dynamic>? queryParameters,
  }) {
    String base = (baseUrl ?? _baseUrl).trim();
    if (base.isEmpty) {
      base = 'http://127.0.0.1:8000';
    }
    while (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }
    if (!base.startsWith('http://') && !base.startsWith('https://')) {
      base = 'http://$base';
    }

    final parsed = Uri.parse(base);
    final cleanPath = url.startsWith('/') ? url : '/$url';
    final combinedPath = (parsed.path.isNotEmpty && parsed.path != '/')
        ? '${parsed.path}$cleanPath'.replaceAll('//', '/')
        : cleanPath;

    final normalizedParams = queryParameters?.map(
      (k, v) => MapEntry(k, v?.toString()),
    );

    return parsed.replace(
      path: combinedPath,
      queryParameters: (normalizedParams != null && normalizedParams.isNotEmpty)
          ? normalizedParams
          : null,
    );
  }

  Dio _createDioInstance(bool unauthorizedFallback) {
    final dioInstance = Dio(_getOptions());
    dioInstance.interceptors.add(Logging(dioInstance));
    if (!unauthorizedFallback) {
      dioInstance.interceptors.add(appInterceptor);
    }
    return dioInstance;
  }

  Future<dynamic> getRequest(
    String url, {
    String? baseUrl,
    Map<String, dynamic>? queryParameters,
    bool unauthorizedFallback = false,
  }) async {
    try {
      final dioInstance = _createDioInstance(unauthorizedFallback);
      final endpoint = _buildUri(url, baseUrl: baseUrl, queryParameters: queryParameters);
      final response = await dioInstance.getUri(
        endpoint,
        options: Options(extra: {'skipAuth': unauthorizedFallback}),
      );
      return response.data;
    } catch (e) {
      _rethrowApiError(e);
    }
  }

  Future<Uint8List> getBytesRequest(
    String url, {
    String? baseUrl,
    Map<String, dynamic>? queryParameters,
    bool unauthorizedFallback = false,
  }) async {
    try {
      final dioInstance = _createDioInstance(unauthorizedFallback);
      final endpoint = _buildUri(url, baseUrl: baseUrl, queryParameters: queryParameters);
      final response = await dioInstance.getUri<List<int>>(
        endpoint,
        options: Options(
          responseType: ResponseType.bytes,
          extra: {'skipAuth': unauthorizedFallback},
        ),
      );
      return Uint8List.fromList(response.data ?? const <int>[]);
    } catch (e) {
      _rethrowApiError(e);
    }
  }

  Future<dynamic> getRequestReport(
    String url, {
    String? reportBaseUrl,
    Map<String, dynamic>? queryParameters,
    bool unauthorizedFallback = false,
  }) async {
    try {
      final dioInstance = _createDioInstance(unauthorizedFallback);
      final endpoint = _buildUri(
        url,
        baseUrl: reportBaseUrl ?? _reportUrl,
        queryParameters: queryParameters,
      );
      final response = await dioInstance.getUri(
        endpoint,
        options: Options(extra: {'skipAuth': unauthorizedFallback}),
      );
      return response.data;
    } catch (e) {
      _rethrowApiError(e);
    }
  }

  Future<dynamic> postRequest(
    String url, {
    Map<String, dynamic>? body,
    String? baseUrl,
    bool unauthorizedFallback = false,
  }) async {
    try {
      final dioInstance = _createDioInstance(unauthorizedFallback);
      final endpoint = _buildUri(url, baseUrl: baseUrl);
      final response = await dioInstance.postUri(
        endpoint,
        data: body ?? {},
        options: Options(extra: {'skipAuth': unauthorizedFallback}),
      );
      return response.data;
    } catch (e) {
      _rethrowApiError(e);
    }
  }

  Future<dynamic> putRequest(
    String url, {
    Map<String, dynamic>? body,
    String? baseUrl,
    bool unauthorizedFallback = false,
  }) async {
    try {
      final dioInstance = _createDioInstance(unauthorizedFallback);
      final endpoint = _buildUri(url, baseUrl: baseUrl);
      final response = await dioInstance.putUri(
        endpoint,
        data: body ?? {},
        options: Options(extra: {'skipAuth': unauthorizedFallback}),
      );
      return response.data;
    } catch (e) {
      _rethrowApiError(e);
    }
  }

  Future<dynamic> patchRequest(
    String url, {
    Map<String, dynamic>? body,
    String? baseUrl,
    bool unauthorizedFallback = false,
  }) async {
    try {
      final dioInstance = _createDioInstance(unauthorizedFallback);
      final endpoint = _buildUri(url, baseUrl: baseUrl);
      final response = await dioInstance.patchUri(
        endpoint,
        data: body ?? {},
        options: Options(extra: {'skipAuth': unauthorizedFallback}),
      );
      return response.data;
    } catch (e) {
      _rethrowApiError(e);
    }
  }

  Future<dynamic> deleteRequest(
    String url, {
    String? baseUrl,
    bool unauthorizedFallback = false,
  }) async {
    try {
      final dioInstance = _createDioInstance(unauthorizedFallback);
      final endpoint = _buildUri(url, baseUrl: baseUrl);
      final response = await dioInstance.deleteUri(
        endpoint,
        options: Options(extra: {'skipAuth': unauthorizedFallback}),
      );
      return response.data;
    } catch (e) {
      _rethrowApiError(e);
    }
  }

  Future<dynamic> postFileRequest(
    String url, {
    String? baseUrl,
    String? filePath,
    Uint8List? bytes,
    String? fileName,
    Function(double progress)? onProgress,
    Map<String, dynamic>? extraBody,
    bool unauthorizedFallback = false,
  }) async {
    try {
      final MultipartFile multipartFile;
      final resolvedName = (fileName != null && fileName.trim().isNotEmpty)
          ? fileName.trim()
          : (filePath != null && filePath.isNotEmpty)
              ? filePath.split(RegExp(r'[/\\]')).last
              : 'onion_leaf.jpg';

      if (bytes != null && bytes.isNotEmpty) {
        multipartFile = MultipartFile.fromBytes(bytes, filename: resolvedName);
      } else if (!kIsWeb && filePath != null && filePath.isNotEmpty && File(filePath).existsSync()) {
        multipartFile = await MultipartFile.fromFile(filePath, filename: resolvedName);
      } else {
        throw const ApiException(
          message: 'No image file or bytes provided for upload.',
          errorCode: 'INVALID_IMAGE',
        );
      }

      final formMap = <String, dynamic>{'file': multipartFile};
      if (extraBody != null) {
        extraBody.forEach((key, value) {
          if (value != null) formMap[key] = value.toString();
        });
      }

      final dioInstance = _createDioInstance(unauthorizedFallback);
      dioInstance.options.headers.remove('Content-Type');
      final endpoint = _buildUri(url, baseUrl: baseUrl);

      final response = await dioInstance.postUri(
        endpoint,
        data: FormData.fromMap(formMap),
        options: Options(
          extra: {'skipAuth': unauthorizedFallback},
          headers: {'Accept': 'application/json'},
        ),
        onSendProgress: onProgress != null
            ? (sent, total) {
                if (total > 0) onProgress(sent / total);
              }
            : null,
      );
      return response.data;
    } catch (e) {
      _rethrowApiError(e);
    }
  }
}
