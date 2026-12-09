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
import '../../scan/controller/scan_controller.dart';
import '../controller/disease_controller.dart';

class DiseaseDetailScreen extends StatelessWidget {
  const DiseaseDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<DiseaseController>()) {
      Get.put(DiseaseController());
    }

    final lang = AppStateService.to().currentLanguage;
    final screenTitle = lang == AppStrings.langMr
        ? "रोग सविस्तर माहिती"
        : lang == AppStrings.langHi
            ? "रोग विस्तृत जानकारी"
            : "Disease Detail";

    final symptomsTitle = lang == AppStrings.langMr
        ? "रोगाची लक्षणे"
        : lang == AppStrings.langHi
            ? "रोग के लक्षण"
            : "Symptoms";

    final preventionTitle = lang == AppStrings.langMr
        ? "प्रतिबंधक उपाय"
        : lang == AppStrings.langHi
            ? "रोकथाम और उपाय"
            : "Prevention";

    final treatmentTitle = lang == AppStrings.langMr
        ? "रासायनिक फवारणी उपचार"
        : lang == AppStrings.langHi
            ? "रासायनिक छिड़काव उपचार"
            : "Chemical Treatment";

    final viewSprayBtn = lang == AppStrings.langMr
        ? "फवारणी शिफारस पहा"
        : lang == AppStrings.langHi
            ? "छिड़काव सिफारिश देखें"
            : "View Spray Recommendation";

    final isSmall = context.isSmallScreen;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => context.go(AppRoutes.diseaseLibrary),
        ),
        title: Text(
          screenTitle,
          style: AppTextStyle.appBarTitle,
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: GetBuilder<DiseaseController>(
          builder: (controller) {
            final disease = controller.selectedDisease;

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
                        // Disease Image / Visual Banner
                        Container(
                          width: double.infinity,
                          height: isSmall ? 190 : 230,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.shadowColor,
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  disease.imagePath,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFF6A1B9A),
                                          Color(0xFF880E4F),
                                          Color(0xFF2E7D32),
                                        ],
                                      ),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        Icons.bubble_chart_rounded,
                                        size: 64,
                                        color: Colors.white.withValues(alpha: 0.85),
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 12,
                                  left: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.6),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 14),
                                        const SizedBox(width: 6),
                                        Text(
                                          lang == AppStrings.langMr
                                              ? "कांदा पीक संदर्भ"
                                              : lang == AppStrings.langHi
                                                  ? "प्याज फसल संदर्भ"
                                                  : "Botanical Agronomy Reference",
                                          style: AppTextStyle.caption.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Title & Scientific Name Row with proper Flex
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    disease.getName(lang),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyle.headlineLarge.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                      fontSize: isSmall ? 18 : 22,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    lang == AppStrings.langMr
                                        ? "${disease.nameEn} (${disease.scientificName})"
                                        : lang == AppStrings.langHi
                                            ? "${disease.nameEn} (${disease.scientificName})"
                                            : "${disease.nameMr} (${disease.scientificName})",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyle.caption.copyWith(
                                      fontStyle: FontStyle.italic,
                                      color: AppColors.textSecondary,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.onionRedLight,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                disease.getSeverity(lang),
                                style: AppTextStyle.caption.copyWith(
                                  color: AppColors.onionRed,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // Symptoms Card
                        _buildSectionCard(
                          title: symptomsTitle,
                          icon: Icons.search_rounded,
                          items: disease.getSymptoms(lang),
                        ),

                        const SizedBox(height: 14),

                        // Prevention Card
                        _buildSectionCard(
                          title: preventionTitle,
                          icon: Icons.shield_outlined,
                          items: disease.getPrevention(lang),
                        ),

                        const SizedBox(height: 14),

                        // Chemical Treatment
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.medication_liquid_outlined,
                                    color: AppColors.primary,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      treatmentTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyle.cardTitle.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                disease.getTreatment(lang),
                                style: AppTextStyle.bodySmall.copyWith(
                                  color: AppColors.textPrimary,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Action Buttons: Spray Recommendation CTA
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () {
                              final sc = Get.isRegistered<ScanController>()
                                  ? Get.find<ScanController>()
                                  : Get.put(ScanController());
                              sc.detectedDisease = disease.nameEn;
                              sc.diseaseNameMr = disease.nameMr;
                              sc.scientificName = disease.scientificName;
                              if (controller.selectedSprays.isNotEmpty) {
                                final top = controller.selectedSprays.first;
                                sc.recommendedFungicide =
                                    top['product_name']?.toString() ?? disease.nameEn;
                                sc.recommendedDose =
                                    '${top['dosage'] ?? ''} ${top['dosage_unit'] ?? ''}'.trim();
                                sc.recommendedTiming =
                                    top['application_timing']?.toString() ?? '';
                                sc.recommendedPrecautions =
                                    top['precautions']?.toString() ?? '';
                              } else {
                                sc.recommendedFungicide = disease.getTreatment(lang);
                                sc.recommendedDose = "As per verified label directions";
                                sc.recommendedTiming = "Evening hours (4:00 PM - 6:00 PM)";
                                sc.recommendedPrecautions =
                                    "Wear protective gloves and mask during application.";
                              }
                              sc.update();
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
                              viewSprayBtn,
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
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<String> items,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.containerBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.textPrimary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.cardTitle.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("• ", style: TextStyle(fontWeight: FontWeight.bold)),
                  Expanded(
                    child: Text(
                      item,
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
    );
  }
}
