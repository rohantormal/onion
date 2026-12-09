import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../scan/controller/scan_controller.dart';
import '../controller/home_controller.dart';
import 'responsive_section_header.dart';

class RecentScansCardWidget extends StatelessWidget {
  const RecentScansCardWidget({super.key});

  String _localizeDisease(String name, String lang) {
    final lower = name.toLowerCase();
    if (lang == AppStrings.langMr) {
      if (lower.contains('healthy')) return "निरोगी पीक";
      if (lower.contains('purple')) return "जांभळा करपा (Purple Blotch)";
      if (lower.contains('downy')) return "केवडा (Downy Mildew)";
      if (lower.contains('stemphylium')) return "स्टेमफिलियम करपा";
      if (lower.contains('botrytis')) return "बोट्रायटिस करपा";
    } else if (lang == AppStrings.langHi) {
      if (lower.contains('healthy')) return "स्वस्थ फसल";
      if (lower.contains('purple')) return "बैंगनी धब्बा (Purple Blotch)";
      if (lower.contains('downy')) return "डाउनी मिल्ड्यू";
      if (lower.contains('stemphylium')) return "स्टेमफिलियम झुलसा";
      if (lower.contains('botrytis')) return "बोट्राइटिस झुलसा";
    }
    return name;
  }

  String _assetForDisease(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('healthy')) return AppImages.onionFieldBanner;
    if (lower.contains('downy')) return AppImages.downyMildew;
    if (lower.contains('stemphylium')) return AppImages.stemphyliumBlight;
    if (lower.contains('botrytis')) return AppImages.basalRot;
    return AppImages.purpleBlotch;
  }

  String _formatShortDate(String iso) {
    final parsed = DateTime.tryParse(iso)?.toLocal();
    if (parsed == null) return iso;
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      id: 'recent_scans',
      builder: (controller) {
        final lang = controller.currentLanguage;
        final title = lang == AppStrings.langMr
            ? "अलीकडील तपासण्या"
            : lang == AppStrings.langHi
                ? "हाल ही में स्कैन"
                : "Recent Scans";

        final viewAll = lang == AppStrings.langMr
            ? "सर्व पहा >"
            : lang == AppStrings.langHi
                ? "सभी देखें >"
                : "View All >";

        final isSmall = context.isSmallScreen;
        final latest = controller.recentScans.isNotEmpty ? controller.recentScans.first : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ResponsiveSectionHeader(
              title: title,
              actionTitle: viewAll,
              onActionTap: () => context.go(AppRoutes.scanHistory),
            ),
            const SizedBox(height: 10),
            if (latest == null)
              InkWell(
                onTap: () => context.go(AppRoutes.scanCamera),
                borderRadius: BorderRadius.circular(context.responsiveCardRadius),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(isSmall ? 12.0 : 14.0),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(context.responsiveCardRadius),
                    border: Border.all(color: AppColors.containerBorder),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.camera_alt_rounded, color: AppColors.primary),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          lang == AppStrings.langMr
                              ? "अजून कोणतीही तपासणी नाही. नवीन कांद्याचे पान स्कॅन करा!"
                              : lang == AppStrings.langHi
                                  ? "अभी तक कोई स्कैन नहीं। नई पत्ती स्कैन करें!"
                                  : "No scans yet. Tap to scan your first onion leaf!",
                          style: AppTextStyle.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
                    ],
                  ),
                ),
              )
            else
              InkWell(
                onTap: () async {
                  final sc = Get.isRegistered<ScanController>()
                      ? Get.find<ScanController>()
                      : Get.put(ScanController());
                  await sc.loadExistingScanResult(latest.scanId);
                  if (context.mounted) {
                    context.go(AppRoutes.diseaseResult);
                  }
                },
                borderRadius: BorderRadius.circular(context.responsiveCardRadius),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(isSmall ? 10.0 : 12.0),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(context.responsiveCardRadius),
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
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          _assetForDisease(latest.diseaseName),
                          width: isSmall ? 48 : 54,
                          height: isSmall ? 48 : 54,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            width: 48,
                            height: 48,
                            color: AppColors.onionRedLight,
                            child: const Icon(Icons.eco_rounded, color: AppColors.onionRed),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _localizeDisease(latest.diseaseName, lang),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyle.cardTitle.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: isSmall ? 14 : 15,
                                color: latest.isHealthy
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              "${_formatShortDate(latest.createdAt)} · ${latest.confidencePercent}% ${lang == AppStrings.langMr ? 'खात्री' : 'Confidence'}",
                              style: AppTextStyle.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
