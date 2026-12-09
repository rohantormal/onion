import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/home_controller.dart';

class LanguageSelectorSheetWidget extends StatelessWidget {
  const LanguageSelectorSheetWidget({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (context) => const LanguageSelectorSheetWidget(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.responsiveHorizontalPadding,
          vertical: 20.0,
        ),
        child: GetBuilder<HomeController>(
          builder: (controller) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.dividerColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  AppStrings.selectLanguage,
                  style: AppTextStyle.headlineMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                _buildLanguageOption(
                  context: context,
                  code: AppStrings.langMr,
                  title: "मराठी (Marathi)",
                  subtitle: "कांदा पीक सल्ला व अचूक रोग निदान",
                  isSelected: controller.currentLanguage == AppStrings.langMr,
                  onTap: () {
                    controller.changeLanguage(AppStrings.langMr);
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 10),
                _buildLanguageOption(
                  context: context,
                  code: AppStrings.langHi,
                  title: "हिंदी (Hindi)",
                  subtitle: "प्याज फसल सलाह व सटीक रोग पहचान",
                  isSelected: controller.currentLanguage == AppStrings.langHi,
                  onTap: () {
                    controller.changeLanguage(AppStrings.langHi);
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 10),
                _buildLanguageOption(
                  context: context,
                  code: AppStrings.langEn,
                  title: "English",
                  subtitle: "Onion Crop Advisory & AI Disease Diagnosis",
                  isSelected: controller.currentLanguage == AppStrings.langEn,
                  onTap: () {
                    controller.changeLanguage(AppStrings.langEn);
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 12),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildLanguageOption({
    required BuildContext context,
    required String code,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryContainer : AppColors.surface,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.containerBorder,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? AppColors.primary
                    : AppColors.textFieldGrey,
              ),
              child: Center(
                child: Text(
                  code.toUpperCase(),
                  style: AppTextStyle.badge.copyWith(
                    color: isSelected
                        ? AppColors.whiteColor
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyle.cardTitle.copyWith(
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyle.secondaryText.copyWith(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}
