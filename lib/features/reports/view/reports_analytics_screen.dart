import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/services/app_state_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/analytics_controller.dart';

class ReportsAnalyticsScreen extends StatelessWidget {
  const ReportsAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.isRegistered<AnalyticsController>()
        ? Get.find<AnalyticsController>()
        : Get.put(AnalyticsController());
    final lang = AppStateService.to().currentLanguage;
    final title = lang == AppStrings.langMr
        ? "अहवाल व विश्लेषण (Analytics)"
        : lang == AppStrings.langHi
            ? "रिपोर्ट और विश्लेषण"
            : "Reports & Analytics";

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
            onPressed: ctrl.fetchAll,
          ),
        ],
      ),
      body: GetBuilder<AnalyticsController>(
        builder: (c) {
          if (c.isLoading && c.dashboardAnalytics == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final dash = c.dashboardAnalytics ?? {};
          final health = c.healthDistribution ?? {};
          final conf = c.confidenceAnalytics ?? {};

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _statCard("Total Scans", "${dash['total_scans'] ?? 0}", Colors.blue),
                    _statCard("Healthy", "${dash['healthy_scans'] ?? 0}", AppColors.primary),
                    _statCard("Diseased", "${dash['diseased_scans'] ?? 0}", Colors.orange),
                    _statCard("Uncertain", "${dash['uncertain_predictions'] ?? 0}", Colors.grey),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.analytics_outlined, color: AppColors.primary),
                    title: const Text("Health & AI Confidence Summary"),
                    subtitle: Text(
                      "Healthy Share: ${health['healthy_percentage'] ?? 0}% | Avg Confidence: ${((conf['average_confidence'] as num?)?.toDouble() ?? 0.0 * 100).toStringAsFixed(1)}%",
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final bytes = await c.downloadSummaryPdf();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            bytes != null && bytes.isNotEmpty
                                ? "Summary PDF generated (${bytes.length} bytes)!"
                                : (c.errorMessage ?? "Could not generate PDF."),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.picture_as_pdf_rounded),
                    label: const Text("Generate Summary PDF Report"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text("Recent Scan Reports", style: AppTextStyle.cardTitle),
                const SizedBox(height: 8),
                if (c.scanReports.isEmpty)
                  const Text("No completed scan reports yet.")
                else
                  ...c.scanReports.take(10).map(
                        (r) => Card(
                          child: ListTile(
                            title: Text(r['predicted_disease']?.toString() ?? r['scan_status']?.toString() ?? 'Scan'),
                            subtitle: Text("Confidence: ${r['confidence'] ?? '-'} · ${r['scan_date'] ?? ''}"),
                            trailing: IconButton(
                              icon: const Icon(Icons.download_rounded, color: AppColors.primary),
                              onPressed: () async {
                                final scanId = r['scan_id']?.toString() ?? '';
                                if (scanId.isEmpty) return;
                                final bytes = await c.downloadScanPdf(scanId);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      bytes != null && bytes.isNotEmpty
                                          ? "Scan PDF downloaded (${bytes.length} bytes)"
                                          : "PDF download failed",
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statCard(String label, String value, Color color) {
    return Container(
      width: 155,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.containerBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 4),
          Text(label, style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
