import 'package:flutter/material.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/responsive/responsive_helper.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/onion_expense_controller.dart';

class ExpenseSummaryCardWidget extends StatelessWidget {
  final OnionExpenseController controller;
  final String lang;

  const ExpenseSummaryCardWidget({
    super.key,
    required this.controller,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final total = controller.totalExpense;
    final fertilizer = controller.fertilizerTotal;
    final medicine = controller.medicineTotal;
    final seed = controller.seedTotal;
    final labor = controller.laborTotal + controller.otherTotal;
    final perAcre = controller.costPerAcre;

    final fertPct = total > 0 ? (fertilizer / total) : 0.0;
    final medPct = total > 0 ? (medicine / total) : 0.0;
    final seedPct = total > 0 ? (seed / total) : 0.0;
    final laborPct = total > 0 ? (labor / total) : 0.0;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1B5E20), // Dark Green
            Color(0xFF2E7D32), // Medium Green
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(ResponsiveHelper.cardRadius(context)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x331B5E20),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        lang == AppStrings.langMr
                            ? "कांदा पीक खर्च हिशोब"
                            : lang == AppStrings.langHi
                                ? "प्याज फसल खर्च हिसाब"
                                : "Onion Crop Expense Diary",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.caption.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  lang == AppStrings.langMr
                      ? "₹${perAcre.toInt()} / एकर"
                      : lang == AppStrings.langHi
                          ? "₹${perAcre.toInt()} / एकड़"
                          : "₹${perAcre.toInt()} / acre",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Total Expense
          Text(
            lang == AppStrings.langMr
                ? "एकूण झालेला खर्च (Total Spent)"
                : lang == AppStrings.langHi
                    ? "कुल लागत खर्च"
                    : "Total Expenditure",
            style: AppTextStyle.caption.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                "₹${total.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}",
                style: AppTextStyle.headlineLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 30,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                lang == AppStrings.langMr ? "रुपये" : "INR",
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Progress bar proportion
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 7,
              child: Row(
                children: [
                  if (fertPct > 0)
                    Expanded(
                      flex: (fertPct * 100).toInt().clamp(1, 100),
                      child: Container(color: const Color(0xFF81C784)), // Light Green
                    ),
                  if (medPct > 0)
                    Expanded(
                      flex: (medPct * 100).toInt().clamp(1, 100),
                      child: Container(color: const Color(0xFF4DD0E1)), // Cyan/Teal
                    ),
                  if (seedPct > 0)
                    Expanded(
                      flex: (seedPct * 100).toInt().clamp(1, 100),
                      child: Container(color: const Color(0xFFFFB74D)), // Orange
                    ),
                  if (laborPct > 0)
                    Expanded(
                      flex: (laborPct * 100).toInt().clamp(1, 100),
                      child: Container(color: const Color(0xFFBA68C8)), // Purple
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 2x2 Grid for Inputs Breakdown
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    // Fertilizers
                    Expanded(
                      child: _buildBreakdownItem(
                        icon: Icons.eco_rounded,
                        dotColor: const Color(0xFF81C784),
                        title: lang == AppStrings.langMr
                            ? "खते (Fertilizers)"
                            : lang == AppStrings.langHi
                                ? "खाद / उर्वरक"
                                : "Fertilizers",
                        amount: "₹${fertilizer.toInt()}",
                        subtext: lang == AppStrings.langMr
                            ? "${controller.fertilizerCount} वेळा दिले"
                            : "${controller.fertilizerCount} applications",
                      ),
                    ),
                    Container(width: 1, height: 38, color: Colors.white.withValues(alpha: 0.2)),
                    // Medicines / Sprays
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: _buildBreakdownItem(
                          icon: Icons.science_rounded,
                          dotColor: const Color(0xFF4DD0E1),
                          title: lang == AppStrings.langMr
                              ? "औषधे व फवारणी"
                              : lang == AppStrings.langHi
                                  ? "दवाई व छिड़काव"
                                  : "Sprays & Meds",
                          amount: "₹${medicine.toInt()}",
                          subtext: lang == AppStrings.langMr
                              ? "${controller.medicineCount} फवारण्या"
                              : "${controller.medicineCount} sprays",
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Divider(color: Colors.white.withValues(alpha: 0.15), height: 1),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // Seeds
                    Expanded(
                      child: _buildBreakdownItem(
                        icon: Icons.grain_rounded,
                        dotColor: const Color(0xFFFFB74D),
                        title: lang == AppStrings.langMr
                            ? "बियाणे / रोपे"
                            : lang == AppStrings.langHi
                                ? "बीज / पौध"
                                : "Seeds / Nursery",
                        amount: "₹${seed.toInt()}",
                        subtext: "${((seedPct) * 100).toInt()}% खर्च",
                      ),
                    ),
                    Container(width: 1, height: 38, color: Colors.white.withValues(alpha: 0.2)),
                    // Labor & Others
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: _buildBreakdownItem(
                          icon: Icons.people_alt_rounded,
                          dotColor: const Color(0xFFBA68C8),
                          title: lang == AppStrings.langMr
                              ? "मजुरी व इतर"
                              : lang == AppStrings.langHi
                                  ? "मजदूरी व अन्य"
                                  : "Labor & Others",
                          amount: "₹${labor.toInt()}",
                          subtext: "${((laborPct) * 100).toInt()}% खर्च",
                        ),
                      ),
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

  Widget _buildBreakdownItem({
    required IconData icon,
    required Color dotColor,
    required String title,
    required String amount,
    required String subtext,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            Text(
              amount,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                subtext,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
