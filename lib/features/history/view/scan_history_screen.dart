import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/responsive/responsive_helper.dart';
import '../../../utils/services/app_state_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/onion_bottom_nav_bar.dart';
import '../controller/history_controller.dart';
import '../../scan/controller/scan_controller.dart';
import '../widget/empty_history_widget.dart';
import '../widget/history_item_tile_widget.dart';

class ScanHistoryScreen extends StatelessWidget {
  const ScanHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<HistoryController>()) {
      Get.put(HistoryController());
    }

    final lang = AppStateService.to().currentLanguage;
    final screenTitle = lang == AppStrings.langMr
        ? "तपासणी इतिहास"
        : lang == AppStrings.langHi
            ? "स्कैन इतिहास"
            : "Scan History";

    final showSampleText = lang == AppStrings.langMr
        ? "नमुना दाखवा"
        : lang == AppStrings.langHi
            ? "नमूना दिखाएं"
            : "Show Sample";

    final clearText = lang == AppStrings.langMr
        ? "साफ करा"
        : lang == AppStrings.langHi
            ? "साफ करें"
            : "Clear";

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => context.go(AppRoutes.home),
        ),
        title: Text(
          screenTitle,
          style: AppTextStyle.appBarTitle,
        ),
        centerTitle: true,
        actions: [
          GetBuilder<HistoryController>(
            builder: (controller) {
              return TextButton(
                onPressed: () {
                  if (controller.historyItems.isEmpty) {
                    controller.restoreSampleHistory();
                  } else {
                    controller.clearHistory();
                  }
                },
                child: Text(
                  controller.historyItems.isEmpty ? showSampleText : clearText,
                  style: AppTextStyle.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: GetBuilder<HistoryController>(
          builder: (controller) {
            if (controller.historyItems.isEmpty) {
              return const EmptyHistoryWidget();
            }

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: ResponsiveHelper.maxCardWidth(context, defaultMax: 600.0),
                ),
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: context.responsiveHorizontalPadding,
                    vertical: 16.0,
                  ),
                  itemCount: controller.historyItems.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = controller.historyItems[index];
                    return HistoryItemTileWidget(
                      item: item,
                      onTap: () async {
                        final sc = Get.isRegistered<ScanController>()
                            ? Get.find<ScanController>()
                            : Get.put(ScanController());
                        final loaded = await sc.loadExistingScanResult(item.id);
                        if (!context.mounted) return;
                        if (loaded) {
                          context.go(AppRoutes.diseaseResult);
                        } else {
                          context.go(AppRoutes.diseaseDetail);
                        }
                      },
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const OnionBottomNavBar(currentIndex: 2),
    );
  }
}
