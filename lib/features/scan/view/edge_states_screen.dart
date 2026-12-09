import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/responsive/responsive_helper.dart';
import '../../../utils/services/app_state_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/edge_states_widget.dart';

class EdgeStatesScreen extends StatelessWidget {
  const EdgeStatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = AppStateService.to().currentLanguage;
    final screenTitle = lang == AppStrings.langMr
        ? "त्रुटी व पर्याय स्थिती"
        : lang == AppStrings.langHi
            ? "त्रुटि और एज स्थितियां"
            : "Error & Edge States";
    final states = [
      {
        "type": EdgeStateType.noLeaf,
        "title": "No Leaf",
        "desc": "No onion leaf detected. Try again.",
        "btn": "Try Again",
        "icon": Icons.eco_outlined,
        "color": const Color(0xFFC62828),
      },
      {
        "type": EdgeStateType.blurryImage,
        "title": "Blurry Image",
        "desc": "Image is blurry. Please upload a clear photo.",
        "btn": "Try Again",
        "icon": Icons.blur_on_rounded,
        "color": const Color(0xFF2E7D32),
      },
      {
        "type": EdgeStateType.lowConfidence,
        "title": "Low Confidence",
        "desc": "Confidence is low. Please try another image.",
        "btn": "Try Another",
        "icon": Icons.warning_amber_rounded,
        "color": const Color(0xFFE65100),
      },
      {
        "type": EdgeStateType.noInternet,
        "title": "No Internet",
        "desc": "No internet connection. Check your network.",
        "btn": "Retry",
        "icon": Icons.wifi_off_rounded,
        "color": const Color(0xFFC62828),
      },
      {
        "type": EdgeStateType.uploadFailed,
        "title": "Upload Failed",
        "desc": "Upload failed. Please try again.",
        "btn": "Retry",
        "icon": Icons.cloud_off_rounded,
        "color": const Color(0xFFC62828),
      },
      {
        "type": EdgeStateType.analysisFailed,
        "title": "Analysis Failed",
        "desc": "Analysis error occurred. Please try again.",
        "btn": "Retry",
        "icon": Icons.error_outline_rounded,
        "color": const Color(0xFFC62828),
      },
      {
        "type": EdgeStateType.noSearchResults,
        "title": "No Search Results",
        "desc": "No results found for your search.",
        "btn": "Back",
        "icon": Icons.search_off_rounded,
        "color": const Color(0xFF2E7D32),
      },
    ];

    final isSmall = context.isSmallScreen;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => context.go(AppRoutes.profile),
        ),
        title: Text(
          screenTitle,
          style: AppTextStyle.appBarTitle,
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ResponsiveHelper.maxCardWidth(context, defaultMax: 700.0),
            ),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: context.responsiveHorizontalPadding,
                vertical: 20.0,
              ),
              children: [
                Text(
                  "Product Edge States & Error Handling",
                  style: AppTextStyle.headlineMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Tap any card to preview its interactive state dialog.",
                  style: AppTextStyle.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 500;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: states.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isWide ? 2 : 1,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: isSmall ? 150 : 160,
                      ),
                      itemBuilder: (context, index) {
                        final item = states[index];
                        final type = item["type"] as EdgeStateType;
                        final color = item["color"] as Color;

                        return InkWell(
                          onTap: () {
                            EdgeStatesWidget.showStateModal(
                              context,
                              type: type,
                              onRetry: () {},
                            );
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.containerBorder),
                              boxShadow: const [
                                BoxShadow(
                                  color: AppColors.shadowColor,
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.12),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        item["icon"] as IconData,
                                        color: color,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item["title"] as String,
                                            style: AppTextStyle.cardTitle.copyWith(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item["desc"] as String,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTextStyle.caption.copyWith(
                                              color: AppColors.textSecondary,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: color,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      item["btn"] as String,
                                      style: AppTextStyle.caption.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
