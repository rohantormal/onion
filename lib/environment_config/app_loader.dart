import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../utils/constants/app_colors.dart';
import '../utils/dependency_locator.dart';
import '../utils/navigation/route_manager.dart';
import '../utils/services/app_state_service.dart';
import '../utils/themes/app_text_style.dart';
import 'environment_config.dart';

class AppLoader {
  void loadApp(String path) async {
    WidgetsFlutterBinding.ensureInitialized();
    await dotEnv.load(fileName: path);
    await GetStorage.init();
    AppStateService.isStorageInitialized = true;
    await _preInit();

    runApp(const MyApp());
  }
}

Future<void> _preInit() async {
  initDependencyLocator();

  Get.put(AppStateService(), permanent: true);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: AppColors.transparent,
  ));

  await getIt.allReady();
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late AppRouter appRouter;

  @override
  void initState() {
    final appStateService = Get.find<AppStateService>();
    appRouter = AppRouter(appStateService);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        final mediaQueryData = MediaQuery.of(context);
        // Respect system text scaling and accessibility settings
        final clampedScaler = mediaQueryData.textScaler.clamp(
          minScaleFactor: 0.85,
          maxScaleFactor: 1.35,
        );
        return MediaQuery(
          data: mediaQueryData.copyWith(textScaler: clampedScaler),
          child: child!,
        );
      },
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.surface,
        ),
        useMaterial3: true,
        fontFamily: AppTextStyle.fontFamily,
        textTheme: AppTextStyle.textTheme,
        scaffoldBackgroundColor: AppColors.background,
        splashColor: AppColors.transparent,
        highlightColor: AppColors.transparent,
        bottomNavigationBarTheme:
            const BottomNavigationBarThemeData(elevation: 8.0),
        bottomSheetTheme: const BottomSheetThemeData(
          surfaceTintColor: AppColors.whiteColor,
          backgroundColor: AppColors.whiteColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24.0),
            ),
          ),
        ),
      ),
      routerDelegate: appRouter.router.routerDelegate,
      routeInformationParser: appRouter.router.routeInformationParser,
      routeInformationProvider: appRouter.router.routeInformationProvider,
    );
  }
}