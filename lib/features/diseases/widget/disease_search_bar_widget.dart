import 'package:flutter/material.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/services/app_state_service.dart';
import '../../../utils/themes/app_text_style.dart';

class DiseaseSearchBarWidget extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const DiseaseSearchBarWidget({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final lang = AppStateService.to().currentLanguage;
    final hint = lang == AppStrings.langMr
        ? "कांदा रोग शोधा..."
        : lang == AppStrings.langHi
            ? "रोग खोजें..."
            : "Search diseases...";

    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: AppColors.containerBorder),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        onChanged: onChanged,
        style: AppTextStyle.inputText,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: AppTextStyle.inputHint,
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.textTertiary,
            size: 20,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0),
        ),
      ),
    );
  }
}
