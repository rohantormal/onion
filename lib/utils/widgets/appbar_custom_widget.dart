import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../themes/app_text_style.dart';
import 'custom_icon_container.dart';

class AppbarCustomWidget extends StatelessWidget {
  final String? title;
  final Widget? widget;
  final VoidCallback? onBackTap;

  const AppbarCustomWidget({
    super.key,
    this.title,
    this.widget,
    this.onBackTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: onBackTap ?? () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(10),
          child: const ContainerCustomWidget(
            icon: Icons.arrow_back_ios_new_rounded,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title ?? "",
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyle.screenTitle.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        widget ?? const SizedBox(width: 36),
      ],
    );
  }
}
