import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/responsive/responsive_helper.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/home_controller.dart';
import 'package:go_router/go_router.dart';

class QuickActionGridWidget extends StatelessWidget {
  const QuickActionGridWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      id: 'quick_actions',
      builder: (controller) {
        final lang = controller.currentLanguage;

        final actions = [
          _ActionData(
            id: 0,
            icon: Icons.qr_code_scanner_rounded,
            title: lang == AppStrings.langMr
                ? AppStrings.actionScanMr
                : lang == AppStrings.langHi
                    ? AppStrings.actionScanHi
                    : AppStrings.actionScanEn,
            subtitle: lang == AppStrings.langMr
                ? "फोटो काढा"
                : lang == AppStrings.langHi
                    ? "फोटो लें"
                    : "Leaf Scan",
            color: const Color(0xFF2E7D32),
            bgColor: const Color(0xFFE8F5E9),
          ),
          _ActionData(
            id: 1,
            icon: Icons.calendar_month_rounded,
            title: lang == AppStrings.langMr
                ? AppStrings.actionAdvisoryMr
                : lang == AppStrings.langHi
                    ? AppStrings.actionAdvisoryHi
                    : AppStrings.actionAdvisoryEn,
            subtitle: lang == AppStrings.langMr
                ? "वाढ अवस्था"
                : lang == AppStrings.langHi
                    ? "वृद्धि अवस्था"
                    : "Growth Stage",
            color: const Color(0xFF1565C0),
            bgColor: const Color(0xFFE3F2FD),
          ),
          _ActionData(
            id: 2,
            icon: Icons.trending_up_rounded,
            title: lang == AppStrings.langMr
                ? AppStrings.actionMandiMr
                : lang == AppStrings.langHi
                    ? AppStrings.actionMandiHi
                    : AppStrings.actionMandiEn,
            subtitle: lang == AppStrings.langMr
                ? "लासलगाव भाव"
                : lang == AppStrings.langHi
                    ? "लाइव भाव"
                    : "Live Rates",
            color: const Color(0xFFE65100),
            bgColor: const Color(0xFFFFF3E0),
          ),
          _ActionData(
            id: 3,
            icon: Icons.support_agent_rounded,
            title: lang == AppStrings.langMr
                ? AppStrings.actionExpertMr
                : lang == AppStrings.langHi
                    ? AppStrings.actionExpertHi
                    : AppStrings.actionExpertEn,
            subtitle: lang == AppStrings.langMr
                ? "डॉक्टर सल्ला"
                : lang == AppStrings.langHi
                    ? "कृषि डॉक्टर"
                    : "Krishi Doctor",
            color: const Color(0xFF6A1B9A),
            bgColor: const Color(0xFFF3E5F5),
          ),
        ];

        final columns = ResponsiveHelper.gridColumns(
          context,
          small: 2,
          medium: 2,
          large: 4,
        );

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: actions.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 10.0,
            mainAxisSpacing: 10.0,
            childAspectRatio: context.isSmallScreen ? 1.7 : 1.9,
          ),
          itemBuilder: (context, index) {
            final item = actions[index];
            final isSelected = controller.selectedCategoryIndex == index;

            return InkWell(
              onTap: () {
                controller.selectCategory(index);
                switch (index) {
                  case 0:
                    context.go(AppRoutes.scanCamera);
                    break;
                  case 1:
                    context.go(AppRoutes.fertilizerGuide);
                    break;
                  case 2:
                    context.go(AppRoutes.scanHistory);
                    break;
                  case 3:
                    context.go(AppRoutes.diseaseLibrary);
                    break;
                }
              },
              borderRadius: BorderRadius.circular(context.responsiveCardRadius),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                decoration: BoxDecoration(
                  color: isSelected ? item.bgColor : AppColors.surface,
                  borderRadius: BorderRadius.circular(context.responsiveCardRadius),
                  border: Border.all(
                    color: isSelected ? item.color : AppColors.containerBorder,
                    width: isSelected ? 1.5 : 1.0,
                  ),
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
                      width: context.isSmallScreen ? 34 : 40,
                      height: context.isSmallScreen ? 34 : 40,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.whiteColor : item.bgColor,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          item.icon,
                          size: context.isSmallScreen ? 18 : 22,
                          color: item.color,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.cardTitle.copyWith(
                              fontSize: context.isSmallScreen ? 12.5 : 13.5,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? item.color : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.caption.copyWith(
                              fontSize: 10.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ActionData {
  final int id;
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color bgColor;

  const _ActionData({
    required this.id,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.bgColor,
  });
}
