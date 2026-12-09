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
import '../controller/advisory_controller.dart';

class FertilizerGuideScreen extends StatelessWidget {
  const FertilizerGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AdvisoryController>()) {
      Get.put(AdvisoryController());
    }

    final lang = AppStateService.to().currentLanguage;
    final screenTitle = lang == AppStrings.langMr
        ? "खत व्यवस्थापन मार्गदर्शक"
        : lang == AppStrings.langHi
            ? "उर्वरक प्रबंधन गाइड"
            : "Fertilizer Guide";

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
        child: GetBuilder<AdvisoryController>(
          builder: (controller) {
            final fertilizers = controller.getStageFertilizers(controller.selectedStageIndex, lang);
            final currentStageName = controller.getCropStageName(controller.selectedStageIndex, lang);

            final stagePrefix = lang == AppStrings.langMr
                ? "वाढ अवस्था: "
                : lang == AppStrings.langHi
                    ? "वृद्धि अवस्था: "
                    : "For Growth Stage: ";

            final bannerDesc = lang == AppStrings.langMr
                ? "शिफारस: युरिया २५ किलो/एकर · डीएपी ५० किलो/एकर"
                : lang == AppStrings.langHi
                    ? "अनुशंसित: यूरिया 25 किग्रा/एकड़ · डीएपी 50 किग्रा/एकड़"
                    : "Recommended: Urea 25 kg/acre · DAP 50 kg/acre";

            final selectStageLabel = lang == AppStrings.langMr
                ? "पिकाची अवस्था निवडा:"
                : lang == AppStrings.langHi
                    ? "फसल की अवस्था चुनें:"
                    : "Select Crop Stage:";

            final dosagesLabel = lang == AppStrings.langMr
                ? "शिफारस केलेले खत प्रमाण:"
                : lang == AppStrings.langHi
                    ? "अनुशंसित उर्वरक मात्रा:"
                    : "Recommended Dosages:";

            final tipsButtonText = lang == AppStrings.langMr
                ? "निरोगी पिकासाठी टिप्स पहा"
                : lang == AppStrings.langHi
                    ? "स्वस्थ फसल के उपाय देखें"
                    : "View Healthy Crop Tips";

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
                        // Seedling Sprout Banner Graphic
                        Container(
                          width: double.infinity,
                          height: isSmall ? 170 : 200,
                          decoration: BoxDecoration(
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
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  AppImages.seedlingSprout,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    color: const Color(0xFF2E7D32),
                                  ),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        Colors.black.withValues(alpha: 0.65),
                                      ],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 14,
                                  left: 14,
                                  right: 14,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        "$stagePrefix$currentStageName",
                                        style: AppTextStyle.cardTitle.copyWith(
                                          color: AppColors.whiteColor,
                                          fontWeight: FontWeight.w700,
                                          fontSize: isSmall ? 15 : 17,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        bannerDesc,
                                        style: AppTextStyle.caption.copyWith(
                                          color: Colors.white.withValues(alpha: 0.9),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Growth Stage Selector
                        Text(
                          selectStageLabel,
                          style: AppTextStyle.caption.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),

                        SizedBox(
                          height: 38,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: controller.cropStages.length,
                            separatorBuilder: (context, index) => const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final isSelected = controller.selectedStageIndex == index;
                              return InkWell(
                                onTap: () => controller.selectStage(index),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.primary : AppColors.surface,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isSelected ? AppColors.primary : AppColors.containerBorder,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      controller.getCropStageName(index, lang),
                                      style: AppTextStyle.caption.copyWith(
                                        color: isSelected ? AppColors.whiteColor : AppColors.textPrimary,
                                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Recommended Fertilizers List
                        Text(
                          dosagesLabel,
                          style: AppTextStyle.cardTitle.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),

                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: fertilizers.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = fertilizers[index];
                            return Container(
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
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryContainer,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.science_outlined,
                                        color: AppColors.primary,
                                        size: 22,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item["name"]!,
                                          style: AppTextStyle.cardTitle.copyWith(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14.5,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item["timing"]!,
                                          style: AppTextStyle.caption.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: AppColors.textFieldGrey,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      item["dose"]!,
                                      style: AppTextStyle.caption.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 24),

                        // View Details Button / Healthy Crop Tips Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () {
                              context.go(AppRoutes.healthyCropTips);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              elevation: 2,
                            ),
                            child: Text(
                              tipsButtonText,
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
}
