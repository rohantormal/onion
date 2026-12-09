import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/responsive/responsive_helper.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/auth_controller.dart';
import '../widget/auth_text_field_widget.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AuthController>()) {
      Get.put(AuthController());
    }

    final isSmall = context.isSmallScreen;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: GetBuilder<AuthController>(
          builder: (controller) {
            final isSignUp = controller.isSignUpMode;

            return Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: ResponsiveHelper.maxCardWidth(context, defaultMax: 480.0),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.responsiveHorizontalPadding,
                      vertical: 24.0,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // App Brand Icon
                        Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.eco_rounded,
                            color: AppColors.primary,
                            size: 34,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // App Title
                        Text(
                          "कांदा पीक व्यवस्थापन (OnionCare)",
                          textAlign: TextAlign.center,
                          style: AppTextStyle.displayMedium.copyWith(
                            color: AppColors.primary,
                            fontSize: isSmall ? 18.0 : 20.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Welcome Back!",
                          textAlign: TextAlign.center,
                          style: AppTextStyle.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isSignUp
                              ? "नवीन शेतकरी नोंदणी (Sign Up)"
                              : "शेतकरी लॉगिन (Sign In)",
                          style: AppTextStyle.bodyMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Auth Mode Toggle (Sign In vs Sign Up Tabs)
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16.0),
                            border: Border.all(color: AppColors.containerBorder),
                          ),
                          padding: const EdgeInsets.all(4.0),
                          child: Row(
                            children: [
                              // Sign In Tab
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12.0),
                                  onTap: () => controller.setMode(false),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                                    decoration: BoxDecoration(
                                      color: !isSignUp ? AppColors.primary : Colors.transparent,
                                      borderRadius: BorderRadius.circular(12.0),
                                    ),
                                    child: Center(
                                      child: Text(
                                        "Sign In (लॉगिन)",
                                        style: TextStyle(
                                          color: !isSignUp ? Colors.white : AppColors.textSecondary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14.0,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              // Sign Up Tab
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12.0),
                                  onTap: () => controller.setMode(true),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                                    decoration: BoxDecoration(
                                      color: isSignUp ? AppColors.primary : Colors.transparent,
                                      borderRadius: BorderRadius.circular(12.0),
                                    ),
                                    child: Center(
                                      child: Text(
                                        "Sign Up (नोंदणी)",
                                        style: TextStyle(
                                          color: isSignUp ? Colors.white : AppColors.textSecondary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14.0,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Full Name Input (Only for Sign Up)
                        if (isSignUp) ...[
                          AuthTextFieldWidget(
                            hintText: "शेतकऱ्याचे संपूर्ण नाव (Farmer Name)",
                            prefixIcon: Icons.person_outline_rounded,
                            keyboardType: TextInputType.name,
                            onChanged: controller.setName,
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Mobile Number Input
                        AuthTextFieldWidget(
                          hintText: "१० अंकी मोबाईल नंबर (Mobile Number)",
                          prefixIcon: Icons.phone_android_rounded,
                          keyboardType: TextInputType.phone,
                          onChanged: controller.setMobileNumber,
                        ),

                        const SizedBox(height: 16),

                        // Password Input
                        AuthTextFieldWidget(
                          hintText: isSignUp ? "नवीन पासवर्ड तयार करा" : "पासवर्ड",
                          prefixIcon: Icons.lock_outline_rounded,
                          isPassword: true,
                          isPasswordVisible: controller.isPasswordVisible,
                          onChanged: controller.setPassword,
                          onToggleVisibility: controller.togglePasswordVisibility,
                        ),

                        // Error Message Display (Red Box)
                        if (controller.errorMessage != null) ...[
                          const SizedBox(height: 14),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14.0,
                              vertical: 10.0,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(10.0),
                              border: Border.all(color: Colors.red.shade300),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.error_outline_rounded,
                                  color: Colors.red.shade700,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    controller.errorMessage!,
                                    style: TextStyle(
                                      color: Colors.red.shade800,
                                      fontSize: 13.0,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 24),

                        // Action Button (Sign In / Sign Up)
                        SizedBox(
                          width: double.infinity,
                          height: 50.0,
                          child: ElevatedButton(
                            onPressed: controller.isLoading
                                ? null
                                : () async {
                                    final success = await controller.submit();
                                    if (success && context.mounted) {
                                      try {
                                        context.go(AppRoutes.home);
                                      } catch (_) {
                                        try {
                                          LocalStorageKeyStrings.appNavKey.currentContext
                                              ?.go(AppRoutes.home);
                                        } catch (_) {}
                                      }
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.whiteColor,
                              elevation: 2.0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28.0),
                              ),
                            ),
                            child: controller.isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.whiteColor,
                                      ),
                                    ),
                                  )
                                : Text(
                                    isSignUp ? "Sign Up (नोंदणी करा)" : "Sign In (लॉगिन करा)",
                                    style: AppTextStyle.buttonLarge.copyWith(
                                      color: AppColors.whiteColor,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        if (!isSignUp)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => _showForgotPasswordDialog(context, controller),
                              child: Text(
                                "पासवर्ड विसरलात? (Forgot Password?)",
                                style: AppTextStyle.caption.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),

                        // Switch Mode Button
                        TextButton(
                          onPressed: () => controller.toggleAuthMode(),
                          child: Text(
                            isSignUp
                                ? "आधीच नोंदणी झाली आहे? Sign In (लॉगिन) करा ➔"
                                : "नवीन शेतकरी आहात का? Sign Up (नोंदणी) करा ➔",
                            style: AppTextStyle.cardTitle.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Bottom Farm Silhouette Graphic
                        Icon(
                          Icons.grass_rounded,
                          color: AppColors.primary.withValues(alpha: 0.25),
                          size: 36,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showForgotPasswordDialog(BuildContext context, AuthController controller) {
    final idCtrl = TextEditingController(text: controller.mobileNumber);
    final tokenCtrl = TextEditingController();
    final newPwdCtrl = TextEditingController();
    bool tokenRequested = false;
    String? devResetHint;
    String? dialogError;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text("पासवर्ड रीसेट (Reset Password)"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: idCtrl,
                  decoration: const InputDecoration(
                    labelText: "मोबाईल नंबर किंवा ईमेल",
                    border: OutlineInputBorder(),
                  ),
                ),
                if (devResetHint != null) ...[
                  const SizedBox(height: 8),
                  SelectableText(
                    devResetHint!,
                    style: const TextStyle(fontSize: 12, color: Colors.green),
                  ),
                ],
                if (tokenRequested) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: tokenCtrl,
                    decoration: const InputDecoration(
                      labelText: "Reset Token",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: newPwdCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "नवीन पासवर्ड (उदा. Rohan@2006)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
                if (dialogError != null) ...[
                  const SizedBox(height: 8),
                  Text(dialogError!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("बंद करा")),
            ElevatedButton(
              onPressed: () async {
                if (!tokenRequested) {
                  final res = await controller.forgotPassword(idCtrl.text);
                  if (res != null && res['success'] == true) {
                    final tok = res['data'] is Map ? res['data']['reset_token']?.toString() : null;
                    setState(() {
                      tokenRequested = true;
                      dialogError = null;
                      if (tok != null && tok.isNotEmpty) {
                        tokenCtrl.text = tok;
                        devResetHint = "Token प्राप्त झाले आहे.";
                      } else {
                        devResetHint = res['message']?.toString();
                      }
                    });
                  } else {
                    setState(() => dialogError = controller.errorMessage ?? "विनंती अयशस्वी");
                  }
                } else {
                  final ok = await controller.resetPassword(
                    resetToken: tokenCtrl.text,
                    newPassword: newPwdCtrl.text,
                  );
                  if (!ctx.mounted) return;
                  if (ok) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("पासवर्ड बदलला! कृपया नवीन पासवर्डने लॉगिन करा.")),
                    );
                  } else {
                    setState(() => dialogError = controller.errorMessage ?? "पासवर्ड रीसेट अयशस्वी");
                  }
                }
              },
              child: Text(tokenRequested ? "पासवर्ड बदला" : "Token मिळवा"),
            ),
          ],
        ),
      ),
    );
  }
}
