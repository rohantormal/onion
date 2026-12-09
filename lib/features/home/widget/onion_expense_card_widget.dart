import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/responsive/responsive_helper.dart';
import '../../../utils/services/app_state_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../expense/controller/onion_expense_controller.dart';
import '../../expense/widget/add_expense_bottom_sheet.dart';

class OnionExpenseCardWidget extends StatelessWidget {
  const OnionExpenseCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<OnionExpenseController>()) {
      Get.put(OnionExpenseController());
    }

    return GetBuilder<AppStateService>(
      builder: (appState) {
        final lang = appState.currentLanguage;

        return GetBuilder<OnionExpenseController>(
          builder: (expenseController) {
            final total = expenseController.totalExpense;
            final fertilizer = expenseController.fertilizerTotal;
            final medicine = expenseController.medicineTotal;
            final isSmall = ResponsiveHelper.isSmall(context);

            return InkWell(
              onTap: () => context.go(AppRoutes.cropExpense),
              borderRadius: BorderRadius.circular(ResponsiveHelper.cardRadius(context)),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(ResponsiveHelper.cardRadius(context)),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1.2),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadowColor,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.account_balance_wallet_rounded,
                            color: Color(0xFF1B5E20),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang == AppStrings.langMr
                                    ? "कांदा खर्च व खत-औषध हिशोब"
                                    : lang == AppStrings.langHi
                                        ? "प्याज खर्च व खाद-दवाई हिसाब"
                                        : "Onion Crop Expense Tracker",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyle.cardTitle.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: isSmall ? 13.5 : 15,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                lang == AppStrings.langMr
                                    ? "खते, फवारणी व एकूण मजुरी नोंदी"
                                    : lang == AppStrings.langHi
                                        ? "खाद, स्प्रे व मजदूरी खर्च"
                                        : "Fertilizer, Sprays & Input Diary",
                                style: AppTextStyle.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                lang == AppStrings.langMr ? "पहा" : "View",
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                size: 16,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Amount Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang == AppStrings.langMr
                                    ? "चालू कांदा पीक एकूण खर्च:"
                                    : "Total Spent so far:",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyle.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "₹${total.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyle.headlineLarge.copyWith(
                                  color: const Color(0xFF1B5E20),
                                  fontWeight: FontWeight.w900,
                                  fontSize: isSmall ? 19 : 22,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Action button: + Add
                        OutlinedButton.icon(
                          onPressed: () => AddExpenseBottomSheet.show(
                            context,
                            controller: expenseController,
                            lang: lang,
                          ),
                          icon: const Icon(Icons.add, size: 15, color: AppColors.primary),
                          label: Text(
                            lang == AppStrings.langMr ? "खर्च जोडा" : "Add",
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 11.5,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.primary, width: 1.2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Quick Breakdown Badges using Wrap for zero overflow on small screens
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.textFieldGrey,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          // Fertilizer
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.eco_rounded, size: 14, color: Color(0xFF2E7D32)),
                              const SizedBox(width: 4),
                              Text(
                                lang == AppStrings.langMr
                                    ? "खत: ₹${fertilizer.toInt()}"
                                    : "Fert: ₹${fertilizer.toInt()}",
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF2E7D32),
                                ),
                              ),
                            ],
                          ),
                          // Medicine
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.science_rounded, size: 14, color: Color(0xFF00796B)),
                              const SizedBox(width: 4),
                              Text(
                                lang == AppStrings.langMr
                                    ? "औषध: ₹${medicine.toInt()}"
                                    : "Sprays: ₹${medicine.toInt()}",
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF00796B),
                                ),
                              ),
                            ],
                          ),
                          // Spray count
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.water_drop_rounded, size: 13, color: AppColors.textSecondary),
                              const SizedBox(width: 3),
                              Text(
                                lang == AppStrings.langMr
                                    ? "${expenseController.medicineCount} फवारण्या"
                                    : "${expenseController.medicineCount} sprays",
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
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
