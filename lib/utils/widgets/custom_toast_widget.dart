// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:onion/utils/extension/sized_box_extension.dart';
import '../themes/app_text_style.dart';

class CustomToastWidget extends StatelessWidget {
  final String? leadingIcon;
  final String title;
  final String message;
  final Color backgroundColor;
  final Color textColor;
  final String? trailingIcon;
  final Color bubbleColor;

  const CustomToastWidget({
    super.key,
    this.leadingIcon,
    required this.title,
    required this.message,
    required this.backgroundColor,
    required this.textColor,
    this.trailingIcon,
    required this.bubbleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // if (leadingIcon != null)
                //   SvgPicture.asset(
                //     leadingIcon ?? AppImages.successToastLeadIcon,
                //     height: 35,
                //     width: 35,
                //   ),
              12.width,
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyle.cardTitle.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        message,
                        style: AppTextStyle.bodySmall.copyWith(
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Positioned(
          //   bottom: 0,
          //   right: 0,
          //   child: SvgPicture.asset(
          //     AppImages.greenBubbleIcon,
          //     color: bubbleColor,
          //   ),
          // ),
          // Positioned(
          //   top: 0,
          //   right: 0,
          //   child: Padding(
          //     padding: const EdgeInsets.only(right: 12.0, top: 12),
          //     child: InkWell(
          //       onTap: () =>
          //           ScaffoldMessenger.of(context).hideCurrentSnackBar(),
          //       child: SvgPicture.asset(
          //         trailingIcon ?? AppImages.unionCancleIcon,
          //         height: 15,
          //         width: 15,
          //         color: AppColors.actionContactIconBackgroundColor,
          //       ),
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}
