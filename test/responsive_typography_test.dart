import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onion/features/advisory/view/fertilizer_guide_screen.dart';
import 'package:onion/features/advisory/view/healthy_crop_tips_screen.dart';
import 'package:onion/features/auth/view/login_screen.dart';
import 'package:onion/features/diseases/view/disease_detail_screen.dart';
import 'package:onion/features/diseases/view/disease_library_screen.dart';
import 'package:onion/features/history/view/empty_history_screen.dart';
import 'package:onion/features/history/view/scan_history_screen.dart';
import 'package:onion/features/history/widget/empty_history_widget.dart';
import 'package:onion/features/home/view/home_screen.dart';
import 'package:onion/features/language/view/language_selection_screen.dart';
import 'package:onion/features/profile/view/about_app_screen.dart';
import 'package:onion/features/profile/view/language_settings_screen.dart';
import 'package:onion/features/profile/view/profile_screen.dart';
import 'package:onion/features/scan/view/disease_result_screen.dart';
import 'package:onion/features/scan/view/edge_states_screen.dart';
import 'package:onion/features/scan/view/image_preview_screen.dart';
import 'package:onion/features/scan/view/save_report_screen.dart';
import 'package:onion/features/scan/view/scan_camera_screen.dart';
import 'package:onion/features/scan/view/spray_recommendation_screen.dart';
import 'package:onion/features/splash/view/splash_screen.dart';
import 'package:onion/utils/constants/app_colors.dart';
import 'package:onion/utils/constants/app_images.dart';
import 'package:onion/utils/constants/app_strings/app_strings.dart';
import 'package:onion/utils/navigation/app_routes.dart';
import 'package:onion/utils/navigation/route_manager.dart';
import 'package:onion/utils/responsive/responsive_helper.dart';
import 'package:onion/utils/themes/app_text_style.dart';
import 'package:onion/utils/widgets/edge_states_widget.dart';

void main() {
  setUp(() {
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  group('A. ResponsiveHelper & MediaQuery Tests', () {
    testWidgets('Validates breakpoints and padding for Small (<360dp) screens',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveHelper.width(context), 320);
              expect(ResponsiveHelper.isSmall(context), isTrue);
              expect(ResponsiveHelper.isMedium(context), isFalse);
              expect(ResponsiveHelper.isLarge(context), isFalse);
              expect(ResponsiveHelper.horizontalPadding(context), 12.0);
              expect(ResponsiveHelper.gridColumns(context), 2);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('Validates breakpoints and padding for Medium (360-599dp) screens',
        (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveHelper.width(context), 400);
              expect(ResponsiveHelper.isSmall(context), isFalse);
              expect(ResponsiveHelper.isMedium(context), isTrue);
              expect(ResponsiveHelper.isLarge(context), isFalse);
              expect(ResponsiveHelper.horizontalPadding(context), 16.0);
              expect(ResponsiveHelper.gridColumns(context), 2);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('Validates breakpoints and padding for Large (>=600dp) screens',
        (tester) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveHelper.width(context), 768);
              expect(ResponsiveHelper.isSmall(context), isFalse);
              expect(ResponsiveHelper.isMedium(context), isFalse);
              expect(ResponsiveHelper.isLarge(context), isTrue);
              expect(ResponsiveHelper.horizontalPadding(context), 24.0);
              expect(ResponsiveHelper.gridColumns(context), 4);
              return const SizedBox();
            },
          ),
        ),
      );
    });
  });

  group('B. Centralized Typography (AppTextStyle) Tests', () {
    test('Verifies all required text styles are defined and have font fallbacks', () {
      expect(AppTextStyle.displayLarge.fontSize, 30.0);
      expect(AppTextStyle.headlineLarge.fontSize, 22.0);
      expect(AppTextStyle.screenTitle.fontSize, 20.0);
      expect(AppTextStyle.sectionHeading.fontSize, 16.0);
      expect(AppTextStyle.cardTitle.fontSize, 15.0);

      expect(AppTextStyle.bodyLarge.fontSize, 16.0);
      expect(AppTextStyle.bodyMedium.fontSize, 14.0);
      expect(AppTextStyle.bodySmall.fontSize, 12.0);

      expect(AppTextStyle.secondaryText.fontSize, 13.0);
      expect(AppTextStyle.caption.fontSize, 11.0);

      expect(AppTextStyle.buttonLarge.fontSize, 16.0);
      expect(AppTextStyle.buttonMedium.fontSize, 14.0);

      expect(AppTextStyle.formLabel.fontSize, 14.0);
      expect(AppTextStyle.inputText.fontSize, 14.0);
      expect(AppTextStyle.inputHint.fontSize, 14.0);

      expect(AppTextStyle.errorMessage.fontSize, 12.0);
      expect(AppTextStyle.statusSuccess.fontSize, 12.0);

      // Devanagari script fallbacks for Marathi & Hindi
      expect(AppTextStyle.devanagariFallback, contains('Noto Sans Devanagari'));
      expect(AppTextStyle.screenTitle.fontFamilyFallback, contains('Noto Sans Devanagari'));
      expect(AppTextStyle.bodyMedium.fontFamilyFallback, contains('Noto Sans Devanagari'));

      // Material 3 TextTheme integration
      final theme = AppTextStyle.textTheme;
      expect(theme.titleLarge, equals(AppTextStyle.screenTitle));
      expect(theme.bodyMedium, equals(AppTextStyle.bodyMedium));
    });

    test('Verifies AppColor, AppImages and AppStrings centralization', () {
      expect(AppColors.primary, equals(AppColor.primary));
      expect(AppColor.primary, const Color(0xFF1B5E20));
      expect(AppColor.background, const Color(0xFFF6F8F5));
      expect(AppStrings.appName, "OnionCare AI");
      expect(AppString.appName, "OnionCare AI");
      expect(AppImages.splash, isNotEmpty);
      expect(AppRoutes.home, "/");
      expect(AppRoute.home, "/");
      expect(RouteManager.getPages.length, greaterThanOrEqualTo(18));
    });
  });

  group('C. Multi-Screen Blueprint Testing (All 19 Screens without overflow)', () {
    testWidgets('Screen 1: Splash Screen renders without overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      expect(find.text("OnionCare AI"), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('Screen 2: Language Selection renders without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: LanguageSelectionScreen()));
      expect(tester.takeException(), isNull);
      expect(find.text("Select Language"), findsOneWidget);
      expect(find.text("मराठी"), findsOneWidget);
    });

    testWidgets('Screen 3: Login Screen renders without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      expect(tester.takeException(), isNull);
      expect(find.text("Welcome Back!"), findsOneWidget);
    });

    testWidgets('Screen 4: Home Dashboard renders without overflow on 320x640', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('Screen 5: Scan Leaf Camera renders properly', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: ScanCameraScreen()));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Screen 6: Image Preview Screen renders without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: ImagePreviewScreen()));
      expect(tester.takeException(), isNull);
      expect(find.text("Selected Image"), findsOneWidget);
      expect(find.text("Analyze Leaf"), findsOneWidget);
    });

    testWidgets('Screen 8: Disease Result Screen renders without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: DiseaseResultScreen()));
      expect(tester.takeException(), isNull);
      expect(find.text("Disease Result"), findsOneWidget);
    });

    testWidgets('Screen 9: Spray Recommendation Screen renders without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: SprayRecommendationScreen()));
      expect(tester.takeException(), isNull);
      expect(find.text("Spray Recommendation"), findsOneWidget);
    });

    testWidgets('Screen 10: Save Report Screen renders without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: SaveReportScreen()));
      expect(tester.takeException(), isNull);
      expect(find.text("Report Saved!"), findsOneWidget);
    });

    testWidgets('Screen 11 & 19: Scan History Screen & Empty History render cleanly', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: ScanHistoryScreen()));
      expect(tester.takeException(), isNull);
      expect(find.text("Scan History"), findsOneWidget);

      await tester.pumpWidget(const MaterialApp(home: Scaffold(body: EmptyHistoryWidget())));
      expect(tester.takeException(), isNull);
      expect(find.text("No History Found"), findsOneWidget);
    });

    testWidgets('Screen 12 & 13: Disease Library and Detail Screen render without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: DiseaseLibraryScreen()));
      expect(tester.takeException(), isNull);
      expect(find.text("Onion Disease Library"), findsOneWidget);

      await tester.pumpWidget(const MaterialApp(home: DiseaseDetailScreen()));
      expect(tester.takeException(), isNull);
      expect(find.text("Purple Blotch"), findsOneWidget);
    });

    testWidgets('Screen 14 & 15: Fertilizer Guide and Crop Tips render cleanly', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: FertilizerGuideScreen()));
      expect(tester.takeException(), isNull);
      expect(find.text("Fertilizer Guide"), findsOneWidget);

      await tester.pumpWidget(const MaterialApp(home: HealthyCropTipsScreen()));
      expect(tester.takeException(), isNull);
      expect(find.text("Healthy Crop Tips"), findsOneWidget);
    });

    testWidgets('Screen 16, 17, 18: Profile, Language Settings, About render without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
      expect(tester.takeException(), isNull);
      expect(find.text("Rohan Tormal"), findsOneWidget);

      await tester.pumpWidget(const MaterialApp(home: LanguageSettingsScreen()));
      expect(tester.takeException(), isNull);
      expect(find.text("Language Settings"), findsOneWidget);

      await tester.pumpWidget(const MaterialApp(home: AboutAppScreen()));
      expect(tester.takeException(), isNull);
      expect(find.text("About OnionCare AI"), findsOneWidget);

      await tester.pumpWidget(const MaterialApp(home: EmptyHistoryScreen()));
      expect(tester.takeException(), isNull);
      expect(find.text("No History Found"), findsOneWidget);
    });

    testWidgets('Edge States render cleanly for all conditions', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EdgeStatesWidget(type: EdgeStateType.noLeaf),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text("No Leaf Detected"), findsOneWidget);

      await tester.pumpWidget(const MaterialApp(home: EdgeStatesScreen()));
      expect(tester.takeException(), isNull);
      expect(find.text("Error & Edge States"), findsOneWidget);
    });
  });
}
