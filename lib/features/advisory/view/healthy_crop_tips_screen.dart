import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/responsive/responsive_helper.dart';
import '../../../utils/services/app_state_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/advisory_controller.dart';

class HealthyCropTipsScreen extends StatelessWidget {
  const HealthyCropTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final advisoryCtrl = Get.isRegistered<AdvisoryController>()
        ? Get.find<AdvisoryController>()
        : Get.put(AdvisoryController());
    final lang = AppStateService.to().currentLanguage;
    if (advisoryCtrl.cropTipsLang != lang) {
      advisoryCtrl.fetchCropTips(lang);
    }
    final screenTitle = lang == AppStrings.langMr
        ? "निरोगी पिकासाठी टिप्स"
        : lang == AppStrings.langHi
            ? "स्वस्थ फसल के उपाय"
            : "Healthy Crop Tips";

    final isSmall = context.isSmallScreen;

    final tips = [
      {
        "title": lang == AppStrings.langMr
            ? "प्रमाणित बियाणे आणि निरोगी रोपांचा वापर"
            : lang == AppStrings.langHi
                ? "प्रमाणित बीज और स्वस्थ पौध का उपयोग"
                : "Use certified seed & healthy seedlings",
        "desc": lang == AppStrings.langMr
            ? "रोपवाटिकेत मर रोग टाळण्यासाठी थायरम @ ३ ग्रॅम/किलो आणि ट्रायकोडर्मा @ ५ ग्रॅम/किलोने बीजप्रक्रिया करा."
            : lang == AppStrings.langHi
                ? "नर्सरी में गलन रोग से बचाव के लिए थीरम @ 3 ग्राम/किग्रा और ट्राइकोडर्मा @ 5 ग्राम/किग्रा से बीजोपचार करें।"
                : "Treat seeds with Thiram @ 3g/kg and Trichoderma @ 5g/kg to prevent damping off in nursery.",
      },
      {
        "title": lang == AppStrings.langMr
            ? "योग्य ठिबक किंवा सरी-वरंबा सिंचन"
            : lang == AppStrings.langHi
                ? "उचित ड्रिप या क्यारी सिंचाई"
                : "Maintain proper drip or furrow irrigation",
        "desc": lang == AppStrings.langMr
            ? "पाणी साचू देऊ नका; कांदा सडणे टाळण्यासाठी काढणीपूर्वी १०-१५ दिवस पाणी देणे बंद करा."
            : lang == AppStrings.langHi
                ? "जलभराव से बचें; कंद सड़न रोकने के लिए कटाई से 10-15 दिन पहले सिंचाई बंद कर दें।"
                : "Avoid waterlogging; stop irrigation 10-15 days before harvest to prevent bulb rot.",
      },
      {
        "title": lang == AppStrings.langMr
            ? "रोगांच्या सुरुवातीच्या लक्षणांवर लक्ष ठेवा"
            : lang == AppStrings.langHi
                ? "रोग के शुरुआती लक्षणों की निगरानी करें"
                : "Check for early disease symptoms",
        "desc": lang == AppStrings.langMr
            ? "फुलकिडे (थ्रिप्स) आणि करपा रोगाच्या प्रादुर्भावासाठी पानांच्या बेचक्या दर आठवड्याला तपासा."
            : lang == AppStrings.langHi
                ? "थ्रिप्स और करपा के शुरुआती लक्षणों की जांच के लिए हर हफ्ते पत्तियों की जांच करें।"
                : "Inspect leaf axils weekly for thrips and early purple blotch flecks before spread.",
      },
      {
        "title": lang == AppStrings.langMr
            ? "वेळेवर तण नियंत्रण"
            : lang == AppStrings.langHi
                ? "समय पर खरपतवार नियंत्रण"
                : "Timely weed management",
        "desc": lang == AppStrings.langMr
            ? "कीड आणि रोगांचा प्रादुर्भाव रोखण्यासाठी पहिल्या ४० दिवसांत शेत पूर्णपणे तणमुक्त ठेवा."
            : lang == AppStrings.langHi
                ? "कीटों के फैलाव को रोकने के लिए पहले 40 दिनों के दौरान खेत को पूरी तरह खरपतवार मुक्त रखें।"
                : "Keep field completely weed-free during first 40 days to reduce pest harboring.",
      },
      {
        "title": lang == AppStrings.langMr
            ? "संतुलित पोटॅश आणि गंधक पोषण"
            : lang == AppStrings.langHi
                ? "संतुलित पोटाश और सल्फर पोषण"
                : "Balanced potassium & sulphur nutrition",
        "desc": lang == AppStrings.langMr
            ? "कांद्याचा आकार, चकाकी आणि टिकवण क्षमता वाढवण्यासाठी एकरी १० किलो गंधक आणि पोटॅश वापरा."
            : lang == AppStrings.langHi
                ? "कंद का ठोस विकास और टिकाऊपन बढ़ाने के लिए सल्फर @ 10 किग्रा/एकड़ और पोटाश डालें।"
                : "Apply sulphur @ 10 kg/acre and potash for solid bulb scale development and shelf-life.",
      },
    ];

    final bannerTitle = lang == AppStrings.langMr
        ? "निरोगी पीक पद्धती"
        : lang == AppStrings.langHi
            ? "स्वस्थ फसल पद्धतियां"
            : "Healthy Crop Practices";

    final bannerSubtitle = lang == AppStrings.langMr
        ? "भरघोस उत्पादनासाठी कृषी मार्गदर्शक तत्त्वे"
        : lang == AppStrings.langHi
            ? "अधिकतम पैदावार के लिए कृषि दिशानिर्देश"
            : "Proven agronomy guidelines for maximum yield";

    final sectionTitle = lang == AppStrings.langMr
        ? "महाराष्ट्रातील शेतकऱ्यांसाठी महत्त्वाच्या शिफारशी:"
        : lang == AppStrings.langHi
            ? "महाराष्ट्र के किसानों के लिए प्रमुख सिफारिशें:"
            : "Key Recommendations for Maharashtra Farmers:";

    final backButtonText = lang == AppStrings.langMr
        ? "मुख्यपृष्ठावर परत जा"
        : lang == AppStrings.langHi
            ? "होम पर वापस जाएं"
            : "Back to Home";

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
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: ResponsiveHelper.maxCardWidth(context, defaultMax: 540.0),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.responsiveHorizontalPadding,
                  vertical: 16.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Visual Banner (Lush green onion field)
                    Container(
                      width: double.infinity,
                      height: isSmall ? 170 : 200,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.shadowColor,
                            blurRadius: 10,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              AppImages.onionFieldBanner,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                color: const Color(0xFF2E7D32),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.65),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 14,
                              left: 14,
                              right: 14,
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.25),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.verified_rounded,
                                        color: Colors.white,
                                        size: 26,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          bannerTitle,
                                          style: AppTextStyle.cardTitle.copyWith(
                                            color: AppColors.whiteColor,
                                            fontWeight: FontWeight.w700,
                                            fontSize: isSmall ? 16 : 18,
                                          ),
                                        ),
                                        Text(
                                          bannerSubtitle,
                                          style: AppTextStyle.caption.copyWith(
                                            color: Colors.white.withValues(alpha: 0.9),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Tips Checklist
                    Text(
                      sectionTitle,
                      style: AppTextStyle.cardTitle.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),

                    GetBuilder<AdvisoryController>(
                      builder: (ctrl) {
                        final activeTips =
                            ctrl.liveCropTips.isNotEmpty ? ctrl.liveCropTips : tips;
                        return ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: activeTips.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final tip = activeTips[index];
                            return Container(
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
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tip["title"]!,
                                      style: AppTextStyle.cardTitle.copyWith(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      tip["desc"]!,
                                      style: AppTextStyle.bodySmall.copyWith(
                                        color: AppColors.textSecondary,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                      },
                    ),

                    const SizedBox(height: 24),

                    // Back Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () => context.go(AppRoutes.home),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: Text(
                          backButtonText,
                          style: AppTextStyle.buttonLarge.copyWith(
                            color: AppColors.whiteColor,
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
      ),
    );
  }
}
