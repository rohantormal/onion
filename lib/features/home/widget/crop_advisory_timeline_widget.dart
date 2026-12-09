import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/home_controller.dart';
import 'responsive_section_header.dart';
import 'package:go_router/go_router.dart';

class CropAdvisoryTimelineWidget extends StatelessWidget {
  const CropAdvisoryTimelineWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      id: 'crop_timeline',
      builder: (controller) {
        final lang = controller.currentLanguage;
        final sectionTitle = lang == AppStrings.langMr
            ? AppStrings.cropTimelineMr
            : lang == AppStrings.langHi
                ? AppStrings.cropTimelineHi
                : AppStrings.cropTimelineEn;

        final isSmall = context.isSmallScreen;

        final stages = [
          _StageItem(
            nameEn: "Nursery",
            nameMr: "रोपवाटिका",
            nameHi: "नर्सरी",
            days: "0-30 D",
          ),
          _StageItem(
            nameEn: "Vegetative",
            nameMr: "शाकीय वाढ",
            nameHi: "वानस्पतिक",
            days: "30-60 D",
          ),
          _StageItem(
            nameEn: "Bulb Formation",
            nameMr: "कांदा पोसणे",
            nameHi: "कंद विकास",
            days: "60-90 D",
          ),
          _StageItem(
            nameEn: "Harvesting",
            nameMr: "काढणी",
            nameHi: "कटाई",
            days: "90-120 D",
          ),
        ];

        final scheduleActionTitle = lang == AppStrings.langMr
            ? "संपूर्ण वेळापत्रक"
            : lang == AppStrings.langHi
                ? "पूरा शेड्यूल"
                : "Full Schedule";

        final todayAdvisoryTitle = lang == AppStrings.langMr
            ? "आजचा पीक सल्ला: खत व पाणी व्यवस्थापन"
            : lang == AppStrings.langHi
                ? "आज की फसल सलाह: उर्वरक और जल प्रबंधन"
                : "Today's Crop Advisory: Irrigation & Nutrients";

        final irrigationTitle = lang == AppStrings.langMr
            ? "पाणी व्यवस्थापन:"
            : lang == AppStrings.langHi
                ? "सिंचाई प्रबंधन:"
                : "Irrigation:";

        final irrigationDesc = lang == AppStrings.langMr
            ? "सध्या जमिनीतील ओलावा तपासून ६-८ दिवसांच्या अंतराने पाणी द्या."
            : lang == AppStrings.langHi
                ? "मिट्टी में नमी की जांच करें; 6-8 दिनों के अंतराल पर सिंचाई करें।"
                : "Check soil moisture; maintain 6-8 days irrigation interval.";

        final fertilizerTitle = lang == AppStrings.langMr
            ? "खताची मात्रा:"
            : lang == AppStrings.langHi
                ? "उर्वरक मात्रा:"
                : "Fertilizer:";

        final fertilizerDesc = lang == AppStrings.langMr
            ? "१९:१९:१९ विद्राव्य खत ५ ग्रॅम/लिटर किंवा अमोनियम सल्फेट द्या."
            : lang == AppStrings.langHi
                ? "19:19:19 घुलनशील उर्वरक 5 ग्राम/लीटर पानी में दें।"
                : "Apply 19:19:19 soluble fertilizer @ 5g/L water.";

        final currentStage = controller.selectedCropStage;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ResponsiveSectionHeader(
              title: sectionTitle,
              actionTitle: scheduleActionTitle,
              onActionTap: () => context.go(AppRoutes.fertilizerGuide),
            ),
            const SizedBox(height: 10),

            // Horizontal Stage Chips
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: stages.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final isSelected = currentStage == index;
                  final stage = stages[index];
                  final label = lang == AppStrings.langMr
                      ? stage.nameMr
                      : lang == AppStrings.langHi
                          ? stage.nameHi
                          : stage.nameEn;

                  return InkWell(
                    onTap: () => controller.selectCropStage(index),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 6.0,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.containerBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? AppColors.whiteColor
                                  : AppColors.primaryLight,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "$label (${stage.days})",
                            style: AppTextStyle.caption.copyWith(
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColors.whiteColor
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            InkWell(
              onTap: () => context.go(AppRoutes.healthyCropTips),
              borderRadius: BorderRadius.circular(context.responsiveCardRadius),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(isSmall ? 12.0 : 16.0),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(context.responsiveCardRadius),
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
                    Row(
                      children: [
                        const Icon(
                          Icons.tips_and_updates_outlined,
                          size: 20,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            todayAdvisoryTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.cardTitle.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary, size: 20),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _buildTipRow(
                      icon: Icons.water_drop_rounded,
                      title: irrigationTitle,
                      desc: irrigationDesc,
                    ),
                    const SizedBox(height: 8),
                    _buildTipRow(
                      icon: Icons.science_outlined,
                      title: fertilizerTitle,
                      desc: fertilizerDesc,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTipRow({
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: AppTextStyle.bodySmall.copyWith(
                color: AppColors.textSecondary,
                height: 1.35,
              ),
              children: [
                TextSpan(
                  text: "$title ",
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: desc),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StageItem {
  final String nameEn;
  final String nameMr;
  final String nameHi;
  final String days;

  const _StageItem({
    required this.nameEn,
    required this.nameMr,
    required this.nameHi,
    required this.days,
  });
}
