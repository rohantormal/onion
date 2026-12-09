import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../extension/sized_box_extension.dart';
import '../themes/app_text_style.dart';

class ButtonCustomWidget extends StatelessWidget {
  final String title;
  final IconData? icon;
  final VoidCallback? onpressed;
  final double height;
  final List<Color>? gradientColors;

  const ButtonCustomWidget({
    super.key,
    required this.title,
    this.icon,
    this.onpressed,
    this.height = 50.0,
    this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.zero,
          elevation: 2.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28.0),
          ),
        ),
        onPressed: onpressed,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: gradientColors ??
                  [
                    AppColors.gradientStart,
                    AppColors.gradientEnd,
                  ],
            ),
            borderRadius: BorderRadius.circular(28.0),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppTextStyle.buttonLarge.copyWith(
                      color: AppColors.whiteColor,
                    ),
                  ),
                ),
                if (icon != null) ...[
                  8.width,
                  Icon(
                    icon,
                    size: 20,
                    color: AppColors.whiteColor,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
