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
import '../controller/farm_controller.dart';

class MyFarmsScreen extends StatelessWidget {
  const MyFarmsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<FarmController>()
        ? Get.find<FarmController>()
        : Get.put(FarmController());
    final lang = AppStateService.to().currentLanguage;
    final title = lang == AppStrings.langMr
        ? "माझी शेती (Farms)"
        : lang == AppStrings.langHi
            ? "मेरे खेत (Farms)"
            : "My Onion Farms";

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => context.go(AppRoutes.profile),
        ),
        title: Text(title, style: AppTextStyle.appBarTitle),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            onPressed: controller.fetchFarms,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _showFarmDialog(context, controller, lang),
        icon: const Icon(Icons.add_rounded),
        label: Text(lang == AppStrings.langMr ? "नवीन शेत जोडा" : "Add Farm"),
      ),
      body: SafeArea(
        child: GetBuilder<FarmController>(
          builder: (ctrl) {
            if (ctrl.isLoading && ctrl.farms.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (ctrl.farms.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.landscape_rounded, size: 64, color: AppColors.primary),
                      const SizedBox(height: 12),
                      Text(
                        lang == AppStrings.langMr
                            ? "अजून कोणतेही शेत नोंदवलेले नाही."
                            : "No farms added yet.",
                        style: AppTextStyle.cardTitle,
                      ),
                    ],
                  ),
                ),
              );
            }
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: ResponsiveHelper.maxCardWidth(context, defaultMax: 600),
                ),
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.responsiveHorizontalPadding,
                    vertical: 16,
                  ),
                  itemCount: ctrl.farms.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final farm = ctrl.farms[index];
                    final isPrimary = AppStateService.to().primaryFarmId == farm.id;
                    final stats = ctrl.farmAnalytics[farm.id];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isPrimary ? AppColors.primary : AppColors.containerBorder,
                          width: isPrimary ? 1.5 : 1.0,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.agriculture_rounded, color: AppColors.primary),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  farm.farmName,
                                  style: AppTextStyle.cardTitle.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              if (isPrimary)
                                Chip(
                                  label: const Text("Active", style: TextStyle(fontSize: 11)),
                                  backgroundColor: AppColors.primaryContainer,
                                  side: BorderSide.none,
                                ),
                              PopupMenuButton<String>(
                                onSelected: (action) async {
                                  if (action == 'primary') {
                                    await AppStateService.to().setPrimaryFarmId(farm.id);
                                    ctrl.update();
                                  } else if (action == 'stats') {
                                    await ctrl.fetchFarmAnalytics(farm.id);
                                  } else if (action == 'edit') {
                                    if (context.mounted) {
                                      _showFarmDialog(context, ctrl, lang, existing: farm);
                                    }
                                  } else if (action == 'delete') {
                                    await ctrl.deleteFarm(farm.id);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(value: 'primary', child: Text("Set as Active Plot")),
                                  PopupMenuItem(value: 'stats', child: Text("Load Analytics")),
                                  PopupMenuItem(value: 'edit', child: Text("Edit Farm")),
                                  PopupMenuItem(value: 'delete', child: Text("Delete Farm")),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "${farm.location} · ${farm.area} ${farm.areaUnit}",
                            style: AppTextStyle.bodySmall.copyWith(color: AppColors.textSecondary),
                          ),
                          if (farm.soilType != null || farm.irrigationType != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              [
                                if (farm.soilType != null) "Soil: ${farm.soilType}",
                                if (farm.irrigationType != null) "Irrigation: ${farm.irrigationType}",
                              ].join(" · "),
                              style: AppTextStyle.caption.copyWith(color: AppColors.textTertiary),
                            ),
                          ],
                          if (stats != null) ...[
                            const Divider(height: 16),
                            Text(
                              "Scans: ${stats['total_scans'] ?? 0} | Healthy: ${stats['healthy_scans'] ?? 0} | Diseased: ${stats['diseased_scans'] ?? 0}",
                              style: AppTextStyle.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showFarmDialog(
    BuildContext context,
    FarmController controller,
    String lang, {
    FarmItemModel? existing,
  }) {
    final nameCtrl = TextEditingController(text: existing?.farmName ?? '');
    final locCtrl = TextEditingController(text: existing?.location ?? '');
    final areaCtrl = TextEditingController(text: existing?.area.toString() ?? '2.0');
    final soilCtrl = TextEditingController(text: existing?.soilType ?? 'Black Soil');
    final irrCtrl = TextEditingController(text: existing?.irrigationType ?? 'Drip');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? "नवीन शेत जोडा (Add Farm)" : "शेत माहिती बदला (Edit Farm)"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "शेताचे नाव (Farm Name)"),
              ),
              TextField(
                controller: locCtrl,
                decoration: const InputDecoration(labelText: "गाव / तालुका (Location)"),
              ),
              TextField(
                controller: areaCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "क्षेत्रफळ एकरात (Area in Acres)"),
              ),
              TextField(
                controller: soilCtrl,
                decoration: const InputDecoration(labelText: "मातीचा प्रकार (Soil Type)"),
              ),
              TextField(
                controller: irrCtrl,
                decoration: const InputDecoration(labelText: "सिंचन प्रकार (Irrigation)"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              final area = double.tryParse(areaCtrl.text.trim()) ?? 1.0;
              final ok = existing == null
                  ? await controller.createFarm(
                      farmName: nameCtrl.text.trim().isEmpty ? 'Onion Plot' : nameCtrl.text,
                      location: locCtrl.text,
                      area: area,
                      soilType: soilCtrl.text,
                      irrigationType: irrCtrl.text,
                    )
                  : await controller.updateFarm(
                      existing.id,
                      farmName: nameCtrl.text,
                      location: locCtrl.text,
                      area: area,
                      soilType: soilCtrl.text,
                      irrigationType: irrCtrl.text,
                    );
              if (ctx.mounted && ok) {
                Navigator.pop(ctx);
              }
            },
            child: Text(existing == null ? "Add" : "Save"),
          ),
        ],
      ),
    );
  }
}
