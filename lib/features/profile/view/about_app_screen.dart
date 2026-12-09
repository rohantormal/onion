import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/responsive/responsive_helper.dart';
import '../../../utils/services/app_state_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../splash/widget/splash_onion_logo_widget.dart';

class AboutAppScreen extends StatefulWidget {
  const AboutAppScreen({super.key});

  @override
  State<AboutAppScreen> createState() => _AboutAppScreenState();
}

class _AboutAppScreenState extends State<AboutAppScreen> {
  String _appVersion = "1.0.0";
  String _descriptionOverride = "";

  @override
  void initState() {
    super.initState();
    _loadAppInfo();
  }

  Future<void> _loadAppInfo() async {
    if (!getIt.isRegistered<NetworkService>()) return;
    try {
      final resp = await getIt<NetworkService>().getRequest(
        EndPoint.appInfo,
        unauthorizedFallback: true,
      );
      if (resp is Map && resp['data'] is Map && mounted) {
        final d = resp['data'] as Map;
        setState(() {
          if (d['version'] != null) _appVersion = d['version'].toString();
          if (d['description'] != null) {
            _descriptionOverride = d['description'].toString();
          }
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppStateService.to().currentLanguage;
    final screenTitle = lang == AppStrings.langMr
        ? "OnionCare AI बद्दल"
        : lang == AppStrings.langHi
            ? "OnionCare AI के बारे में"
            : "About OnionCare AI";

    final description = lang == AppStrings.langMr
        ? "महाराष्ट्रातील शेतकऱ्यांसाठी कांदा पिकावरील रोग ओळख व फवारणी मार्गदर्शनाचे कृत्रिम बुद्धिमत्ता (AI) तंत्रज्ञान."
        : lang == AppStrings.langHi
            ? "महाराष्ट्र के किसानों के लिए प्याज फसल रोग पहचान और छिड़काव मार्गदर्शन की आधुनिक AI प्रणाली।"
            : (_descriptionOverride.isNotEmpty
                ? _descriptionOverride
                : "Smart AI-Powered Crop Care for Healthy Onion Harvests across Maharashtra.");

    final contactBtn = lang == AppStrings.langMr
        ? "शेतकरी मदत केंद्र / संपर्क साधा"
        : lang == AppStrings.langHi
            ? "किसान सहायता केंद्र / संपर्क करें"
            : "Contact Us / Support";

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
              maxWidth: ResponsiveHelper.maxCardWidth(context, defaultMax: 440.0),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.responsiveHorizontalPadding,
                vertical: 24.0,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  const SplashOnionLogoWidget(size: 96),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "Version $_appVersion",
                      style: AppTextStyle.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: AppTextStyle.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const Spacer(flex: 2),
                  Text(
                    "Made with ❤️ in India",
                    style: AppTextStyle.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(contactBtn),
                            content: const Text(
                              "OnionCare AI Krishi Support\nEmail: support@onioncare.ai\nKisan Call Center: 1800-180-1551",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text("OK"),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.mail_outline_rounded, size: 20),
                      label: Text(contactBtn),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.whiteColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
