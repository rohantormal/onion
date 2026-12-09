import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/responsive/responsive_helper.dart';
import '../controller/home_controller.dart';
import '../widget/crop_advisory_timeline_widget.dart';
import '../widget/disease_scanner_card_widget.dart';
import '../widget/home_header_widget.dart';
import '../widget/mandi_rates_card_widget.dart';
import '../widget/prevalent_disease_card_widget.dart';
import '../widget/quick_action_grid_widget.dart';
import '../widget/recent_scans_card_widget.dart';
import '../widget/weather_spray_card_widget.dart';
import '../widget/onion_expense_card_widget.dart';
import '../../../utils/widgets/onion_bottom_nav_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<HomeController>()) {
      Get.put(HomeController());
    }

    final screenWidth = MediaQuery.sizeOf(context).width;
    final isSmall = screenWidth < ResponsiveHelper.smallBreakpoint;
    final horizontalPadding = ResponsiveHelper.horizontalPadding(context);
    final verticalSpacing = isSmall ? 10.0 : 16.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: GetBuilder<HomeController>(
          builder: (controller) {
            return Column(
              children: [
                // Top Header (Farmer greeting, location, language toggle)
                const HomeHeaderWidget(),

                // Scrollable Body with keyboard awareness and overflow prevention
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: ResponsiveHelper.maxCardWidth(
                            context,
                            defaultMax: 760.0,
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontalPadding,
                            vertical: verticalSpacing,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 1. Hero AI Disease Diagnosis CTA Card
                              const DiseaseScannerCardWidget(),

                              SizedBox(height: verticalSpacing),

                              // 1.1 Recent Scans matching Screen 4
                              const RecentScansCardWidget(),

                              SizedBox(height: verticalSpacing),

                              // 2. Weather & Spray Advisory Card
                              const WeatherSprayCardWidget(),

                              SizedBox(height: verticalSpacing),

                              // 2.1 Onion Crop Expense & Input Tracker Card
                              const OnionExpenseCardWidget(),

                              SizedBox(height: verticalSpacing),

                              // 3. Quick Action Grid (2-col or 4-col responsive)
                              const QuickActionGridWidget(),

                              SizedBox(height: verticalSpacing),

                              // 4. Prevalent Onion Diseases
                              const PrevalentDiseaseCardWidget(),

                              SizedBox(height: verticalSpacing),

                              // 5. Live Onion Mandi Rates
                              const MandiRatesCardWidget(),

                              SizedBox(height: verticalSpacing),

                              // 6. Onion Crop Growth Calendar & Advisory
                              const CropAdvisoryTimelineWidget(),

                              // Bottom breathing space
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: const OnionBottomNavBar(currentIndex: 0),
    );
  }
}
