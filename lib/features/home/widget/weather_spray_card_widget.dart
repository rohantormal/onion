import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/home_controller.dart';

class WeatherSprayCardWidget extends StatelessWidget {
  const WeatherSprayCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      id: 'weather_spray',
      builder: (controller) {
        final lang = controller.currentLanguage;
        final title = lang == AppStrings.langMr
            ? AppStrings.weatherAdvisoryMr
            : lang == AppStrings.langHi
                ? AppStrings.weatherAdvisoryHi
                : AppStrings.weatherAdvisoryEn;

        final weatherStatus = lang == AppStrings.langMr
            ? "२८°से / ढगाळ"
            : lang == AppStrings.langHi
                ? "28°C / बादल"
                : "28°C / Cloudy";

        final sprayBadge = lang == AppStrings.langMr
            ? "फवारणीसाठी अनुकूल वेळ (संध्याकाळी ४-६)"
            : lang == AppStrings.langHi
                ? "छिड़काव के लिए उपयुक्त (शाम 4-6 बजे)"
                : "Spray Favorable (4:00 PM - 6:00 PM)";

        final humidityLabel = lang == AppStrings.langMr
            ? "आर्द्रता"
            : lang == AppStrings.langHi
                ? "नमी"
                : "Humidity";

        final windLabel = lang == AppStrings.langMr
            ? "वारा"
            : lang == AppStrings.langHi
                ? "हवा"
                : "Wind";

        final rainLabel = lang == AppStrings.langMr
            ? "पाऊस शक्यता"
            : lang == AppStrings.langHi
                ? "बारिश"
                : "Rain";

        final isSmall = context.isSmallScreen;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(isSmall ? 12.0 : 16.0),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(context.responsiveCardRadius),
            border: Border.all(color: AppColors.containerBorder),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadowColor,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title and Weather Condition Icon
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.wb_sunny_rounded,
                          color: Color(0xFFFFA000),
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.cardTitle.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 3.0,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      weatherStatus,
                      style: AppTextStyle.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Weather Metrics Responsive Row
              Row(
                children: [
                  _buildMetric(
                    context: context,
                    icon: Icons.water_drop_outlined,
                    label: humidityLabel,
                    value: "78%",
                    color: Colors.blueAccent,
                  ),
                  _buildMetric(
                    context: context,
                    icon: Icons.air_rounded,
                    label: windLabel,
                    value: "11 km/h",
                    color: Colors.teal,
                  ),
                  _buildMetric(
                    context: context,
                    icon: Icons.cloud_outlined,
                    label: rainLabel,
                    value: "15%",
                    color: Colors.indigo,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Spray Advisory Status Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 8.0,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        sprayBadge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMetric({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3.0),
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 6.0),
        decoration: BoxDecoration(
          color: AppColors.textFieldGrey,
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.caption.copyWith(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
