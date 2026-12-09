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
import '../controller/scan_controller.dart';

class SprayRecommendationScreen extends StatelessWidget {
  const SprayRecommendationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ScanController>()) {
      Get.put(ScanController());
    }

    final lang = AppStateService.to().currentLanguage;
    final screenTitle = lang == AppStrings.langMr
        ? "औषध फवारणी शिफारस"
        : lang == AppStrings.langHi
            ? "छिड़काव सिफारिश"
            : "Spray Recommendation";

    final isSmall = context.isSmallScreen;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => context.go(AppRoutes.diseaseResult),
        ),
        title: Text(
          screenTitle,
          style: AppTextStyle.appBarTitle,
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: GetBuilder<ScanController>(
          builder: (controller) {
            return Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: ResponsiveHelper.maxCardWidth(context, defaultMax: 500.0),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.responsiveHorizontalPadding,
                      vertical: 20.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Verified Recommendation Header Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.verified_rounded,
                                  color: AppColors.whiteColor,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lang == AppStrings.langMr
                                          ? "प्रमाणित शिफारस"
                                          : lang == AppStrings.langHi
                                              ? "सत्यापित सिफारिश"
                                              : "Verified Recommendation",
                                      style: AppTextStyle.cardTitle.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: isSmall ? 14 : 15,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      lang == AppStrings.langMr
                                          ? "महात्मा फुले कृषी विद्यापीठ / ICAR-DOGR प्रमाणित"
                                          : lang == AppStrings.langHi
                                              ? "महात्मा फुले कृषि विश्वविद्यालय अनुमोदित"
                                              : "Approved by MPKV Rahuri / ICAR-DOGR",
                                      style: AppTextStyle.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Chemical Formulation Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.containerBorder),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.shadowColor,
                                blurRadius: 8,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang == AppStrings.langMr
                                    ? "बुरशीनाशक / कीटकनाशक"
                                    : lang == AppStrings.langHi
                                        ? "कवकनाशी / रसायन"
                                        : "Fungicide / Chemical",
                                style: AppTextStyle.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                controller.recommendedFungicide,
                                style: AppTextStyle.headlineMedium.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: isSmall ? 16 : 18,
                                ),
                              ),
                              const Divider(height: 24, color: AppColors.dividerColor),
                              Text(
                                lang == AppStrings.langMr
                                    ? "लेबलनुसार प्रमाण व पद्धत:"
                                    : lang == AppStrings.langHi
                                        ? "लेबल अनुसार मात्रा व विधि:"
                                        : "As per label:",
                                style: AppTextStyle.cardTitle.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildBullet(
                                lang == AppStrings.langMr
                                    ? "प्रमाण: ${controller.recommendedDose}"
                                    : lang == AppStrings.langHi
                                        ? "मात्रा: ${controller.recommendedDose}"
                                        : "Dose: ${controller.recommendedDose}",
                              ),
                              _buildBullet(
                                lang == AppStrings.langMr
                                    ? "वेळ: ${controller.recommendedTiming.isNotEmpty ? controller.recommendedTiming : 'संध्याकाळी ४ ते ६'}"
                                    : lang == AppStrings.langHi
                                        ? "समय: ${controller.recommendedTiming.isNotEmpty ? controller.recommendedTiming : 'शाम 4 से 6 बजे'}"
                                        : "Timing: ${controller.recommendedTiming.isNotEmpty ? controller.recommendedTiming : 'Evening hours (4:00 PM - 6:00 PM)'}",
                              ),
                              _buildBullet(
                                controller.recommendedPrecautions.isNotEmpty
                                    ? controller.recommendedPrecautions
                                    : (lang == AppStrings.langMr
                                        ? "स्टिकर: फवारणीत चिकट द्रव (Sticker) ०.५ मिली/लिटर मिसळा"
                                        : lang == AppStrings.langHi
                                            ? "स्टिकर: 0.5 मिली/लीटर चिपचिपा घोल (Sticker) मिलाएं"
                                            : "Adjuvant: Add wetting agent (sticker) 0.5 ml/L"),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Caution Box
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3E0),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFFCC80)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                color: Color(0xFFE65100),
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  lang == AppStrings.langMr
                                      ? "सुरक्षा सूचनांचे पालन करा. फवारणी करताना हातमोजे व मास्क वापरा."
                                      : lang == AppStrings.langHi
                                          ? "सुरक्षा निर्देशों का पालन करें। छिड़काव करते समय दस्ताने और मास्क पहनें।"
                                          : "Follow label instructions and safety measures. Wear gloves and mask while spraying.",
                                  style: AppTextStyle.bodySmall.copyWith(
                                    color: const Color(0xFFE65100),
                                    fontWeight: FontWeight.w500,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        // Primary Button: Save Report
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () {
                              controller.saveReport();
                              context.go(AppRoutes.saveReport);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              elevation: 2,
                            ),
                            child: Text(
                              lang == AppStrings.langMr
                                  ? "अहवाल जतन करा"
                                  : lang == AppStrings.langHi
                                      ? "रिपोर्ट सहेजें"
                                      : "Save Report",
                              style: AppTextStyle.buttonLarge.copyWith(
                                color: AppColors.whiteColor,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Secondary Button: Back
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () => context.go(AppRoutes.diseaseResult),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.containerBorder),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: Text(
                              "Back",
                              style: AppTextStyle.buttonMedium.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_rounded, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyle.bodySmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
