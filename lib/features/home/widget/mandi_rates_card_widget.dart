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

class MandiRatesCardWidget extends StatelessWidget {
  const MandiRatesCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      id: 'mandi_rates',
      builder: (controller) {
        final lang = controller.currentLanguage;
        final sectionTitle = lang == AppStrings.langMr
            ? AppStrings.mandiRatesMr
            : lang == AppStrings.langHi
                ? AppStrings.mandiRatesHi
                : AppStrings.mandiRatesEn;

        final moreMandis = lang == AppStrings.langMr
            ? "इतर बाजार"
            : lang == AppStrings.langHi
                ? "अन्य मंडियां"
                : "More Mandis";

        final maxLabel = lang == AppStrings.langMr
            ? "कमाल"
            : lang == AppStrings.langHi
                ? "अधिकतम"
                : "Max";

        final minLabel = lang == AppStrings.langMr
            ? "किमान"
            : lang == AppStrings.langHi
                ? "न्यूनतम"
                : "Min";

        final unitLabel = lang == AppStrings.langMr
            ? "क्विं."
            : lang == AppStrings.langHi
                ? "क्विं."
                : "Qtl";

        final rates = controller.mandiRates;
        final isSmall = context.isSmallScreen;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ResponsiveSectionHeader(
              title: sectionTitle,
              actionTitle: moreMandis,
              onActionTap: () => context.go(AppRoutes.scanHistory),
            ),
            const SizedBox(height: 10),
            Container(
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
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                itemCount: rates.length,
                separatorBuilder: (context, index) => const Divider(
                  height: 1,
                  color: AppColors.dividerColor,
                  indent: 14,
                  endIndent: 14,
                ),
                itemBuilder: (context, index) {
                  final item = rates[index];
                  final name = lang == AppStrings.langMr
                      ? item.marketNameMr
                      : lang == AppStrings.langHi
                          ? item.marketNameHi
                          : item.marketNameEn;

                  final isPositive = item.changePercentage >= 0;

                  return InkWell(
                    onTap: () => context.go(AppRoutes.scanHistory),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isSmall ? 10.0 : 14.0,
                        vertical: 10.0,
                      ),
                      child: Row(
                        children: [
                          // Market Icon
                          Container(
                            width: isSmall ? 32 : 36,
                            height: isSmall ? 32 : 36,
                            decoration: BoxDecoration(
                              color: AppColors.secondaryLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.storefront_rounded,
                                size: 18,
                                color: AppColors.secondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),

                          // Market Name & Min-Max Range
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyle.cardTitle.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: isSmall ? 13 : 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "$maxLabel: ₹${item.maxPrice.toInt()} | $minLabel: ₹${item.minPrice.toInt()}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyle.caption.copyWith(
                                    color: AppColors.textTertiary,
                                    fontSize: isSmall ? 10 : 11,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Modal Price & Change Percentage
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "₹${item.modalPrice.toInt()}/$unitLabel",
                                style: AppTextStyle.cardTitle.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: isSmall ? 13 : 14.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isPositive
                                        ? Icons.arrow_drop_up_rounded
                                        : Icons.arrow_drop_down_rounded,
                                    size: 16,
                                    color: isPositive
                                        ? AppColors.success
                                        : AppColors.error,
                                  ),
                                  Text(
                                    "${isPositive ? '+' : ''}${item.changePercentage.toStringAsFixed(1)}%",
                                    style: AppTextStyle.caption.copyWith(
                                      color: isPositive
                                          ? AppColors.success
                                          : AppColors.error,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
