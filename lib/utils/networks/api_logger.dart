// ignore_for_file: non_constant_identifier_names
import 'dart:convert';
import 'dart:developer';
import 'package:dio/dio.dart';

class ApiLogger {
  static void printLog(Object object) {
    log('$object');
  }

  static void specialLog(Object msg) {
    log('\x1B[36m$msg\x1B[0m');
  }

  static void logInfo(Object msg) {
    log('\x1B[34m$msg\x1B[0m');
  }

  static void logSuccess(Object msg) {
    log('\x1B[32m$msg\x1B[0m');
  }

  static void logWarning(Object msg) {
    log('\x1B[33m$msg\x1B[0m');
  }

  static void logError(Object msg) {
    log('\x1B[31m$msg\x1B[0m');
  }

  static Map<String, dynamic> _redactHeaders(Map<String, dynamic> headers) {
    final sanitized = <String, dynamic>{};
    headers.forEach((key, value) {
      if (key.toLowerCase() == 'authorization') {
        sanitized[key] = 'Bearer ***';
      } else {
        sanitized[key] = value;
      }
    });
    return sanitized;
  }

  static String _safeSerializeBody(dynamic data) {
    if (data == null) return 'null';
    if (data is FormData) {
      return '<FormData fields=${data.fields.length} files=${data.files.length}>';
    }
    try {
      return jsonEncode(data);
    } catch (_) {
      return data.toString();
    }
  }

  static void logDioError(DioException error) {
    if (error.response != null) {
      logError('API Error [${error.response!.statusCode}] ${error.requestOptions.path}');
      logError('Response: ${_safeSerializeBody(error.response!.data)}');
    } else {
      logError('API Network Error [${error.type}]: ${error.message}');
    }
  }

  static void logDioRequest(RequestOptions request) {
    logInfo('API ${request.method} ${request.uri}');
    logInfo('Headers: ${jsonEncode(_redactHeaders(request.headers))}');
    logInfo('Body: ${_safeSerializeBody(request.data)}');
  }

  static void logDioResponse(Response response) {
    logSuccess('API ${response.statusCode} ${response.requestOptions.uri}');
  }
}
