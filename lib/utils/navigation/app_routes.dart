/// Centralized named route constants for OnionCare AI application.
/// Matches the product design blueprint screens (1 to 19 + edge states).
class AppRoutes {
  AppRoutes._();

  // Root & Navigation
  static const String defaultLocation = "/";
  static const String home = "/";

  // 1. Splash Screen
  static const String splash = "/splash";

  // 2. Language Selection
  static const String languageSelection = "/language-selection";

  // 3. Login / Create Account
  static const String login = "/login";
  static const String register = "/register";
  static const String otpVerification = "/otp-verification";
  static const String forgotPassword = "/forgot-password";

  // 4. Home Dashboard
  // home = "/"

  // 5. Scan Leaf / Camera
  static const String scanCamera = "/scan-camera";
  static const String diseaseScanCamera = scanCamera;

  // 6. Image Preview
  static const String imagePreview = "/image-preview";
  static const String diseaseScanPreview = imagePreview;

  // 7. AI Analyzing
  static const String aiAnalyzing = "/ai-analyzing";

  // 8. Disease Result
  static const String diseaseResult = "/disease-result";
  static const String diseaseScanResult = diseaseResult;

  // 9. Spray Recommendation
  static const String sprayRecommendation = "/spray-recommendation";

  // 10. Save Report Confirmation
  static const String saveReport = "/save-report";

  // 11. Scan History & 19. Empty History
  static const String scanHistory = "/scan-history";
  static const String emptyHistory = "/empty-history";

  // 12. Disease Library
  static const String diseaseLibrary = "/disease-library";
  static const String diseaseSearch = "/disease-search";

  // 13. Disease Detail
  static const String diseaseDetail = "/disease-detail";
  static const String diseaseDetails = diseaseDetail;

  // 14. Fertilizer Guide
  static const String fertilizerGuide = "/fertilizer-guide";
  static const String fertilizerCalculator = fertilizerGuide;

  // 15. Healthy Crop Tips
  static const String healthyCropTips = "/healthy-crop-tips";
  static const String harvestStorageGuide = healthyCropTips;

  // 16. Profile
  static const String profile = "/profile";
  static const String farmerProfile = profile;
  static const String myFarmDetails = "/my-farm-details";
  static const String notifications = "/notifications";
  static const String reportsAnalytics = "/reports-analytics";

  // 17. Language Settings
  static const String languageSettings = "/language-settings";

  // 18. About OnionCare AI & Edge States
  static const String aboutApp = "/about-app";
  static const String edgeStates = "/edge-states";
  static const String helpSupport = "/help-support";

  // Onion Crop Expenses & Input Diary (खत, औषध व एकूण खर्च हिशोब)
  static const String cropExpense = "/crop-expense";
  static const String onionExpenseTracker = cropExpense;

  // Legacy / Additional Advisory & Market Routes
  static const String onboarding1 = "/onboarding-1";
  static const String onboarding2 = "/onboarding-2";
  static const String onboarding3 = "/onboarding-3";
  static const String cropOverview = "/crop-overview";
  static const String nurseryManagement = "/nursery-management";
  static const String irrigationAdvisory = "/irrigation-advisory";
  static const String pestManagement = "/pest-management";
  static const String mandiLiveRates = "/mandi-live-rates";
  static const String mandiPriceTrends = "/mandi-price-trends";
  static const String mandiNearbyMarkets = "/mandi-nearby-markets";
  static const String mandiPriceAlerts = "/mandi-price-alerts";
  static const String weatherForecast = "/weather-forecast";
  static const String weatherRainAlerts = "/weather-rain-alerts";
  static const String sprayAdvisory = "/spray-advisory";
  static const String communityForum = "/community-forum";
  static const String askExpert = "/ask-expert";
  static const String questionDetails = "/question-details";
  static const String expertConsultation = "/expert-consultation";
  static const String appSettings = "/app-settings";
}

/// Alias for AppRoutes to satisfy strict AppRoute architectural requirements.
typedef AppRoute = AppRoutes;
