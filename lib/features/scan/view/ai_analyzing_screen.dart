import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/services/app_state_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/scan_controller.dart';

class AiAnalyzingScreen extends StatefulWidget {
  const AiAnalyzingScreen({super.key});

  @override
  State<AiAnalyzingScreen> createState() => _AiAnalyzingScreenState();
}

class _AiAnalyzingScreenState extends State<AiAnalyzingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _triggerAnalysis();
  }

  void _triggerAnalysis() async {
    final controller = Get.isRegistered<ScanController>()
        ? Get.find<ScanController>()
        : Get.put(ScanController());

    final ok = await controller.runAnalysis();
    if (!mounted) return;

    if (ok) {
      context.go(AppRoutes.diseaseResult);
    } else {
      final msg = controller.analysisError ?? 'Scan analysis failed.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: Colors.red.shade700,
        ),
      );
      context.go(AppRoutes.scanCamera);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.85),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Pulsing Leaf Ring
            AnimatedBuilder(
              animation: _animController,
              builder: (context, child) {
                final scale = 1.0 + (_animController.value * 0.12);
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withValues(alpha: 0.25),
                      border: Border.all(
                        color: AppColors.primaryLight,
                        width: 3.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryLight.withValues(alpha: 0.4),
                          blurRadius: 20 * scale,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.eco_rounded,
                        size: 48,
                        color: AppColors.whiteColor,
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 28),

            Builder(
              builder: (context) {
                final lang = AppStateService.to().currentLanguage;
                final title = lang == AppStrings.langMr
                    ? "पानाचे विश्लेषण सुरू आहे..."
                    : lang == AppStrings.langHi
                        ? "पत्तियों का विश्लेषण हो रहा है..."
                        : "Analyzing...";
                final subtitle = lang == AppStrings.langMr
                    ? "कृपया प्रतीक्षा करा, OnionCare AI रोगाचा शोध घेत आहे"
                    : lang == AppStrings.langHi
                        ? "कृपया प्रतीक्षा करें, OnionCare AI रोग पहचान रहा है"
                        : "Please wait while OnionCare AI detects disease";

                return Column(
                  children: [
                    Text(
                      title,
                      style: AppTextStyle.headlineLarge.copyWith(
                        color: AppColors.whiteColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.bodyMedium.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
