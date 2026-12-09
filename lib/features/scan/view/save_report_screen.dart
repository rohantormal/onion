import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/responsive/responsive_helper.dart';
import '../../../utils/services/app_state_service.dart';
import '../../../utils/themes/app_text_style.dart';

class SaveReportScreen extends StatelessWidget {
  const SaveReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = AppStateService.to().currentLanguage;
    final savedTitle = lang == AppStrings.langMr
        ? "अहवाल जतन केला!"
        : lang == AppStrings.langHi
            ? "रिपोर्ट सहेजी गई!"
            : "Report Saved!";

    final savedSubtitle = lang == AppStrings.langMr
        ? "तुमचा रोग निदान अहवाल डिजिटल फार्म नोंदवहीत सुरक्षित जतन करण्यात आला आहे."
        : lang == AppStrings.langHi
            ? "आपकी स्कैन रिपोर्ट डिजिटल फार्म लॉग में सफलतापूर्वक सहेजी गई है।"
            : "Your scan report has been saved successfully in your digital farm log.";

    final viewHistoryText = lang == AppStrings.langMr
        ? "इतिहास पहा"
        : lang == AppStrings.langHi
            ? "इतिहास देखें"
            : "View History";

    final backToHomeText = lang == AppStrings.langMr
        ? "मुख्य पृष्ठावर जा"
        : lang == AppStrings.langHi
            ? "होम पर लौटें"
            : "Back to Home";
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ResponsiveHelper.maxCardWidth(context, defaultMax: 440.0),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.responsiveHorizontalPadding,
                vertical: 24.0,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),

                  // Big Green Checkmark Circle
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.check_rounded,
                        color: AppColors.whiteColor,
                        size: 64,
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Report Saved Title
                  Text(
                    savedTitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyle.displayMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    savedSubtitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyle.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const Spacer(flex: 2),

                  // View History Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => context.go(AppRoutes.scanHistory),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        elevation: 2,
                      ),
                      child: Text(
                        viewHistoryText,
                        style: AppTextStyle.buttonLarge.copyWith(
                          color: AppColors.whiteColor,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Back to Home Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => context.go(AppRoutes.home),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.containerBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: Text(
                        backToHomeText,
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
      ),
    );
  }
}
