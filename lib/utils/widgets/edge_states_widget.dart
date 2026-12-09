import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings/app_strings.dart';
import '../services/app_state_service.dart';
import '../themes/app_text_style.dart';

enum EdgeStateType {
  noLeaf,
  blurryImage,
  lowConfidence,
  noInternet,
  uploadFailed,
  analysisFailed,
  noSearchResults,
}

class EdgeStatesWidget extends StatelessWidget {
  final EdgeStateType type;
  final VoidCallback? onActionTap;
  final String? customActionLabel;

  const EdgeStatesWidget({
    super.key,
    required this.type,
    this.onActionTap,
    this.customActionLabel,
  });

  static Future<void> showStateModal(
    BuildContext context, {
    required EdgeStateType type,
    VoidCallback? onRetry,
  }) {
    return showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EdgeStatesWidget(
                type: type,
                onActionTap: () {
                  Navigator.pop(context);
                  onRetry?.call();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = _getConfig(type);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Error Illustration Box
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: config.color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(
              config.icon,
              size: 38,
              color: config.color,
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Title
        Text(
          config.title,
          textAlign: TextAlign.center,
          style: AppTextStyle.cardTitle.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 6),

        // Description
        Text(
          config.desc,
          textAlign: TextAlign.center,
          style: AppTextStyle.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),

        // Action Button
        SizedBox(
          width: 160,
          height: 42,
          child: ElevatedButton(
            onPressed: onActionTap ?? () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: config.color,
              foregroundColor: AppColors.whiteColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(21),
              ),
            ),
            child: Text(
              customActionLabel ?? config.buttonText,
              style: AppTextStyle.buttonSmall.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.whiteColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  _StateConfig _getConfig(EdgeStateType type) {
    final lang = AppStateService.to().currentLanguage;
    switch (type) {
      case EdgeStateType.noLeaf:
        return _StateConfig(
          icon: Icons.cancel_outlined,
          color: AppColors.error,
          title: lang == AppStrings.langMr
              ? "कांदा पान आढळले नाही"
              : lang == AppStrings.langHi
                  ? "पत्ती नहीं मिली"
                  : "No Leaf Detected",
          desc: lang == AppStrings.langMr
              ? "कृपया कॅमेरा कांद्याच्या पानावर व्यवस्थित केंद्रित करा."
              : lang == AppStrings.langHi
                  ? "कृपया कैमरा प्याज की पत्ती पर केंद्रित करें।"
                  : "Please ensure the camera is focused on an onion leaf.",
          buttonText: lang == AppStrings.langMr ? "पुन्हा प्रयत्न करा" : lang == AppStrings.langHi ? "पुनः प्रयास करें" : "Try Again",
        );
      case EdgeStateType.blurryImage:
        return _StateConfig(
          icon: Icons.blur_on_rounded,
          color: AppColors.warning,
          title: lang == AppStrings.langMr
              ? "अस्पष्ट फोटो"
              : lang == AppStrings.langHi
                  ? "धुंधली तस्वीर"
                  : "Blurry Image",
          desc: lang == AppStrings.langMr
              ? "फोटो अस्पष्ट आहे. कृपया स्थिर धरून स्पष्ट फोटो काढा."
              : lang == AppStrings.langHi
                  ? "तस्वीर धुंधली है। कृपया स्थिर हाथ से साफ फोटो लें।"
                  : "Image is blurry. Please hold steady and upload a clear photo.",
          buttonText: lang == AppStrings.langMr ? "पुन्हा फोटो काढा" : lang == AppStrings.langHi ? "फिर से फोटो लें" : "Retake Photo",
        );
      case EdgeStateType.lowConfidence:
        return _StateConfig(
          icon: Icons.warning_amber_rounded,
          color: const Color(0xFFE65100),
          title: lang == AppStrings.langMr
              ? "कमी अचूकता"
              : lang == AppStrings.langHi
                  ? "कम सटीकता"
                  : "Low Confidence",
          desc: lang == AppStrings.langMr
              ? "रोगाची खात्री कमी आहे. कृपया चांगल्या प्रकाशात दुसरा फोटो काढा."
              : lang == AppStrings.langHi
                  ? "रोग पहचान सटीकता कम है। कृपया अच्छी रोशनी में दूसरी तस्वीर लें।"
                  : "AI confidence is low. Please try another angle with good lighting.",
          buttonText: lang == AppStrings.langMr ? "पुन्हा प्रयत्न करा" : lang == AppStrings.langHi ? "पुनः प्रयास करें" : "Try Again",
        );
      case EdgeStateType.noInternet:
        return _StateConfig(
          icon: Icons.wifi_off_rounded,
          color: AppColors.error,
          title: lang == AppStrings.langMr
              ? "इंटरनेट नाही"
              : lang == AppStrings.langHi
                  ? "इंटरनेट नहीं है"
                  : "No Internet",
          desc: lang == AppStrings.langMr
              ? "इंटरनेट कनेक्शन उपलब्ध नाही. कृपया मोबाइल डेटा तपासा."
              : lang == AppStrings.langHi
                  ? "इंटरनेट कनेक्शन उपलब्ध नहीं है। कृपया डेटा जांचें।"
                  : "No internet connection. Please check your data network.",
          buttonText: lang == AppStrings.langMr ? "पुन्हा प्रयत्न करा" : lang == AppStrings.langHi ? "पुनः प्रयास करें" : "Retry",
        );
      case EdgeStateType.uploadFailed:
        return _StateConfig(
          icon: Icons.cloud_off_rounded,
          color: AppColors.error,
          title: lang == AppStrings.langMr
              ? "अपलोड अयशस्वी"
              : lang == AppStrings.langHi
                  ? "अपलोड विफल"
                  : "Upload Failed",
          desc: lang == AppStrings.langMr
              ? "पानाचा नमुना अपलोड करता आला नाही. कृपया पुन्हा प्रयत्न करा."
              : lang == AppStrings.langHi
                  ? "पत्ती का नमूना अपलोड नहीं हो सका। पुनः प्रयास करें।"
                  : "Could not upload leaf sample. Please try again.",
          buttonText: lang == AppStrings.langMr ? "पुन्हा प्रयत्न करा" : lang == AppStrings.langHi ? "पुनः प्रयास करें" : "Retry",
        );
      case EdgeStateType.analysisFailed:
        return _StateConfig(
          icon: Icons.error_outline_rounded,
          color: AppColors.error,
          title: lang == AppStrings.langMr
              ? "विश्लेषण अयशस्वी"
              : lang == AppStrings.langHi
                  ? "विश्लेषण विफल"
                  : "Analysis Failed",
          desc: lang == AppStrings.langMr
              ? "रोग विश्लेषणादरम्यान अनपेक्षित त्रुटी आली. कृपया पुन्हा प्रयत्न करा."
              : lang == AppStrings.langHi
                  ? "विश्लेषण के दौरान त्रुटि आई। कृपया पुनः प्रयास करें।"
                  : "An unexpected error occurred during AI analysis. Please retry.",
          buttonText: lang == AppStrings.langMr ? "पुन्हा प्रयत्न करा" : lang == AppStrings.langHi ? "पुनः प्रयास करें" : "Retry",
        );
      case EdgeStateType.noSearchResults:
        return _StateConfig(
          icon: Icons.search_off_rounded,
          color: AppColors.textSecondary,
          title: lang == AppStrings.langMr
              ? "शोध निकाल सापडले नाहीत"
              : lang == AppStrings.langHi
                  ? "कोई परिणाम नहीं मिला"
                  : "No Search Results",
          desc: lang == AppStrings.langMr
              ? "तुमच्या शोधाशी जुळणारा कोणताही कांदा रोग सापडला नाही."
              : lang == AppStrings.langHi
                  ? "आपकी खोज से संबंधित कोई रोग नहीं मिला।"
                  : "No onion diseases found matching your search term.",
          buttonText: lang == AppStrings.langMr ? "मागे जा" : lang == AppStrings.langHi ? "वापस जाएं" : "Back",
        );
    }
  }
}

class _StateConfig {
  final IconData icon;
  final Color color;
  final String title;
  final String desc;
  final String buttonText;

  _StateConfig({
    required this.icon,
    required this.color,
    required this.title,
    required this.desc,
    required this.buttonText,
  });
}
