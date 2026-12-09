import 'dart:async';
import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_strings/local_storage_key_strings.dart';
import '../navigation/app_routes.dart';
import 'api_logger.dart';
import 'end_point.dart';

class AppInterceptor extends Interceptor {
  AppInterceptor(
    this._baseUrl, {
    this.skipUnauthorizedHandler = false,
  });

  final String _baseUrl;
  final bool skipUnauthorizedHandler;
  static Completer<String?>? _refreshCompleter;

  static const Set<String> _publicAuthPaths = {
    EndPoint.login,
    EndPoint.register,
    EndPoint.refreshToken,
    EndPoint.forgotPassword,
    EndPoint.resetPassword,
  };

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.extra['skipUnauthorizedHandler'] = skipUnauthorizedHandler;

    final skipAuth = options.extra['skipAuth'] as bool? ?? false;
    if (!skipAuth && !options.headers.containsKey('Authorization')) {
      try {
        final token =
            GetStorage().read<String>(LocalStorageKeyStrings.accessToken) ?? '';
        if (token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
      } catch (_) {}
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    return handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final requestOptions = err.requestOptions;
    final skipHandler =
        requestOptions.extra['skipUnauthorizedHandler'] as bool? ?? false;
    final alreadyRetried = requestOptions.extra['_retried'] as bool? ?? false;
    final isPublicAuth = _publicAuthPaths.any((p) => requestOptions.path.endsWith(p));

    if (statusCode == 401 && !skipHandler && !alreadyRetried && !isPublicAuth) {
      final newAccessToken = await _refreshAccessTokenLocked();
      if (newAccessToken != null && newAccessToken.isNotEmpty) {
        try {
          requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
          requestOptions.extra['_retried'] = true;

          final retryDio = Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 60),
              receiveTimeout: const Duration(seconds: 60),
              sendTimeout: const Duration(seconds: 60),
            ),
          );
          final response = await retryDio.fetch<dynamic>(requestOptions);
          return handler.resolve(response);
        } on DioException catch (retryErr) {
          if (retryErr.response?.statusCode == 401) {
            await logoutUnauthorized();
          }
          return handler.next(retryErr);
        }
      } else {
        await logoutUnauthorized();
      }
    }

    handler.next(err);
  }

  Future<String?> _refreshAccessTokenLocked() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }
    _refreshCompleter = Completer<String?>();
    try {
      final token = await onRequireRefreshAccessToken();
      _refreshCompleter!.complete(token);
      return token;
    } catch (e) {
      _refreshCompleter!.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<String?> onRequireRefreshAccessToken() async {
    try {
      final box = GetStorage();
      final refreshToken =
          box.read<String>(LocalStorageKeyStrings.refreshToken) ?? '';
      if (refreshToken.isEmpty) return null;

      String base = EndPoint.appBaseUrl.isNotEmpty ? EndPoint.appBaseUrl : _baseUrl;
      while (base.endsWith('/')) {
        base = base.substring(0, base.length - 1);
      }
      final uri = Uri.parse('$base${EndPoint.refreshToken}');
      final resp = await Dio().postUri(
        uri,
        data: {'refresh_token': refreshToken},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      final data = resp.data is Map<String, dynamic>
          ? (resp.data['data'] as Map<String, dynamic>? ?? resp.data as Map<String, dynamic>)
          : null;
      final accessToken = data?['access_token'] as String?;
      final rotatedRefresh = data?['refresh_token'] as String?;

      if (accessToken != null && accessToken.isNotEmpty) {
        await box.write(LocalStorageKeyStrings.accessToken, accessToken);
        if (rotatedRefresh != null && rotatedRefresh.isNotEmpty) {
          await box.write(LocalStorageKeyStrings.refreshToken, rotatedRefresh);
        }
        return accessToken;
      }
      return null;
    } catch (e, stack) {
      log('Error while refreshing token: $e\n$stack');
      return null;
    }
  }
}

Future<void> logoutUnauthorized() async {
  log('Unauthorized session cleared; redirecting to login');
  try {
    final box = GetStorage();
    await box.remove(LocalStorageKeyStrings.accessToken);
    await box.remove(LocalStorageKeyStrings.refreshToken);
    await box.write(LocalStorageKeyStrings.isLogin, false);
  } catch (_) {}
  try {
    LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.login);
  } catch (_) {}
}

class Logging extends Interceptor {
  final Dio dio;

  Logging(this.dio);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    ApiLogger.logDioRequest(options);
    return super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    ApiLogger.logDioResponse(response);
    return super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    ApiLogger.logDioError(err);
    return super.onError(err, handler);
  }
}
