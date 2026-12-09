import 'package:flutter_dotenv/flutter_dotenv.dart';

DotEnv dotEnv = DotEnv();

class EnvironmentConfiguration {
  static const String _defineBaseUrl = String.fromEnvironment('BASE_URL_API');
  static const String _defineReportUrl = String.fromEnvironment('REPORT_URL_API');

  static String get baseUrlApi {
    if (_defineBaseUrl.isNotEmpty) return _defineBaseUrl;
    try {
      final val = dotEnv.env['BASE_URL_API'];
      if (val != null && val.trim().isNotEmpty) return val.trim();
    } catch (_) {}
    return 'http://127.0.0.1:8000';
  }

  static String get reportBaseUrlApi {
    if (_defineReportUrl.isNotEmpty) return _defineReportUrl;
    try {
      final val = dotEnv.env['REPORT_URL_API'];
      if (val != null && val.trim().isNotEmpty) return val.trim();
    } catch (_) {}
    return baseUrlApi;
  }

  static String get deploymentMode {
    try {
      final val = dotEnv.env['DEPLOYMENT_MODE'];
      if (val != null && val.trim().isNotEmpty) return val.trim();
    } catch (_) {}
    return 'dev';
  }
}
