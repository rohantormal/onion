import 'package:flutter/material.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/services/app_state_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/history_controller.dart';

class HistoryItemTileWidget extends StatelessWidget {
  final HistoryScanModel item;
  final VoidCallback onTap;

  const HistoryItemTileWidget({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final lang = AppStateService.to().currentLanguage;
    final isHealthy = item.isHealthy;

    String localizedName = item.diseaseName;
    String localizedDate = item.date;
    if (lang == AppStrings.langMr) {
      if (item.diseaseName == "Healthy Crop") localizedName = "निरोगी पीक";
      if (item.diseaseName == "Purple Blotch") localizedName = "जांभळा करपा";
      if (item.diseaseName == "Downy Mildew") localizedName = "केवडा (डाऊनी मिल्ड्यू)";
      if (item.diseaseName == "Stemphylium Blight") localizedName = "स्टेमफिलियम करपा";
      localizedDate = localizedDate
          .replaceAll("Oct", "ऑक्टोबर")
          .replaceAll("28", "२८")
          .replaceAll("25", "२५")
          .replaceAll("20", "२०")
          .replaceAll("15", "१५")
          .replaceAll("2026", "२०२६");
    } else if (lang == AppStrings.langHi) {
      if (item.diseaseName == "Healthy Crop") localizedName = "स्वस्थ फसल";
      if (item.diseaseName == "Purple Blotch") localizedName = "बैंगनी धब्बा";
      if (item.diseaseName == "Downy Mildew") localizedName = "मृदु रोमिल आसिता";
      if (item.diseaseName == "Stemphylium Blight") localizedName = "स्टेमफिलियम झुलसा";
      localizedDate = localizedDate.replaceAll("Oct", "अक्टूबर");
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14.0),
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
            // Thumbnail / Photo
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                item.imagePath,
                width: 44,
                height: 44,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isHealthy ? AppColors.primaryContainer : AppColors.onionRedLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Icon(
                      isHealthy ? Icons.eco_rounded : Icons.bubble_chart_rounded,
                      color: isHealthy ? AppColors.primary : AppColors.onionRed,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Name & Date
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizedName,
                    style: AppTextStyle.cardTitle.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isHealthy ? AppColors.primary : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    localizedDate,
                    style: AppTextStyle.caption.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),

            // Chevron Arrow
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textTertiary,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
