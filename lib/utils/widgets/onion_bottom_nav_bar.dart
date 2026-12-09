import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings/app_strings.dart';
import '../constants/app_strings/local_storage_key_strings.dart';
import '../navigation/app_routes.dart';
import '../services/app_state_service.dart';
import '../themes/app_text_style.dart';

class OnionBottomNavBar extends StatelessWidget {
  final int currentIndex;

  const OnionBottomNavBar({
    super.key,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AppStateService>(
      builder: (appState) {
        final lang = appState.currentLanguage;
        final items = [
          _NavItem(
            icon: Icons.home_rounded,
            label: lang == AppStrings.langMr
                ? "मुख्य"
                : lang == AppStrings.langHi
                    ? "होम"
                    : "Home",
            route: AppRoutes.home,
          ),
          _NavItem(
            icon: Icons.camera_alt_rounded,
            label: lang == AppStrings.langMr
                ? "स्कॅन"
                : lang == AppStrings.langHi
                    ? "स्कैन"
                    : "Scan",
            route: AppRoutes.scanCamera,
          ),
          _NavItem(
            icon: Icons.history_rounded,
            label: lang == AppStrings.langMr
                ? "इतिहास"
                : lang == AppStrings.langHi
                    ? "इतिहास"
                    : "History",
            route: AppRoutes.scanHistory,
          ),
          _NavItem(
            icon: Icons.grid_view_rounded,
            label: lang == AppStrings.langMr
                ? "रोग माहिती"
                : lang == AppStrings.langHi
                    ? "रोग"
                    : "Diseases",
            route: AppRoutes.diseaseLibrary,
          ),
          _NavItem(
            icon: Icons.person_rounded,
            label: lang == AppStrings.langMr
                ? "प्रोफाइल"
                : lang == AppStrings.langHi
                    ? "प्रोफ़ाइल"
                    : "Profile",
            route: AppRoutes.profile,
          ),
        ];

        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: const Border(
              top: BorderSide(color: AppColors.dividerColor, width: 1.0),
            ),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadowColor,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Row(
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  final isSelected = currentIndex == index;
                  final isScan = index == 1;

                  return Expanded(
                    child: InkWell(
                      onTap: () {
                        if (currentIndex != index) {
                          try {
                            context.go(item.route);
                          } catch (_) {
                            try {
                              LocalStorageKeyStrings.appNavKey.currentContext
                                  ?.go(item.route);
                            } catch (_) {}
                          }
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isScan)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 16,
                                  color: AppColors.whiteColor,
                                ),
                              )
                            else
                              Icon(
                                item.icon,
                                size: 20,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                            const SizedBox(height: 2),
                            Flexible(
                              child: Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: AppTextStyle.caption.copyWith(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  fontSize: 10.0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final String route;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
  });
}
