import '../../environment_config/environment_config.dart';

/// OnionCare AI FastAPI Backend v1 Endpoints
class EndPoint {
  static String get appBaseUrl => EnvironmentConfiguration.baseUrlApi;
  static String get reportBaseUrlApi => EnvironmentConfiguration.reportBaseUrlApi;
  static const String apiPrefix = '/api/v1';

  // Health & App Info
  static const String health = '$apiPrefix/health';
  static const String appInfo = '$apiPrefix/app-info';

  // Authentication
  static const String register = '$apiPrefix/auth/register';
  static const String login = '$apiPrefix/auth/login';
  static const String refreshToken = '$apiPrefix/auth/refresh-token';
  static const String refreshTokenUrl = '$apiPrefix/auth/refresh-token';
  static const String logout = '$apiPrefix/auth/logout';
  static const String me = '$apiPrefix/auth/me';
  static const String forgotPassword = '$apiPrefix/auth/forgot-password';
  static const String resetPassword = '$apiPrefix/auth/reset-password';
  static const String changePassword = '$apiPrefix/auth/change-password';

  // User Profile & Preferences
  static const String userProfile = '$apiPrefix/users/profile';
  static const String userLanguage = '$apiPrefix/users/language';

  // Farms
  static const String farms = '$apiPrefix/farms';
  static String farmById(String farmId) => '$apiPrefix/farms/$farmId';
  static String farmStatistics(String farmId) => '$apiPrefix/farms/$farmId/statistics';

  // Dashboard
  static const String dashboard = '$apiPrefix/dashboard';

  // Scans & AI Disease Detection
  static const String scanUpload = '$apiPrefix/scans/upload';
  static String scanAnalyze(String scanId) => '$apiPrefix/scans/$scanId/analyze';
  static String scanResult(String scanId) => '$apiPrefix/scans/$scanId/result';
  static String scanImage(String scanId) => '$apiPrefix/scans/$scanId/image';
  static String scanRecommendations(String scanId) =>
      '$apiPrefix/scans/$scanId/recommendations';

  // Scan History
  static const String history = '$apiPrefix/history';
  static String historyById(String scanId) => '$apiPrefix/history/$scanId';

  // Disease Knowledge Base
  static const String diseases = '$apiPrefix/diseases';
  static const String diseaseSearch = '$apiPrefix/diseases/search';
  static String diseaseById(String diseaseId) => '$apiPrefix/diseases/$diseaseId';

  // Treatments, Sprays, Organic & Recommendations
  static const String diseaseTreatments = '$apiPrefix/treatments/diseases';
  static String diseaseTreatmentByDisease(String diseaseId) =>
      '$apiPrefix/treatments/diseases/$diseaseId';
  static const String organicTreatments = '$apiPrefix/treatments/organic';
  static String organicTreatmentByDisease(String diseaseId) =>
      '$apiPrefix/treatments/organic/$diseaseId';
  static const String sprayRecommendations = '$apiPrefix/recommendations/sprays';
  static String sprayRecommendationsByDisease(String diseaseId) =>
      '$apiPrefix/recommendations/sprays/$diseaseId';
  static const String fertilizerRecommendations = '$apiPrefix/recommendations/fertilizers';
  static const String recommendationHistory = '$apiPrefix/recommendations/history';

  // Fertilizer & Crop Tips Advisory
  static const String fertilizers = '$apiPrefix/fertilizers';
  static const String fertilizerSearch = '$apiPrefix/fertilizers/search';
  static const String cropTips = '$apiPrefix/crop-tips';
  static const String cropTipCategories = '$apiPrefix/crop-tips/categories';

  // Reports & Analytics
  static const String analyticsDashboard = '$apiPrefix/analytics/dashboard';
  static const String analyticsDiseases = '$apiPrefix/analytics/diseases';
  static String scanReportPdf(String scanId) => '$apiPrefix/reports/scans/$scanId/pdf';
  static const String summaryReportPdf = '$apiPrefix/reports/summary/pdf';

  // Notifications & Reminders
  static const String notifications = '$apiPrefix/notifications';
  static const String notificationUnreadCount = '$apiPrefix/notifications/unread-count';
  static const String notificationPreferences = '$apiPrefix/notifications/preferences';
  static const String deviceTokens = '$apiPrefix/notifications/device-tokens';
  static const String reminders = '$apiPrefix/reminders';
}
