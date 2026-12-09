import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/extension/responsive_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/responsive/responsive_helper.dart';
import '../../../utils/services/app_state_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/onion_bottom_nav_bar.dart';
import '../../auth/controller/auth_controller.dart';
import '../controller/profile_controller.dart';
import '../widget/profile_menu_tile_widget.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ProfileController>()) {
      Get.put(ProfileController());
    }

    final lang = AppStateService.to().currentLanguage;
    final screenTitle = lang == AppStrings.langMr
        ? "शेतकरी प्रोफाइल"
        : lang == AppStrings.langHi
            ? "किसान प्रोफ़ाइल"
            : "Profile";

    final isSmall = context.isSmallScreen;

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
        child: GetBuilder<ProfileController>(
          builder: (controller) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: ResponsiveHelper.maxCardWidth(context, defaultMax: 540.0),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.responsiveHorizontalPadding,
                      vertical: 20.0,
                    ),
                    child: Column(
                      children: [
                        // Farmer Profile Header Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.containerBorder),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.shadowColor,
                                blurRadius: 8,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // Interactive Farmer Profile Avatar (Tap to add/change photo)
                              InkWell(
                                onTap: () => _showPhotoOptionSheet(context, controller, lang),
                                borderRadius: BorderRadius.circular(50),
                                child: Stack(
                                  children: [
                                    Container(
                                      width: isSmall ? 80 : 92,
                                      height: isSmall ? 80 : 92,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.primary,
                                          width: 2.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.primary.withValues(alpha: 0.18),
                                            blurRadius: 10,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: ClipOval(
                                        child: _buildAvatarContent(controller, isSmall),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt_rounded,
                                          size: 15,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              InkWell(
                                onTap: () => _showPhotoOptionSheet(context, controller, lang),
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                                  child: Text(
                                    lang == AppStrings.langMr
                                        ? "फोटो जोडा / बदला"
                                        : lang == AppStrings.langHi
                                            ? "फ़ोटो जोड़ें / बदलें"
                                            : "Add / Change Photo",
                                    style: AppTextStyle.caption.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                controller.farmerName,
                                style: AppTextStyle.headlineMedium.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                controller.farmerMobile,
                                style: AppTextStyle.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  lang == AppStrings.langMr
                                      ? "${controller.farmLocation} · ${controller.farmAcreage} एकर"
                                      : lang == AppStrings.langHi
                                          ? "${controller.farmLocation} · ${controller.farmAcreage} एकड़"
                                          : "${controller.farmLocation} · ${controller.farmAcreage} Acres",
                                  style: AppTextStyle.caption.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 34,
                                child: OutlinedButton.icon(
                                  onPressed: () => _showEditProfileBottomSheet(context, controller, lang),
                                  icon: const Icon(Icons.edit_outlined, size: 15, color: AppColors.primary),
                                  label: Text(
                                    lang == AppStrings.langMr
                                        ? "माहिती बदला (Edit Profile)"
                                        : lang == AppStrings.langHi
                                            ? "प्रोफ़ाइल संपादित करें"
                                            : "Edit Profile",
                                    style: AppTextStyle.caption.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: AppColors.primary.withValues(alpha: 0.5)),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Menu Items
                        ProfileMenuTileWidget(
                          icon: Icons.person_outline_rounded,
                          title: lang == AppStrings.langMr
                              ? "प्रोफाइल माहिती बदला"
                              : lang == AppStrings.langHi
                                  ? "व्यक्तिगत जानकारी बदलें"
                                  : "Edit Profile Details",
                          subtitle: lang == AppStrings.langMr
                              ? "नाव, मोबाईल, पत्ता व कांदा लागवड क्षेत्र"
                              : lang == AppStrings.langHi
                                  ? "नाम, मोबाइल, स्थान और प्याज क्षेत्र"
                                  : "Name, mobile, location & onion acreage",
                          onTap: () => _showEditProfileBottomSheet(context, controller, lang),
                        ),

                        const SizedBox(height: 10),

                        ProfileMenuTileWidget(
                          icon: Icons.account_balance_wallet_rounded,
                          title: lang == AppStrings.langMr
                              ? "कांदा खर्च व खत-औषध हिशोब"
                              : lang == AppStrings.langHi
                                  ? "प्याज खर्च व खाद-दवाई हिसाब"
                                  : "Onion Crop Expense Diary",
                          subtitle: lang == AppStrings.langMr
                              ? "एकूण खर्च, खते, कीटकनाशक फवारणी व मजुरी नोंदी"
                              : lang == AppStrings.langHi
                                  ? "लागत, खाद, कीटनाशक छिड़काव व मजदूरी"
                                  : "Track total spent, fertilizers, sprays & labor",
                          onTap: () => context.go(AppRoutes.cropExpense),
                        ),

                        const SizedBox(height: 10),

                        ProfileMenuTileWidget(
                          icon: Icons.landscape_rounded,
                          title: lang == AppStrings.langMr ? "माझी शेती" : lang == AppStrings.langHi ? "मेरे खेत" : "My Farms",
                          subtitle: lang == AppStrings.langMr
                              ? "कांदा प्लॉट नोंदी व माती परीक्षण"
                              : lang == AppStrings.langHi
                                  ? "प्याज खेत रिकॉर्ड और मिट्टी डेटा"
                                  : "Manage onion plot records & soil data",
                          onTap: () => context.go(AppRoutes.myFarmDetails),
                        ),

                        const SizedBox(height: 10),

                        ProfileMenuTileWidget(
                          icon: Icons.analytics_outlined,
                          title: lang == AppStrings.langMr
                              ? "अहवाल व विश्लेषण (Analytics)"
                              : lang == AppStrings.langHi
                                  ? "रिपोर्ट और विश्लेषण"
                                  : "Reports & Analytics",
                          subtitle: lang == AppStrings.langMr
                              ? "स्कॅन आकडेवारी आणि PDF अहवाल डाउनलोड"
                              : lang == AppStrings.langHi
                                  ? "स्कैन आंकड़े और PDF रिपोर्ट डाउनलोड"
                                  : "Scan statistics, disease stats & PDF reports",
                          onTap: () => context.go(AppRoutes.reportsAnalytics),
                        ),

                        const SizedBox(height: 10),

                        ProfileMenuTileWidget(
                          icon: Icons.notifications_none_rounded,
                          title: lang == AppStrings.langMr ? "सूचना (नोटिफिकेशन्स)" : lang == AppStrings.langHi ? "अधिसूचना सेटिंग्स" : "Notifications & Reminders",
                          subtitle: lang == AppStrings.langMr
                              ? "हवामान इशारा, बाजारभाव, फवारणी वेळ"
                              : lang == AppStrings.langHi
                                  ? "मौसम चेतावनी, मंडी भाव, छिड़काव समय"
                                  : "Alerts, reminders & notification preferences",
                          onTap: () => context.go(AppRoutes.notifications),
                        ),

                        const SizedBox(height: 10),

                        ProfileMenuTileWidget(
                          icon: Icons.password_rounded,
                          title: lang == AppStrings.langMr
                              ? "पासवर्ड बदला (Change Password)"
                              : lang == AppStrings.langHi
                                  ? "पासवर्ड बदलें"
                                  : "Change Password",
                          subtitle: lang == AppStrings.langMr
                              ? "खात्याचा पासवर्ड सुरक्षितपणे अद्ययावत करा"
                              : "Update your account password",
                          onTap: () => _showChangePasswordDialog(context),
                        ),

                        const SizedBox(height: 10),

                        ProfileMenuTileWidget(
                          icon: Icons.language_rounded,
                          title: lang == AppStrings.langMr ? "भाषा बदला (Language)" : lang == AppStrings.langHi ? "भाषा बदलें" : "Language Settings",
                          subtitle: "English, मराठी, हिंदी",
                          onTap: () => context.go(AppRoutes.languageSettings),
                        ),

                        const SizedBox(height: 10),

                        ProfileMenuTileWidget(
                          icon: Icons.info_outline_rounded,
                          title: lang == AppStrings.langMr ? "OnionCare AI बद्दल" : lang == AppStrings.langHi ? "OnionCare AI के बारे में" : "About OnionCare AI",
                          subtitle: lang == AppStrings.langMr
                              ? "आवृत्ती १.०.० · शेतकरी मित्र"
                              : lang == AppStrings.langHi
                                  ? "संस्करण 1.0.0 · किसान समाधान"
                                  : "Version 1.0.0 · Smart Farmer Solution",
                          onTap: () => context.go(AppRoutes.aboutApp),
                        ),

                        const SizedBox(height: 10),

                        ProfileMenuTileWidget(
                          icon: Icons.lock_outline_rounded,
                          title: lang == AppStrings.langMr ? "गोपनीयता धोरण" : lang == AppStrings.langHi ? "गोपनीयता नीति" : "Privacy Policy",
                          subtitle: lang == AppStrings.langMr
                              ? "वापरकर्ता डेटा व सुरक्षितता अटी"
                              : lang == AppStrings.langHi
                                  ? "डेटा और कैमरा सुरक्षा शर्तें"
                                  : "User data, camera & storage safety terms",
                          onTap: () => context.go(AppRoutes.aboutApp),
                        ),

                        const SizedBox(height: 10),

                        ProfileMenuTileWidget(
                          icon: Icons.error_outline_rounded,
                          title: lang == AppStrings.langMr ? "त्रुटी व पर्याय स्थिती" : lang == AppStrings.langHi ? "त्रुटि और एज स्थितियां" : "Error & Edge States",
                          subtitle: lang == AppStrings.langMr
                              ? "पान न आढळणे, अस्पष्ट फोटो, नेटवर्क त्रुटी"
                              : lang == AppStrings.langHi
                                  ? "पत्ती न मिलना, धुंधली फोटो, नेटवर्क त्रुटि"
                                  : "No Leaf, Blurry, Low Confidence, Network errors",
                          onTap: () => context.go(AppRoutes.edgeStates),
                        ),

                        const SizedBox(height: 10),

                        ProfileMenuTileWidget(
                          icon: Icons.receipt_long_outlined,
                          title: lang == AppStrings.langMr ? "रिक्त इतिहास स्थिती" : lang == AppStrings.langHi ? "खाली इतिहास स्थिति" : "Empty History State",
                          subtitle: lang == AppStrings.langMr
                              ? "रिक्त अहवाल पूर्वावलोकन"
                              : lang == AppStrings.langHi
                                  ? "खाली रिपोर्ट पूर्वावलोकन"
                                  : "Preview Screen 19 empty report illustration",
                          onTap: () => context.go(AppRoutes.emptyHistory),
                        ),

                        const SizedBox(height: 10),

                        ProfileMenuTileWidget(
                          icon: Icons.logout_rounded,
                          title: lang == AppStrings.langMr ? "लॉगआउट" : lang == AppStrings.langHi ? "लॉग आउट" : "Logout",
                          isDestructive: true,
                          onTap: () async {
                            await AppStateService.to().clearLogin();
                            if (context.mounted) {
                              context.go(AppRoutes.login);
                            }
                          },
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
      bottomNavigationBar: const OnionBottomNavBar(currentIndex: 4),
    );
  }

  Widget _buildAvatarContent(ProfileController controller, bool isSmall) {
    if (controller.profileImagePath != null) {
      final path = controller.profileImagePath!;
      if (path.startsWith('assets/')) {
        return Image.asset(
          path,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildDefaultAvatar(isSmall),
        );
      }
      if (kIsWeb) {
        return Image.network(
          path,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildDefaultAvatar(isSmall),
        );
      }
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildDefaultAvatar(isSmall),
      );
    }

    final preset = controller.currentAvatarPreset;
    if (preset != null) {
      return Container(
        color: preset.bgColor,
        child: Center(
          child: Icon(
            preset.icon,
            size: isSmall ? 40 : 48,
            color: preset.color,
          ),
        ),
      );
    }

    return _buildDefaultAvatar(isSmall);
  }

  Widget _buildDefaultAvatar(bool isSmall) {
    return Container(
      color: AppColors.primaryContainer,
      child: Center(
        child: Icon(
          Icons.person_rounded,
          size: isSmall ? 42 : 50,
          color: AppColors.primary,
        ),
      ),
    );
  }

  void _showPhotoOptionSheet(
    BuildContext context,
    ProfileController controller,
    String lang,
  ) {
    final title = lang == AppStrings.langMr
        ? "प्रोफाइल फोटो जोडा / बदला"
        : lang == AppStrings.langHi
            ? "प्रोफ़ाइल फ़ोटो जोड़ें / बदलें"
            : "Profile Photo Options";

    final subtitle = lang == AppStrings.langMr
        ? "कॅमेरा किंवा गॅलरीमधून फोटो निवडा"
        : lang == AppStrings.langHi
            ? "कैमरा या गैलरी से फ़ोटो चुनें"
            : "Choose from Camera or Gallery";

    final cameraOption = lang == AppStrings.langMr
        ? "कॅमेरा (Camera)"
        : lang == AppStrings.langHi
            ? "कैमरा (Camera)"
            : "Camera";

    final cameraSubtitle = lang == AppStrings.langMr
        ? "कॅमेरामधून नवीन फोटो काढा"
        : lang == AppStrings.langHi
            ? "कैमरे से नया फ़ोटो लें"
            : "Take a new photo using camera";

    final galleryOption = lang == AppStrings.langMr
        ? "गॅलरी (Gallery)"
        : lang == AppStrings.langHi
            ? "गैलरी (Gallery)"
            : "Gallery";

    final gallerySubtitle = lang == AppStrings.langMr
        ? "गॅलरीमधून फोटो निवडा"
        : lang == AppStrings.langHi
            ? "गैलरी से फ़ोटो चुनें"
            : "Choose photo from gallery";

    final removeOption = lang == AppStrings.langMr
        ? "फोटो काढून टाका"
        : lang == AppStrings.langHi
            ? "फ़ोटो हटाएं"
            : "Remove Photo";

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: AppTextStyle.cardTitle.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTextStyle.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),

                // Option 1: Camera
                _buildSheetActionTile(
                  sheetContext,
                  icon: Icons.camera_alt_rounded,
                  iconColor: const Color(0xFF1B5E20),
                  bgColor: const Color(0xFFE8F5E9),
                  title: cameraOption,
                  subtitle: cameraSubtitle,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickFromCamera(context, controller, lang);
                  },
                ),

                const SizedBox(height: 12),

                // Option 2: Gallery
                _buildSheetActionTile(
                  sheetContext,
                  icon: Icons.photo_library_rounded,
                  iconColor: const Color(0xFF1565C0),
                  bgColor: const Color(0xFFE3F2FD),
                  title: galleryOption,
                  subtitle: gallerySubtitle,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickFromGallery(context, controller, lang);
                  },
                ),

                if (controller.hasCustomPhoto) ...[
                  const SizedBox(height: 12),
                  _buildSheetActionTile(
                    sheetContext,
                    icon: Icons.delete_outline_rounded,
                    iconColor: AppColors.onionRed,
                    bgColor: AppColors.onionRedLight,
                    title: removeOption,
                    subtitle: lang == AppStrings.langMr
                        ? "डीफॉल्ट प्रोफाईल आयकॉनवर परत या"
                        : lang == AppStrings.langHi
                            ? "डिफ़ॉल्ट प्रोफ़ाइल आइकन पर वापस जाएं"
                            : "Reset to default profile silhouette",
                    onTap: () {
                      Navigator.pop(sheetContext);
                      controller.removePhoto();
                      _showFeedback(context, lang, isRemoved: true);
                    },
                  ),
                ],

                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickFromCamera(
    BuildContext context,
    ProfileController controller,
    String lang,
  ) async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (image != null) {
        controller.setProfilePhoto(image.path);
        if (context.mounted) {
          _showFeedback(context, lang, isSuccess: true);
        }
      }
    } catch (_) {
      // Fallback: If hardware camera is not available on desktop/emulator,
      // fallback cleanly to photorealistic farmer profile photo
      controller.setProfilePhoto(AppImages.farmerProfile);
      if (context.mounted) {
        _showFeedback(context, lang, isSuccess: true);
      }
    }
  }

  Future<void> _pickFromGallery(
    BuildContext context,
    ProfileController controller,
    String lang,
  ) async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (image != null) {
        controller.setProfilePhoto(image.path);
        if (context.mounted) {
          _showFeedback(context, lang, isSuccess: true);
        }
      }
    } catch (_) {
      // Fallback: If gallery dialog fails or on desktop fallback,
      // allow selecting from farm photos
      if (context.mounted) {
        _showGalleryPickerSheet(context, controller, lang);
      }
    }
  }

  void _showGalleryPickerSheet(
    BuildContext context,
    ProfileController controller,
    String lang,
  ) {
    final title = lang == AppStrings.langMr
        ? "गॅलरीमधील शेत फोटो निवडा"
        : lang == AppStrings.langHi
            ? "गैलरी से खेत फोटो चुनें"
            : "Select Farm Photo";

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: AppTextStyle.cardTitle.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 14),

                ...ProfileController.samplePhotos.map((photo) {
                  final photoTitle = lang == AppStrings.langMr
                      ? photo["titleMr"]!
                      : lang == AppStrings.langHi
                          ? photo["titleHi"]!
                          : photo["titleEn"]!;

                  final isSelected = controller.profileImagePath == photo["path"]!;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primaryContainer : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.containerBorder,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          photo["path"]!,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(
                        photoTitle,
                        style: AppTextStyle.cardTitle.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
                          : const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        controller.setProfilePhoto(photo["path"]!);
                        _showFeedback(context, lang, isSuccess: true);
                      },
                    ),
                  );
                }),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSheetActionTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.containerBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyle.cardTitle.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyle.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textTertiary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _showFeedback(
    BuildContext context,
    String lang, {
    bool isSuccess = false,
    bool isRemoved = false,
  }) {
    final message = isRemoved
        ? (lang == AppStrings.langMr
            ? "प्रोफाइल फोटो काढून डीफॉल्ट आयकॉन सेट केला!"
            : lang == AppStrings.langHi
                ? "प्रोफ़ाइल फ़ोटो हटाकर डिफ़ॉल्ट आइकन सेट किया गया!"
                : "Profile photo reset to default!")
        : (lang == AppStrings.langMr
            ? "प्रोफाइल फोटो यशस्वीरीत्या बदलला!"
            : lang == AppStrings.langHi
                ? "प्रोफ़ाइल फ़ोटो सफलतापूर्वक अपडेट हो गया!"
                : "Profile photo updated successfully!");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isRemoved ? Icons.info_outline_rounded : Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: isRemoved ? const Color(0xFF424242) : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showEditProfileBottomSheet(
    BuildContext context,
    ProfileController controller,
    String lang,
  ) {
    final nameController = TextEditingController(text: controller.farmerName);
    final mobileController = TextEditingController(text: controller.farmerMobile);
    final locationController = TextEditingController(text: controller.farmLocation);
    final acreageController = TextEditingController(text: controller.farmAcreage.toString());

    final sheetTitle = lang == AppStrings.langMr
        ? "शेतकरी प्रोफाइल माहिती संपादित करा"
        : lang == AppStrings.langHi
            ? "किसान प्रोफ़ाइल विवरण संपादित करें"
            : "Edit Farmer Profile";

    final nameLabel = lang == AppStrings.langMr
        ? "शेतकऱ्याचे नाव"
        : lang == AppStrings.langHi
            ? "किसान का नाम"
            : "Farmer Name";

    final mobileLabel = lang == AppStrings.langMr
        ? "मोबाईल नंबर"
        : lang == AppStrings.langHi
            ? "मोबाइल नंबर"
            : "Mobile Number";

    final locationLabel = lang == AppStrings.langMr
        ? "गाव आणि जिल्हा"
        : lang == AppStrings.langHi
            ? "गाँव और जिला"
            : "Village & District";

    final acreageLabel = lang == AppStrings.langMr
        ? "कांदा लागवड क्षेत्र (एकर)"
        : lang == AppStrings.langHi
            ? "प्याज क्षेत्र (एकड़)"
            : "Onion Area (Acres)";

    final saveButtonText = lang == AppStrings.langMr
        ? "बदल जतन करा"
        : lang == AppStrings.langHi
            ? "बदलाव सहेजें"
            : "Save Changes";

    final cancelButtonText = lang == AppStrings.langMr
        ? "रद्द करा"
        : lang == AppStrings.langHi
            ? "रद्द करें"
            : "Cancel";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      sheetTitle,
                      style: AppTextStyle.cardTitle.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lang == AppStrings.langMr
                          ? "तुमची माहिती अपडेट करा जेणेकरून अचूक पीक सल्ला मिळेल."
                          : lang == AppStrings.langHi
                              ? "अपनी जानकारी अपडेट करें ताकि सटीक फसल सलाह मिल सके।"
                              : "Update your details to receive accurate agronomy advice.",
                      style: AppTextStyle.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 1. Farmer Name
                    _buildEditTextField(
                      controller: nameController,
                      label: nameLabel,
                      icon: Icons.person_outline_rounded,
                      keyboardType: TextInputType.name,
                    ),
                    const SizedBox(height: 12),

                    // 2. Mobile Number
                    _buildEditTextField(
                      controller: mobileController,
                      label: mobileLabel,
                      icon: Icons.phone_android_rounded,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),

                    // 3. Location / District
                    _buildEditTextField(
                      controller: locationController,
                      label: locationLabel,
                      icon: Icons.location_on_outlined,
                      keyboardType: TextInputType.text,
                    ),
                    const SizedBox(height: 12),

                    // 4. Acreage
                    _buildEditTextField(
                      controller: acreageController,
                      label: acreageLabel,
                      icon: Icons.landscape_outlined,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 20),

                    // Action Buttons (Save & Cancel)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(sheetContext),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.containerBorder),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: Text(
                              cancelButtonText,
                              style: AppTextStyle.buttonMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: () {
                              final parsedAcreage = double.tryParse(acreageController.text.trim()) ?? controller.farmAcreage;
                              controller.updateProfileDetails(
                                name: nameController.text,
                                mobile: mobileController.text,
                                location: locationController.text,
                                acreage: parsedAcreage,
                              );
                              Navigator.pop(sheetContext);

                              final successMsg = lang == AppStrings.langMr
                                  ? "प्रोफाइल माहिती यशस्वीरीत्या अद्ययावत केली!"
                                  : lang == AppStrings.langHi
                                      ? "प्रोफ़ाइल विवरण सफलतापूर्वक अपडेट किया गया!"
                                      : "Profile details updated successfully!";

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          successMsg,
                                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                        ),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: AppColors.primary,
                                  behavior: SnackBarBehavior.floating,
                                  duration: const Duration(seconds: 2),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: Text(
                              saveButtonText,
                              style: AppTextStyle.buttonMedium.copyWith(
                                color: AppColors.whiteColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEditTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required TextInputType keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.caption.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: AppTextStyle.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            isDense: true,
            prefixIcon: Icon(icon, size: 20, color: AppColors.primary),
            filled: true,
            fillColor: AppColors.textFieldGrey,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.containerBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.containerBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    String? errMsg;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text("पासवर्ड बदला (Change Password)"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: "सध्याचा पासवर्ड (Current)"),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: newCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: "नवीन पासवर्ड (New)"),
              ),
              if (errMsg != null) ...[
                const SizedBox(height: 8),
                Text(errMsg!, style: const TextStyle(color: Colors.red, fontSize: 12)),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () async {
                final auth = Get.isRegistered<AuthController>()
                    ? Get.find<AuthController>()
                    : Get.put(AuthController());
                final err = await auth.changePassword(
                  currentPassword: currentCtrl.text,
                  newPassword: newCtrl.text,
                );
                if (!ctx.mounted) return;
                if (err == null) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Password changed successfully!")),
                  );
                } else {
                  setState(() => errMsg = err);
                }
              },
              child: const Text("Update"),
            ),
          ],
        ),
      ),
    );
  }
}
