import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../diseases/controller/disease_controller.dart';
import '../controller/home_controller.dart';
import 'responsive_section_header.dart';
import 'package:go_router/go_router.dart';

class PrevalentDiseaseCardWidget extends StatelessWidget {
  const PrevalentDiseaseCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      id: 'prevalent_diseases',
      builder: (controller) {
        final lang = controller.currentLanguage;
        final sectionTitle = lang == AppStrings.langMr
            ? AppStrings.prevalentDiseasesMr
            : lang == AppStrings.langHi
                ? AppStrings.prevalentDiseasesHi
                : AppStrings.prevalentDiseasesEn;

        final viewAllText = lang == AppStrings.langMr
            ? "सर्व रोग पहा"
            : lang == AppStrings.langHi
                ? "सभी रोग देखें"
                : "View All";

        final diseases = controller.prevalentDiseases;
        final isSmall = context.isSmallScreen;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ResponsiveSectionHeader(
              title: sectionTitle,
              actionTitle: viewAllText,
              onActionTap: () => context.go(AppRoutes.diseaseLibrary),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: isSmall ? 154 : 164,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: diseases.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final item = diseases[index];
                  final name = lang == AppStrings.langMr
                      ? item.nameMr
                      : lang == AppStrings.langHi
                          ? item.nameHi
                          : item.nameEn;

                  final remedy = lang == AppStrings.langMr
                      ? item.treatmentSummaryMr
                      : lang == AppStrings.langHi
                          ? item.treatmentSummaryHi
                          : item.treatmentSummaryEn;

                  final isHigh = item.severity == "High";

                  return InkWell(
                    onTap: () {
                      if (Get.isRegistered<DiseaseController>()) {
                        final diseaseController = Get.find<DiseaseController>();
                        final matching = diseaseController.allDiseases
                            .firstWhereOrNull((d) => d.id == item.id);
                        if (matching != null) {
                          diseaseController.selectDisease(matching);
                        }
                      }
                      context.go(AppRoutes.diseaseDetail);
                    },
                    borderRadius: BorderRadius.circular(context.responsiveCardRadius),
                    child: Container(
                      width: isSmall ? 240 : 270,
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(
                          context.responsiveCardRadius,
                        ),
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
                          // Top row with Icon, Name, and Severity Badge
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  item.imagePath,
                                  width: 42,
                                  height: 42,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: isHigh
                                          ? AppColors.onionRedLight
                                          : AppColors.secondaryLight,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        Icons.pest_control_rounded,
                                        color: isHigh
                                            ? AppColors.onionRed
                                            : AppColors.secondary,
                                        size: 22,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyle.cardTitle.copyWith(
                                        fontWeight: FontWeight.w700,
                                        fontSize: isSmall ? 13 : 14,
                                      ),
                                    ),
                                    Text(
                                      item.scientificName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyle.caption.copyWith(
                                        fontStyle: FontStyle.italic,
                                        fontSize: 10.5,
                                        color: AppColors.textTertiary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6.0,
                                  vertical: 2.5,
                                ),
                                decoration: BoxDecoration(
                                  color: isHigh
                                      ? AppColors.errorToastBgColor1.withValues(alpha: 0.12)
                                      : AppColors.warningToastBgColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6.0),
                                ),
                                child: Text(
                                  isHigh
                                      ? (lang == AppStrings.langMr
                                          ? "उच्च"
                                          : lang == AppStrings.langHi
                                              ? "गंभीर"
                                              : "High")
                                      : (lang == AppStrings.langMr
                                          ? "मध्यम"
                                          : lang == AppStrings.langHi
                                              ? "मध्यम"
                                              : "Medium"),
                                  style: AppTextStyle.caption.copyWith(
                                    color: isHigh
                                        ? AppColors.errorToastBgColor1
                                        : AppColors.warningToastBgColor,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const Spacer(),

                          // Remedy summary
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(8.0),
                            decoration: BoxDecoration(
                              color: AppColors.textFieldGrey,
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.medication_liquid_outlined,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    remedy,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyle.caption.copyWith(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
