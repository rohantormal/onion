import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../profile/controller/profile_controller.dart';
import '../controller/home_controller.dart';
import 'language_selector_sheet_widget.dart';
import 'package:go_router/go_router.dart';

class HomeHeaderWidget extends StatelessWidget {
  const HomeHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      id: 'home_header',
      builder: (controller) {
        final lang = controller.currentLanguage;
        final greeting = lang == AppStrings.langMr
            ? AppStrings.welcomeFarmerMr
            : lang == AppStrings.langHi
                ? AppStrings.welcomeFarmerHi
                : AppStrings.welcomeFarmerEn;

        final profileCtrl = Get.isRegistered<ProfileController>()
            ? Get.find<ProfileController>()
            : null;

        final location = (profileCtrl != null && profileCtrl.farmLocation.isNotEmpty)
            ? profileCtrl.farmLocation
            : (lang == AppStrings.langMr
                ? AppStrings.defaultLocationMr
                : lang == AppStrings.langHi
                    ? AppStrings.defaultLocationHi
                    : AppStrings.defaultLocationEn);

        final isSmall = context.isSmallScreen;

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.responsiveHorizontalPadding,
            vertical: isSmall ? 8.0 : 12.0,
          ),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(
              bottom: BorderSide(color: AppColors.dividerColor, width: 0.8),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Farmer Avatar with online green status (reflects profile photo)
              InkWell(
                onTap: () => context.go(AppRoutes.profile),
                borderRadius: BorderRadius.circular(24),
                child: Builder(
                  builder: (context) {
                    final profileCtrl = Get.isRegistered<ProfileController>()
                        ? Get.find<ProfileController>()
                        : null;
                    final photoPath = profileCtrl?.profileImagePath;
                    final avatarPreset = profileCtrl?.currentAvatarPreset;

                    Widget avatarWidget;
                    if (photoPath != null) {
                      Widget img;
                      if (photoPath.startsWith('assets/')) {
                        img = Image.asset(
                          photoPath,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => CircleAvatar(
                            radius: isSmall ? 20 : 24,
                            backgroundColor: AppColors.primaryContainer,
                            child: Icon(
                              Icons.agriculture_rounded,
                              color: AppColors.primary,
                              size: isSmall ? 22 : 26,
                            ),
                          ),
                        );
                      } else if (kIsWeb) {
                        img = Image.network(
                          photoPath,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => CircleAvatar(
                            radius: isSmall ? 20 : 24,
                            backgroundColor: AppColors.primaryContainer,
                            child: Icon(
                              Icons.agriculture_rounded,
                              color: AppColors.primary,
                              size: isSmall ? 22 : 26,
                            ),
                          ),
                        );
                      } else {
                        img = Image.file(
                          File(photoPath),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => CircleAvatar(
                            radius: isSmall ? 20 : 24,
                            backgroundColor: AppColors.primaryContainer,
                            child: Icon(
                              Icons.agriculture_rounded,
                              color: AppColors.primary,
                              size: isSmall ? 22 : 26,
                            ),
                          ),
                        );
                      }

                      avatarWidget = Container(
                        width: isSmall ? 40 : 48,
                        height: isSmall ? 40 : 48,
                        decoration: const BoxDecoration(shape: BoxShape.circle),
                        child: ClipOval(child: img),
                      );
                    } else if (avatarPreset != null) {
                      avatarWidget = CircleAvatar(
                        radius: isSmall ? 20 : 24,
                        backgroundColor: avatarPreset.bgColor,
                        child: Icon(
                          avatarPreset.icon,
                          color: avatarPreset.color,
                          size: isSmall ? 22 : 26,
                        ),
                      );
                    } else {
                      avatarWidget = CircleAvatar(
                        radius: isSmall ? 20 : 24,
                        backgroundColor: AppColors.primaryContainer,
                        child: Icon(
                          Icons.agriculture_rounded,
                          color: AppColors.primary,
                          size: isSmall ? 22 : 26,
                        ),
                      );
                    }

                    return Stack(
                      children: [
                        avatarWidget,
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.whiteColor, width: 2),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),

              // Greeting & Location
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      greeting,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.caption.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppStrings.appName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.screenTitle.copyWith(
                        color: AppColors.primary,
                        fontSize: isSmall ? 17.0 : 19.0,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: AppColors.textTertiary,
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Language Switcher Chip
              InkWell(
                onTap: () => LanguageSelectorSheetWidget.show(context),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmall ? 8.0 : 10.0,
                    vertical: 6.0,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.translate_rounded,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        lang.toUpperCase(),
                        style: AppTextStyle.badge.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Notification Icon Container
              InkWell(
                onTap: () => context.go(AppRoutes.notifications),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: isSmall ? 36 : 40,
                  height: isSmall ? 36 : 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.textFieldGrey,
                    border: Border.all(color: AppColors.dividerColor),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.notifications_none_rounded,
                      size: 20,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
