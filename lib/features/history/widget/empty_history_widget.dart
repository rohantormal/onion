import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/services/app_state_service.dart';
import '../../../utils/themes/app_text_style.dart';

class EmptyHistoryWidget extends StatelessWidget {
  const EmptyHistoryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = AppStateService.to().currentLanguage;
    final emptyTitle = lang == AppStrings.langMr
        ? "कोणताही इतिहास सापडला नाही"
        : lang == AppStrings.langHi
            ? "कोई इतिहास नहीं मिला"
            : "No History Found";

    final emptySubtitle = lang == AppStrings.langMr
        ? "अहवाल पाहण्यासाठी कांदा पाने स्कॅन करणे सुरू करा."
        : lang == AppStrings.langHi
            ? "अपनी रिपोर्ट देखने के लिए स्कैन शुरू करें।"
            : "Start scanning to see your reports here.";

    final scanBtnText = lang == AppStrings.langMr
        ? "स्कॅन सुरू करा"
        : lang == AppStrings.langHi
            ? "स्कैन शुरू करें"
            : "Scan Now";

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 36.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Document illustration
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Center(
                child: Icon(
                  Icons.receipt_long_outlined,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              emptyTitle,
              style: AppTextStyle.headlineMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              emptySubtitle,
              textAlign: TextAlign.center,
              style: AppTextStyle.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 46,
              child: ElevatedButton.icon(
                onPressed: () => context.go(AppRoutes.scanCamera),
                icon: const Icon(Icons.camera_alt_outlined, size: 18),
                label: Text(scanBtnText),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.whiteColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
