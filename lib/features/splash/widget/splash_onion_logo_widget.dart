import 'package:flutter/material.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class SplashOnionLogoWidget extends StatelessWidget {
  final double size;
  const SplashOnionLogoWidget({super.key, this.size = 110.0});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.15),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Onion Bulb Base (Burgundy / Purple)
              Positioned(
                bottom: size * 0.18,
                child: Container(
                  width: size * 0.52,
                  height: size * 0.48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.onionRed,
                        Color(0xFF6A1B9A),
                      ],
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(size * 0.3),
                      topRight: Radius.circular(size * 0.3),
                      bottomLeft: Radius.circular(size * 0.26),
                      bottomRight: Radius.circular(size * 0.26),
                    ),
                  ),
                ),
              ),
              // Onion Leaf Sprouts (Emerald Green)
              Positioned(
                top: size * 0.14,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.rotate(
                      angle: -0.25,
                      child: Container(
                        width: size * 0.12,
                        height: size * 0.34,
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(size * 0.1),
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Container(
                      width: size * 0.14,
                      height: size * 0.40,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(size * 0.1),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Transform.rotate(
                      angle: 0.25,
                      child: Container(
                        width: size * 0.12,
                        height: size * 0.34,
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(size * 0.1),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          "OnionCare AI",
          style: AppTextStyle.displayMedium.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          "Healthy Onion · Prosperous Farmer",
          style: AppTextStyle.bodyMedium.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
