import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/home_controller.dart';
import 'package:go_router/go_router.dart';

class DiseaseScannerCardWidget extends StatelessWidget {
  const DiseaseScannerCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      id: 'disease_scanner',
      builder: (controller) {
        final lang = controller.currentLanguage;
        final title = lang == AppStrings.langMr
            ? AppStrings.scanCardTitleMr
            : lang == AppStrings.langHi
                ? AppStrings.scanCardTitleHi
                : AppStrings.scanCardTitleEn;

        final subtitle = lang == AppStrings.langMr
            ? AppStrings.scanCardSubtitleMr
            : lang == AppStrings.langHi
                ? AppStrings.scanCardSubtitleHi
                : AppStrings.scanCardSubtitleEn;

        final btnText = lang == AppStrings.langMr
            ? AppStrings.scanNowBtnMr
            : lang == AppStrings.langHi
                ? AppStrings.scanNowBtnHi
                : AppStrings.scanNowBtnEn;

        final aiDoctorBadge = lang == AppStrings.langMr
            ? "एआय पीक डॉक्टर"
            : lang == AppStrings.langHi
                ? "एआई फसल डॉक्टर"
                : "AI CROP DOCTOR";

        final uploadText = lang == AppStrings.langMr
            ? "फोटो अपलोड"
            : lang == AppStrings.langHi
                ? "फोटो अपलोड"
                : "Upload Photo";

        final remedyText = lang == AppStrings.langMr
            ? "उपाय: डायफेनोकोनाझोल २.५ ग्रॅम/लिटर फवारा. (तपशील पहा)"
            : lang == AppStrings.langHi
                ? "उपाय: डिफेनोकोनाज़ोल 2.5 ग्राम/लीटर छिड़कें। (विवरण देखें)"
                : "Remedy: Spray Difenoconazole 2.5g/L. (Tap for details)";

        final isSmall = context.isSmallScreen;

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1B5E20),
                Color(0xFF2E7D32),
                Color(0xFF388E3C),
              ],
            ),
            borderRadius: BorderRadius.circular(context.responsiveCardRadius + 4),
            boxShadow: const [
              BoxShadow(
                color: Color(0x221B5E20),
                blurRadius: 16.0,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(isSmall ? 12.0 : 18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top Tag & AI Doctor badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10.0,
                        vertical: 4.0,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.whiteColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            size: 14,
                            color: Colors.amberAccent,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            aiDoctorBadge,
                            style: AppTextStyle.badge.copyWith(
                              letterSpacing: 0.8,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (controller.detectedDiseaseResult != null)
                      GestureDetector(
                        onTap: controller.resetScan,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.whiteColor.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.refresh_rounded,
                            color: AppColors.whiteColor,
                            size: 16,
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 12),

                // Title, Subtitle and Camera Icon
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: AppTextStyle.headlineMedium.copyWith(
                              color: AppColors.whiteColor,
                              fontSize: isSmall ? 16.0 : 19.0,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            subtitle,
                            style: AppTextStyle.bodySmall.copyWith(
                              color: AppColors.whiteColor.withValues(alpha: 0.88),
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: () => context.go(AppRoutes.scanCamera),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: isSmall ? 48 : 60,
                        height: isSmall ? 48 : 60,
                        decoration: BoxDecoration(
                          color: AppColors.whiteColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.whiteColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.camera_alt_outlined,
                            color: AppColors.whiteColor,
                            size: isSmall ? 24 : 28,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Diagnosis Analysis Feedback
                if (controller.isAnalyzingLeaf) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.whiteColor.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.0,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.whiteColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            lang == AppStrings.langMr
                                ? "कांदा पानाचे विश्लेषण सुरू आहे..."
                                : lang == AppStrings.langHi
                                    ? "पत्तियों का विश्लेषण हो रहा है..."
                                    : "Analyzing onion leaf symptoms...",
                            style: AppTextStyle.caption.copyWith(
                              color: AppColors.whiteColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (controller.detectedDiseaseResult != null) ...[
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () => context.go(AppRoutes.diseaseResult),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.whiteColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.error,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  controller.detectedDiseaseResult!,
                                  style: AppTextStyle.cardTitle.copyWith(
                                    color: AppColors.textPrimary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  remedyText,
                                  style: AppTextStyle.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 14),

                // Responsive Action Buttons (Flexibly wraps without RenderFlex overflow)
                LayoutBuilder(
                  builder: (context, constraints) {
                    final shouldStack = constraints.maxWidth < 280;

                    if (shouldStack) {
                      return Column(
                        children: [
                          _buildPrimaryScanButton(context, controller, btnText),
                          const SizedBox(height: 8),
                          _buildSecondaryUploadButton(context, controller, uploadText),
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: _buildPrimaryScanButton(context, controller, btnText),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: _buildSecondaryUploadButton(context, controller, uploadText),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPrimaryScanButton(BuildContext context, HomeController controller, String btnText) {
    return SizedBox(
      height: 42,
      child: ElevatedButton(
        onPressed: () => context.go(AppRoutes.scanCamera),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.whiteColor,
          foregroundColor: AppColors.primary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.document_scanner_outlined,
              size: 16,
              color: AppColors.primary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                btnText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.buttonMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecondaryUploadButton(BuildContext context, HomeController controller, String uploadText) {
    return SizedBox(
      height: 42,
      child: OutlinedButton(
        onPressed: () => context.go(AppRoutes.imagePreview),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(
            color: AppColors.whiteColor,
            width: 1.2,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.upload_file_outlined,
              size: 15,
              color: AppColors.whiteColor,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                uploadText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.buttonSmall.copyWith(
                  color: AppColors.whiteColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 11.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
