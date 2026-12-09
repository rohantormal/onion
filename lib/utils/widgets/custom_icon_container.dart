import 'package:flutter/material.dart';
import '../../../utils/constants/app_colors.dart';

class ContainerCustomWidget extends StatelessWidget {
  final IconData? icon;
  final double? radius;
  final double? iconsize;
  final Widget? widget;

  const ContainerCustomWidget({
    super.key,
    this.icon,
    this.radius,
    this.widget,
    this.iconsize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      width: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius ?? 10),
        color: AppColors.containerBg,
        border: Border.all(color: AppColors.containerBorder),
      ),
      child: widget ?? Icon(icon, size: iconsize ?? 20),
    );
  }
}
