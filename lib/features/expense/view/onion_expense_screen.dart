import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/responsive/responsive_helper.dart';
import '../../../utils/services/app_state_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/onion_expense_controller.dart';
import '../model/onion_expense_model.dart';
import '../widget/add_expense_bottom_sheet.dart';
import '../widget/expense_summary_card_widget.dart';

class OnionExpenseScreen extends StatelessWidget {
  const OnionExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<OnionExpenseController>()) {
      Get.put(OnionExpenseController());
    }

    final screenWidth = MediaQuery.sizeOf(context).width;
    final isSmall = screenWidth < ResponsiveHelper.smallBreakpoint;
    final horizontalPadding = ResponsiveHelper.horizontalPadding(context);

    return GetBuilder<AppStateService>(
      builder: (appState) {
        final lang = appState.currentLanguage;

        final screenTitle = lang == AppStrings.langMr
            ? "कांदा पीक खर्च व हिशोब"
            : lang == AppStrings.langHi
                ? "प्याज फसल खर्च व हिसाब"
                : "Onion Crop Expense Diary";

        return GetBuilder<OnionExpenseController>(
          builder: (controller) {
            final filteredItems = controller.filteredExpenses;

            return Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: AppColors.surface,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/');
                    }
                  },
                ),
                title: Text(
                  screenTitle,
                  style: AppTextStyle.appBarTitle.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: isSmall ? 16 : 18,
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.restart_alt_rounded, color: AppColors.textSecondary),
                    tooltip: lang == AppStrings.langMr ? "डीफॉल्ट डेटा आणा" : "Reset Sample Data",
                    onPressed: () => _confirmReset(context, controller, lang),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
              floatingActionButton: FloatingActionButton.extended(
                onPressed: () => AddExpenseBottomSheet.show(
                  context,
                  controller: controller,
                  lang: lang,
                ),
                backgroundColor: AppColors.primary,
                icon: const Icon(Icons.add_rounded, color: Colors.white),
                label: Text(
                  lang == AppStrings.langMr
                      ? "नवीन खर्च नोंदवा"
                      : lang == AppStrings.langHi
                          ? "नया खर्च जोड़ें"
                          : "Add Expense",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
              ),
              body: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: ResponsiveHelper.maxCardWidth(context, defaultMax: 760.0),
                    ),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: 14.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Top Summary Card
                          ExpenseSummaryCardWidget(controller: controller, lang: lang),

                          const SizedBox(height: 16),

                          // 2. Filter Tabs
                          _buildFilterChips(controller, lang),

                          const SizedBox(height: 14),

                          // 3. Section Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  lang == AppStrings.langMr
                                      ? "खर्च व फवारणी नोंदी (${filteredItems.length})"
                                      : lang == AppStrings.langHi
                                          ? "लागत व छिड़काव विवरण (${filteredItems.length})"
                                          : "Expense & Spray Entries (${filteredItems.length})",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyle.cardTitle.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                lang == AppStrings.langMr ? "नवीनतम प्रथम" : "Latest first",
                                style: AppTextStyle.caption.copyWith(
                                  color: AppColors.textTertiary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // 4. List of Expense Items
                          if (filteredItems.isEmpty)
                            _buildEmptyState(context, controller, lang)
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: filteredItems.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final item = filteredItems[index];
                                return _buildExpenseCard(context, controller, item, lang);
                              },
                            ),

                          // Bottom space for floating action button
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterChips(OnionExpenseController controller, String lang) {
    final filters = [
      {'key': 'all', 'label': lang == AppStrings.langMr ? "सर्व (All)" : "All"},
      {'key': 'fertilizer', 'label': lang == AppStrings.langMr ? "🌿 खते (${controller.fertilizerCount})" : "🌿 Fertilizers"},
      {'key': 'medicine', 'label': lang == AppStrings.langMr ? "🧪 औषधे (${controller.medicineCount})" : "🧪 Sprays"},
      {'key': 'seed', 'label': lang == AppStrings.langMr ? "🌾 बियाणे" : "🌾 Seeds"},
      {'key': 'labor', 'label': lang == AppStrings.langMr ? "👨‍🌾 मजुरी" : "👨‍🌾 Labor"},
      {'key': 'other', 'label': lang == AppStrings.langMr ? "⚙️ इतर" : "⚙️ Other"},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: filters.map((f) {
          final isSelected = controller.selectedCategoryFilter == f['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(
                f['label']!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              ),
              selected: isSelected,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: isSelected ? AppColors.primary : AppColors.containerBorder,
                ),
              ),
              onSelected: (val) {
                if (val) controller.setFilter(f['key']!);
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildExpenseCard(
    BuildContext context,
    OnionExpenseController controller,
    OnionExpenseItem item,
    String lang,
  ) {
    final catColor = item.getCategoryColor();
    final catBg = item.getCategoryBgColor();
    final catIcon = item.getCategoryIcon();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.containerBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category Icon badge
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: catBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(catIcon, color: catColor, size: 24),
          ),
          const SizedBox(width: 12),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.cardTitle.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                    ),
                    Text(
                      "₹${item.amount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}",
                      style: AppTextStyle.cardTitle.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),

                // Quantity and Category pill
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: catBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.getCategoryTitle(lang),
                        style: TextStyle(
                          color: catColor,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.quantity,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.caption.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),

                if (item.notes.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.notes,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],

                // Attached Photo Preview
                if (item.imagePath != null && item.imagePath!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => _showFullPhotoDialog(context, item, lang),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.textFieldGrey,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.containerBorder),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: SizedBox(
                              width: 36,
                              height: 36,
                              child: _buildExpenseThumbnail(item.imagePath!),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.image_outlined, size: 13, color: AppColors.primary),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        lang == AppStrings.langMr
                                            ? "खत/औषध फोटो पहा"
                                            : "View Attached Photo",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  lang == AppStrings.langMr ? "मोठा फोटो पाहण्यासाठी टॅप करा" : "Tap to zoom",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 10, color: AppColors.textTertiary),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.zoom_in_rounded, size: 18, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 6),

                // Date and Action Buttons Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 12,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.date,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyle.caption.copyWith(
                                color: AppColors.textTertiary,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      children: [
                        InkWell(
                          onTap: () => AddExpenseBottomSheet.show(
                            context,
                            controller: controller,
                            lang: lang,
                            existingItem: item,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.all(4.0),
                            child: Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => _confirmDelete(context, controller, item, lang),
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.all(4.0),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: AppColors.onionRed,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    OnionExpenseController controller,
    String lang,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.containerBorder),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              color: AppColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            lang == AppStrings.langMr
                ? "या श्रेणीत कोणतीही नोंद आढळली नाही"
                : "No entries found in this category",
            style: AppTextStyle.cardTitle.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            lang == AppStrings.langMr
                ? "आपण नवीन खत किंवा फवारणी नोंद करू शकता"
                : "You can add a new fertilizer or spray entry",
            style: AppTextStyle.caption.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () => AddExpenseBottomSheet.show(
              context,
              controller: controller,
              lang: lang,
            ),
            icon: const Icon(Icons.add, size: 18, color: Colors.white),
            label: Text(
              lang == AppStrings.langMr ? "नोंद जोडा" : "Add Entry",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    OnionExpenseController controller,
    OnionExpenseItem item,
    String lang,
  ) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          lang == AppStrings.langMr ? "नोंद हटवायची आहे का?" : "Delete Entry?",
          style: AppTextStyle.cardTitle.copyWith(fontWeight: FontWeight.w700),
        ),
        content: Text(
          lang == AppStrings.langMr
              ? "'${item.title}' ही खर्च नोंद कायमची काढली जाईल."
              : "Are you sure you want to delete '${item.title}'?",
          style: AppTextStyle.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(
              lang == AppStrings.langMr ? "रद्द करा" : "Cancel",
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              controller.deleteExpense(item.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.onionRed,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              lang == AppStrings.langMr ? "हटवा" : "Delete",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmReset(
    BuildContext context,
    OnionExpenseController controller,
    String lang,
  ) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          lang == AppStrings.langMr ? "मूळ नमुना डेटा आणायचा?" : "Reset Sample Data?",
          style: AppTextStyle.cardTitle.copyWith(fontWeight: FontWeight.w700),
        ),
        content: Text(
          lang == AppStrings.langMr
              ? "कांद्याची सर्व मूळ खते व औषधांची नमुना यादी पुन्हा लोड केली जाईल."
              : "This will restore the standard sample onion crop expenses.",
          style: AppTextStyle.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(
              lang == AppStrings.langMr ? "रद्द करा" : "Cancel",
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              controller.resetToDefaults();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              lang == AppStrings.langMr ? "होय, आणा" : "Reset",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseThumbnail(String path) {
    if (path.startsWith('assets/')) {
      return Image.asset(path, fit: BoxFit.cover);
    }
    if (kIsWeb) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_rounded, color: AppColors.textTertiary),
      );
    }
    return Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const Icon(Icons.image_rounded, color: AppColors.primary),
    );
  }

  void _showFullPhotoDialog(BuildContext context, OnionExpenseItem item, String lang) {
    showDialog(
      context: context,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.cardTitle.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(dialogCtx),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 360),
                  child: InteractiveViewer(
                    child: _buildExpenseThumbnail(item.imagePath!),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.quantity,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textSecondary),
                  ),
                  Text(
                    "₹${item.amount.toInt()}",
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.primary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
