import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/responsive/responsive_helper.dart';
import '../../../utils/services/app_state_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/scan_controller.dart';

class DiseaseResultScreen extends StatelessWidget {
  const DiseaseResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ScanController>()) {
      Get.put(ScanController());
    }

    final lang = AppStateService.to().currentLanguage;
    final screenTitle = lang == AppStrings.langMr
        ? "रोग निदान निकाल"
        : lang == AppStrings.langHi
            ? "रोग परिणाम"
            : "Disease Result";

    final isSmall = context.isSmallScreen;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => context.go(AppRoutes.home),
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
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: ResponsiveHelper.maxCardWidth(context, defaultMax: 540.0),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.responsiveHorizontalPadding,
                      vertical: 16.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Leaf Image Sample Banner
                        Container(
                          width: double.infinity,
                          height: isSmall ? 190 : 220,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1B5E20),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.shadowColor,
                                blurRadius: 10,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                controller.capturedImageBytes != null
                                    ? Image.memory(
                                        controller.capturedImageBytes!,
                                        width: double.infinity,
                                        height: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => Image.asset(
                                          AppImages.purpleBlotch,
                                          width: double.infinity,
                                          height: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : Image.asset(
                                        AppImages.purpleBlotch,
                                        width: double.infinity,
                                        height: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => Container(
                                          decoration: const BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Color(0xFF2E7D32),
                                                Color(0xFF1B5E20),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                Container(
                                  width: 90,
                                  height: 90,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.onionRed.withValues(alpha: 0.25),
                                    border: Border.all(color: AppColors.onionRed, width: 2.5),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.crop_free_rounded,
                                      color: AppColors.onionRed,
                                      size: 48,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.black87,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      lang == AppStrings.langMr
                                          ? "तपासलेले पान · ${controller.confidencePercentage}% अचूकता"
                                          : lang == AppStrings.langHi
                                              ? "विश्लेषित पत्ता · ${controller.confidencePercentage}% सटीकता"
                                              : "Analyzed Leaf Region · ${controller.confidencePercentage}% AI Confidence",
                                      style: AppTextStyle.caption.copyWith(
                                        color: AppColors.whiteColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Disease Detection Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8E1),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFFFE082)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    controller.detectedDisease.toLowerCase().contains("healthy") || controller.diseaseNameMr.contains("निरोगी")
                                        ? Icons.check_circle_rounded
                                        : Icons.warning_amber_rounded,
                                    color: controller.detectedDisease.toLowerCase().contains("healthy") || controller.diseaseNameMr.contains("निरोगी")
                                        ? const Color(0xFF2E7D32)
                                        : const Color(0xFFE65100),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      lang == AppStrings.langMr
                                          ? (controller.diseaseNameMr.contains("निरोगी") ? controller.diseaseNameMr : "संभाव्य ${controller.diseaseNameMr}")
                                          : lang == AppStrings.langHi
                                              ? "संभावित ${controller.diseaseNameMr}"
                                              : "Possible ${controller.detectedDisease}",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyle.headlineMedium.copyWith(
                                        color: controller.detectedDisease.toLowerCase().contains("healthy") || controller.diseaseNameMr.contains("निरोगी")
                                            ? const Color(0xFF2E7D32)
                                            : const Color(0xFFE65100),
                                        fontWeight: FontWeight.w700,
                                        fontSize: isSmall ? 15 : 17,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFCDD2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  lang == AppStrings.langMr
                                      ? "अचूकता: ${controller.confidencePercentage}%"
                                      : lang == AppStrings.langHi
                                          ? "सटीकता: ${controller.confidencePercentage}%"
                                          : "Confidence: ${controller.confidencePercentage}%",
                                  style: AppTextStyle.caption.copyWith(
                                    color: AppColors.onionRed,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Symptoms Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.containerBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang == AppStrings.langMr
                                    ? "रोगाची लक्षणे"
                                    : lang == AppStrings.langHi
                                        ? "रोग के लक्षण"
                                        : "Symptoms",
                                style: AppTextStyle.cardTitle.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...(controller.symptoms.isNotEmpty
                                      ? controller.symptoms
                                      : (lang == AppStrings.langMr
                                          ? const [
                                              "पानांवर लहान, पाणीयुक्त जांभळट तपकिरी डाग पडणे",
                                              "पानांवर व फुलोऱ्यावर गोलाकार कडी (वलये) दिसणे",
                                              "पाने पिवळी पडून वेळेपूर्वीच खाली कोसळणे",
                                            ]
                                          : const [
                                              "Small, water-soaked lesions that turn purple-brown",
                                              "Concentric rings on leaves and flower stalks",
                                            ]))
                                  .map(
                                (symptom) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6.0),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text("• ", style: TextStyle(fontWeight: FontWeight.bold)),
                                      Expanded(
                                        child: Text(
                                          symptom,
                                          style: AppTextStyle.bodySmall.copyWith(
                                            color: AppColors.textPrimary,
                                            height: 1.35,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Disclaimer Box
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF9C4),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFFFF59D)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                size: 18,
                                color: Color(0xFFF57F17),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  lang == AppStrings.langMr
                                      ? "मोठ्या प्रमाणावर फवारणी करण्यापूर्वी कृषी तज्ज्ञांचा सल्ला घ्या."
                                      : lang == AppStrings.langHi
                                          ? "बड़े पैमाने पर छिड़काव से पहले कृषि विशेषज्ञ की सलाह लें।"
                                          : "Please confirm with expert advice before large-scale spraying.",
                                  style: AppTextStyle.caption.copyWith(
                                    color: const Color(0xFFE65100),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Action Buttons: Spray Recommendation & View Details
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () {
                              context.go(AppRoutes.sprayRecommendation);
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
                                  ? "औषध फवारणी शिफारस पहा"
                                  : lang == AppStrings.langHi
                                      ? "छिड़काव सिफारिश देखें"
                                      : "View Spray Recommendation",
                              style: AppTextStyle.buttonLarge.copyWith(
                                color: AppColors.whiteColor,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () {
                              context.go(AppRoutes.diseaseDetail);
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: Text(
                              lang == AppStrings.langMr
                                  ? "रोगाची सविस्तर माहिती"
                                  : lang == AppStrings.langHi
                                      ? "रोग विस्तृत जानकारी"
                                      : "Disease Details",
                              style: AppTextStyle.buttonMedium.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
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
}
