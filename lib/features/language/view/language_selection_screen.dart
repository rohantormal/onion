import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/responsive/responsive_helper.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/language_controller.dart';
import '../widget/language_card_widget.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<LanguageController>()) {
      Get.put(LanguageController());
    }

    final isSmall = context.isSmallScreen;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: GetBuilder<LanguageController>(
          builder: (controller) {
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: ResponsiveHelper.maxCardWidth(context, defaultMax: 480.0),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.responsiveHorizontalPadding,
                    vertical: 24.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Spacer(),

                      // Title & Subtitle
                      Text(
                        "Select Language",
                        textAlign: TextAlign.center,
                        style: AppTextStyle.displayMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontSize: isSmall ? 22.0 : 26.0,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Choose your preferred language / भाषा निवडा",
                        textAlign: TextAlign.center,
                        style: AppTextStyle.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),

                      const SizedBox(height: 36),

                      // Language 1: English
                      LanguageCardWidget(
                        title: "English",
                        code: AppStrings.langEn,
                        icon: Icons.language_rounded,
                        isSelected: controller.selectedLanguage == AppStrings.langEn,
                        onTap: () => controller.setLanguage(AppStrings.langEn),
                      ),

                      const SizedBox(height: 14),

                      // Language 2: मराठी (Marathi)
                      LanguageCardWidget(
                        title: "मराठी",
                        code: AppStrings.langMr,
                        icon: Icons.translate_rounded,
                        isSelected: controller.selectedLanguage == AppStrings.langMr,
                        onTap: () => controller.setLanguage(AppStrings.langMr),
                      ),

                      const SizedBox(height: 14),

                      // Language 3: हिंदी (Hindi)
                      LanguageCardWidget(
                        title: "हिंदी",
                        code: AppStrings.langHi,
                        icon: Icons.g_translate_rounded,
                        isSelected: controller.selectedLanguage == AppStrings.langHi,
                        onTap: () => controller.setLanguage(AppStrings.langHi),
                      ),

                      const Spacer(flex: 2),

                      // Continue Button
                      SizedBox(
                        width: double.infinity,
                        height: 52.0,
                        child: ElevatedButton(
                          onPressed: () {
                            controller.setLanguage(controller.selectedLanguage);
                            try {
                              context.go(AppRoutes.login);
                            } catch (_) {
                              try {
                                LocalStorageKeyStrings.appNavKey.currentContext
                                    ?.go(AppRoutes.login);
                              } catch (_) {}
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.whiteColor,
                            elevation: 2.0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28.0),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                controller.selectedLanguage == AppStrings.langMr
                                    ? "पुढे जा  ➔"
                                    : controller.selectedLanguage == AppStrings.langHi
                                        ? "आगे बढ़ें  ➔"
                                        : "Continue  ➔",
                                style: AppTextStyle.buttonLarge.copyWith(
                                  color: AppColors.whiteColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Direct Skip to Home option for ease of use
                      TextButton(
                        onPressed: () {
                          controller.setLanguage(controller.selectedLanguage);
                          try {
                            context.go(AppRoutes.home);
                          } catch (_) {
                            try {
                              LocalStorageKeyStrings.appNavKey.currentContext
                                  ?.go(AppRoutes.home);
                            } catch (_) {}
                          }
                        },
                        child: Text(
                          "Skip directly to Home / थेट मुख्य पृष्ठावर जा ➔",
                          style: AppTextStyle.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
