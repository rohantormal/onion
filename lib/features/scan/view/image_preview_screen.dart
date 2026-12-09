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

class ImagePreviewScreen extends StatelessWidget {
  const ImagePreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ScanController>()) {
      Get.put(ScanController());
    }

    final lang = AppStateService.to().currentLanguage;
    final screenTitle = lang == AppStrings.langMr
        ? "निवडलेला फोटो"
        : lang == AppStrings.langHi
            ? "चुनी गई तस्वीर"
            : "Selected Image";

    final analyzeText = lang == AppStrings.langMr
        ? "पानाचे विश्लेषण करा"
        : lang == AppStrings.langHi
            ? "पत्ती का विश्लेषण करें"
            : "Analyze Leaf";

    final retakeText = lang == AppStrings.langMr
        ? "पुन्हा काढा"
        : lang == AppStrings.langHi
            ? "फिर से लें"
            : "Retake";

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => context.go(AppRoutes.scanCamera),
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
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: ResponsiveHelper.maxCardWidth(context, defaultMax: 480.0),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.responsiveHorizontalPadding,
                    vertical: 20.0,
                  ),
                  child: Column(
                    children: [
                      // Preview Leaf Container
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1B5E20),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.shadowColor,
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                controller.capturedImageBytes != null
                                    ? Image.memory(
                                        controller.capturedImageBytes!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => Image.asset(
                                          AppImages.purpleBlotch,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : Image.asset(
                                        AppImages.purpleBlotch,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => Container(
                                          decoration: const BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Color(0xFF388E3C),
                                                Color(0xFF1B5E20),
                                                Color(0xFF0D3310),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 140,
                                        height: 140,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.black26,
                                          border: Border.all(
                                            color: AppColors.onionRed,
                                            width: 3,
                                          ),
                                        ),
                                        child: const Center(
                                          child: Icon(
                                            Icons.filter_center_focus_rounded,
                                            size: 64,
                                            color: AppColors.onionRed,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: Colors.black87,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          controller.capturedImageBytes != null
                                              ? "कॅमेरा फोटो: ${controller.capturedImageName}"
                                              : "Onion Leaf Sample · Lesion In Focus",
                                          style: AppTextStyle.caption.copyWith(
                                            color: AppColors.whiteColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Analyze Leaf Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            context.go(AppRoutes.aiAnalyzing);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            elevation: 2,
                          ),
                          child: Text(
                            analyzeText,
                            style: AppTextStyle.buttonLarge.copyWith(
                              color: AppColors.whiteColor,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Retake Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () => context.go(AppRoutes.scanCamera),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.containerBorder),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: Text(
                            retakeText,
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
            );
          },
        ),
      ),
    );
  }
}
