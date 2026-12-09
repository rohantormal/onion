import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../features/advisory/controller/advisory_controller.dart';
import '../../features/advisory/view/fertilizer_guide_screen.dart';
import '../../features/advisory/view/healthy_crop_tips_screen.dart';
import '../../features/auth/controller/auth_controller.dart';
import '../../features/auth/view/login_screen.dart';
import '../../features/diseases/controller/disease_controller.dart';
import '../../features/diseases/view/disease_detail_screen.dart';
import '../../features/diseases/view/disease_library_screen.dart';
import '../../features/history/controller/history_controller.dart';
import '../../features/history/view/empty_history_screen.dart';
import '../../features/history/view/scan_history_screen.dart';
import '../../features/home/controller/home_controller.dart';
import '../../features/home/view/home_screen.dart';
import '../../features/language/controller/language_controller.dart';
import '../../features/language/view/language_selection_screen.dart';
import '../../features/profile/controller/profile_controller.dart';
import '../../features/profile/view/about_app_screen.dart';
import '../../features/profile/view/language_settings_screen.dart';
import '../../features/profile/view/profile_screen.dart';
import '../../features/scan/controller/scan_controller.dart';
import '../../features/scan/view/ai_analyzing_screen.dart';
import '../../features/scan/view/disease_result_screen.dart';
import '../../features/scan/view/edge_states_screen.dart';
import '../../features/scan/view/image_preview_screen.dart';
import '../../features/scan/view/save_report_screen.dart';
import '../../features/scan/view/scan_camera_screen.dart';
import '../../features/scan/view/spray_recommendation_screen.dart';
import '../../features/splash/controller/splash_controller.dart';
import '../../features/splash/view/splash_screen.dart';
import '../../features/expense/controller/onion_expense_controller.dart';
import '../../features/expense/view/onion_expense_screen.dart';
import '../../features/farms/controller/farm_controller.dart';
import '../../features/farms/view/my_farms_screen.dart';
import '../../features/notifications/controller/notification_controller.dart';
import '../../features/notifications/view/notifications_screen.dart';
import '../../features/reports/controller/analytics_controller.dart';
import '../../features/reports/view/reports_analytics_screen.dart';
import '../constants/app_strings/local_storage_key_strings.dart';
import '../services/app_state_service.dart';
import 'app_routes.dart';

/// Centralized Route Manager configuring all GetX routes for OnionCare AI.
class RouteManager {
  RouteManager._();

  static final List<GetPage> getPages = [
    // 1. Splash
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<SplashController>(() => SplashController())),
    ),
    // 2. Language Selection
    GetPage(
      name: AppRoutes.languageSelection,
      page: () => const LanguageSelectionScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<LanguageController>(() => LanguageController())),
    ),
    // 3. Login
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<AuthController>(() => AuthController())),
    ),
    // 4. Home Dashboard
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<HomeController>(() => HomeController())),
    ),
    // 5. Scan Camera
    GetPage(
      name: AppRoutes.scanCamera,
      page: () => const ScanCameraScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<ScanController>(() => ScanController())),
    ),
    // 6. Image Preview
    GetPage(
      name: AppRoutes.imagePreview,
      page: () => const ImagePreviewScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<ScanController>(() => ScanController())),
    ),
    // 7. AI Analyzing
    GetPage(
      name: AppRoutes.aiAnalyzing,
      page: () => const AiAnalyzingScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<ScanController>(() => ScanController())),
    ),
    // 8. Disease Result
    GetPage(
      name: AppRoutes.diseaseResult,
      page: () => const DiseaseResultScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<ScanController>(() => ScanController())),
    ),
    // 9. Spray Recommendation
    GetPage(
      name: AppRoutes.sprayRecommendation,
      page: () => const SprayRecommendationScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<ScanController>(() => ScanController())),
    ),
    // 10. Save Report Confirmation
    GetPage(
      name: AppRoutes.saveReport,
      page: () => const SaveReportScreen(),
    ),
    // 11. Scan History & 19. Empty History
    GetPage(
      name: AppRoutes.scanHistory,
      page: () => const ScanHistoryScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<HistoryController>(() => HistoryController())),
    ),
    // 12. Disease Library
    GetPage(
      name: AppRoutes.diseaseLibrary,
      page: () => const DiseaseLibraryScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<DiseaseController>(() => DiseaseController())),
    ),
    // 13. Disease Detail
    GetPage(
      name: AppRoutes.diseaseDetail,
      page: () => const DiseaseDetailScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<DiseaseController>(() => DiseaseController())),
    ),
    // 14. Fertilizer Guide
    GetPage(
      name: AppRoutes.fertilizerGuide,
      page: () => const FertilizerGuideScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<AdvisoryController>(() => AdvisoryController())),
    ),
    // 15. Healthy Crop Tips
    GetPage(
      name: AppRoutes.healthyCropTips,
      page: () => const HealthyCropTipsScreen(),
    ),
    // 16. Profile
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<ProfileController>(() => ProfileController())),
    ),
    // 17. Language Settings
    GetPage(
      name: AppRoutes.languageSettings,
      page: () => const LanguageSettingsScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<ProfileController>(() => ProfileController())),
    ),
    // 18. About OnionCare AI
    GetPage(
      name: AppRoutes.aboutApp,
      page: () => const AboutAppScreen(),
    ),
    // 19. Empty History
    GetPage(
      name: AppRoutes.emptyHistory,
      page: () => const EmptyHistoryScreen(),
    ),
    // Error & Edge States Preview
    GetPage(
      name: AppRoutes.edgeStates,
      page: () => const EdgeStatesScreen(),
    ),
    // Onion Crop Expense & Input Tracker
    GetPage(
      name: AppRoutes.cropExpense,
      page: () => const OnionExpenseScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<OnionExpenseController>(() => OnionExpenseController())),
    ),
    GetPage(
      name: AppRoutes.myFarmDetails,
      page: () => const MyFarmsScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<FarmController>(() => FarmController())),
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<NotificationController>(() => NotificationController())),
    ),
    GetPage(
      name: AppRoutes.reportsAnalytics,
      page: () => const ReportsAnalyticsScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<AnalyticsController>(() => AnalyticsController())),
    ),
  ];
}

/// GoRouter configuration providing page transitions for all 19 screens.
class AppRouter {
  late AppStateService appStateService;
  AppRouter(this.appStateService);

  late final GoRouter router = GoRouter(
    navigatorKey: LocalStorageKeyStrings.appNavKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => hcCustomTransitionPage(const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.languageSelection,
        pageBuilder: (context, state) => hcCustomTransitionPage(const LanguageSelectionScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => hcCustomTransitionPage(const LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (context, state) {
          if (!Get.isRegistered<HomeController>()) {
            Get.lazyPut<HomeController>(() => HomeController());
          }
          return hcCustomTransitionPage(const HomeScreen());
        },
      ),
      GoRoute(
        path: AppRoutes.scanCamera,
        pageBuilder: (context, state) => hcCustomTransitionPage(const ScanCameraScreen()),
      ),
      GoRoute(
        path: AppRoutes.imagePreview,
        pageBuilder: (context, state) => hcCustomTransitionPage(const ImagePreviewScreen()),
      ),
      GoRoute(
        path: AppRoutes.aiAnalyzing,
        pageBuilder: (context, state) => hcCustomTransitionPage(const AiAnalyzingScreen()),
      ),
      GoRoute(
        path: AppRoutes.diseaseResult,
        pageBuilder: (context, state) => hcCustomTransitionPage(const DiseaseResultScreen()),
      ),
      GoRoute(
        path: AppRoutes.sprayRecommendation,
        pageBuilder: (context, state) => hcCustomTransitionPage(const SprayRecommendationScreen()),
      ),
      GoRoute(
        path: AppRoutes.saveReport,
        pageBuilder: (context, state) => hcCustomTransitionPage(const SaveReportScreen()),
      ),
      GoRoute(
        path: AppRoutes.scanHistory,
        pageBuilder: (context, state) => hcCustomTransitionPage(const ScanHistoryScreen()),
      ),
      GoRoute(
        path: AppRoutes.emptyHistory,
        pageBuilder: (context, state) => hcCustomTransitionPage(const EmptyHistoryScreen()),
      ),
      GoRoute(
        path: AppRoutes.diseaseLibrary,
        pageBuilder: (context, state) => hcCustomTransitionPage(const DiseaseLibraryScreen()),
      ),
      GoRoute(
        path: AppRoutes.diseaseDetail,
        pageBuilder: (context, state) => hcCustomTransitionPage(const DiseaseDetailScreen()),
      ),
      GoRoute(
        path: AppRoutes.fertilizerGuide,
        pageBuilder: (context, state) => hcCustomTransitionPage(const FertilizerGuideScreen()),
      ),
      GoRoute(
        path: AppRoutes.healthyCropTips,
        pageBuilder: (context, state) => hcCustomTransitionPage(const HealthyCropTipsScreen()),
      ),
      GoRoute(
        path: AppRoutes.profile,
        pageBuilder: (context, state) => hcCustomTransitionPage(const ProfileScreen()),
      ),
      GoRoute(
        path: AppRoutes.languageSettings,
        pageBuilder: (context, state) => hcCustomTransitionPage(const LanguageSettingsScreen()),
      ),
      GoRoute(
        path: AppRoutes.aboutApp,
        pageBuilder: (context, state) => hcCustomTransitionPage(const AboutAppScreen()),
      ),
      GoRoute(
        path: AppRoutes.edgeStates,
        pageBuilder: (context, state) => hcCustomTransitionPage(const EdgeStatesScreen()),
      ),
      GoRoute(
        path: AppRoutes.cropExpense,
        pageBuilder: (context, state) {
          if (!Get.isRegistered<OnionExpenseController>()) {
            Get.lazyPut<OnionExpenseController>(() => OnionExpenseController());
          }
          return hcCustomTransitionPage(const OnionExpenseScreen());
        },
      ),
      GoRoute(
        path: AppRoutes.myFarmDetails,
        pageBuilder: (context, state) => hcCustomTransitionPage(const MyFarmsScreen()),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        pageBuilder: (context, state) => hcCustomTransitionPage(const NotificationsScreen()),
      ),
      GoRoute(
        path: AppRoutes.reportsAnalytics,
        pageBuilder: (context, state) => hcCustomTransitionPage(const ReportsAnalyticsScreen()),
      ),
    ],
  );
}

CustomTransitionPage<dynamic> hcCustomTransitionPage(Widget widget) {
  return CustomTransitionPage(
    child: widget,
    transitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}
