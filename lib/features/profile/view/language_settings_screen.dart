import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/responsive/responsive_helper.dart';
import '../../../utils/services/app_state_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../language/widget/language_card_widget.dart';
import '../controller/profile_controller.dart';

class LanguageSettingsScreen extends StatelessWidget {
  const LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ProfileController>()) {
      Get.put(ProfileController());
    }

    final lang = AppStateService.to().currentLanguage;
    final screenTitle = lang == AppStrings.langMr
        ? "भाषा सेटिंग्ज"
        : lang == AppStrings.langHi
            ? "भाषा सेटिंग्स"
            : "Language Settings";

    final saveButtonText = lang == AppStrings.langMr
        ? "जतन करा"
        : lang == AppStrings.langHi
            ? "सहेजें"
            : "Save";

    final heading = lang == AppStrings.langMr
        ? "भाषा निवडा"
        : lang == AppStrings.langHi
            ? "भाषा चुनें"
            : "Choose Language";

    final subheading = lang == AppStrings.langMr
        ? "कांदा पीक तपासणी आणि बाजारभावांसाठी तुमची पसंतीची भाषा निवडा."
        : lang == AppStrings.langHi
            ? "फसल रोग पहचान और मंडी भाव के लिए अपनी पसंदीदा भाषा चुनें।"
            : "Select your preferred language for all crop diagnosis and market rates.";

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => context.go(AppRoutes.profile),
        ),
        title: Text(
          screenTitle,
          style: AppTextStyle.appBarTitle,
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: GetBuilder<ProfileController>(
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        heading,
                        style: AppTextStyle.headlineMedium.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subheading,
                        style: AppTextStyle.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),

                      const SizedBox(height: 24),

                      LanguageCardWidget(
                        title: "English",
                        code: AppStrings.langEn,
                        icon: Icons.language_rounded,
                        isSelected: controller.selectedLanguage == AppStrings.langEn,
                        onTap: () => controller.updateLanguage(AppStrings.langEn),
                      ),

                      const SizedBox(height: 12),

                      LanguageCardWidget(
                        title: "मराठी",
                        code: AppStrings.langMr,
                        icon: Icons.translate_rounded,
                        isSelected: controller.selectedLanguage == AppStrings.langMr,
                        onTap: () => controller.updateLanguage(AppStrings.langMr),
                      ),

                      const SizedBox(height: 12),

                      LanguageCardWidget(
                        title: "हिंदी",
                        code: AppStrings.langHi,
                        icon: Icons.g_translate_rounded,
                        isSelected: controller.selectedLanguage == AppStrings.langHi,
                        onTap: () => controller.updateLanguage(AppStrings.langHi),
                      ),

                      const Spacer(),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () => context.go(AppRoutes.profile),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: Text(
                            saveButtonText,
                            style: AppTextStyle.buttonLarge.copyWith(
                              color: AppColors.whiteColor,
                            ),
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
