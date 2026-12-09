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
import '../controller/disease_controller.dart';
import '../widget/disease_card_grid_item.dart';
import '../widget/disease_search_bar_widget.dart';

class DiseaseLibraryScreen extends StatelessWidget {
  const DiseaseLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<DiseaseController>()) {
      Get.put(DiseaseController());
    }

    final lang = AppStateService.to().currentLanguage;
    final screenTitle = lang == AppStrings.langMr
        ? "कांदा पीक रोग माहिती"
        : lang == AppStrings.langHi
            ? "प्याज रोग पुस्तकालय"
            : "Onion Disease Library";

    final noDiseasesText = lang == AppStrings.langMr
        ? "शोध परिणामांशी जुळणारे कोणतेही रोग सापडले नाहीत."
        : lang == AppStrings.langHi
            ? "आपकी खोज से मेल खाने वाला कोई रोग नहीं मिला।"
            : "No diseases found matching your search.";

    final columns = ResponsiveHelper.gridColumns(
      context,
      small: 2,
      medium: 2,
      large: 3,
    );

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
      ),
      body: SafeArea(
        child: GetBuilder<DiseaseController>(
          builder: (controller) {
            final items = controller.filteredDiseases;

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: ResponsiveHelper.maxCardWidth(context, defaultMax: 700.0),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.responsiveHorizontalPadding,
                    vertical: 16.0,
                  ),
                  child: Column(
                    children: [
                      // Search Bar
                      DiseaseSearchBarWidget(
                        onChanged: controller.updateSearch,
                      ),

                      const SizedBox(height: 16),

                      // Grid of Diseases
                      Expanded(
                        child: items.isEmpty
                            ? Center(
                                child: Text(
                                  noDiseasesText,
                                  style: AppTextStyle.bodyMedium.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              )
                            : GridView.builder(
                                physics: const BouncingScrollPhysics(),
                                itemCount: items.length,
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: 12.0,
                                  mainAxisSpacing: 12.0,
                                  childAspectRatio: 0.88,
                                ),
                                itemBuilder: (context, index) {
                                  final disease = items[index];
                                  return DiseaseCardGridItem(
                                    disease: disease,
                                    onTap: () {
                                      controller.selectDisease(disease);
                                      context.go(AppRoutes.diseaseDetail);
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const OnionBottomNavBar(currentIndex: 3),
    );
  }
}
