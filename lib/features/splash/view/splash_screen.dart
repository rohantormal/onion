import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/services/app_state_service.dart';
import '../controller/splash_controller.dart';
import '../widget/splash_onion_logo_widget.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<SplashController>()) {
      Get.put(SplashController());
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: GetBuilder<SplashController>(
        builder: (controller) {
          if (controller.isInitialized) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final target = AppStateService.to().hasValidSession
                  ? AppRoutes.home
                  : AppRoutes.languageSelection;
              if (context.mounted) {
                try {
                  context.go(target);
                } catch (_) {
                  try {
                    LocalStorageKeyStrings.appNavKey.currentContext?.go(target);
                  } catch (_) {}
                }
              }
            });
          }

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (context.mounted) {
                try {
                  context.go(AppRoutes.languageSelection);
                } catch (_) {
                  LocalStorageKeyStrings.appNavKey.currentContext
                      ?.go(AppRoutes.languageSelection);
                }
              }
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
              // Ambient soft green gradient
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFE8F5E9),
                      Color(0xFFF1F8E9),
                      Color(0xFFFFFFFF),
                    ],
                  ),
                ),
              ),

              // Center Logo & App Branding
              const Center(
                child: SplashOnionLogoWidget(size: 110),
              ),

              // Bottom Decorative Farmer Onion Field Photo & Scan Indicator
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  child: SizedBox(
                    height: 180,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          AppImages.onionFieldBanner,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xFF2E7D32),
                                  Color(0xFF1B5E20),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Soft gradient overlay to blend into background
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.background.withValues(alpha: 0.95),
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.4),
                              ],
                            ),
                          ),
                        ),
                        // Scanner Target Indicator
                        Center(
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.whiteColor.withValues(alpha: 0.8),
                                width: 2,
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.crop_free_rounded,
                                color: AppColors.whiteColor,
                                size: 36,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      ),
    );
  }
}
