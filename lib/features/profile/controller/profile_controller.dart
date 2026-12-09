import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/services/app_state_service.dart';
import '../../home/controller/home_controller.dart';

class FarmerAvatarPreset {
  final String id;
  final IconData icon;
  final String titleMr;
  final String titleHi;
  final String titleEn;
  final Color color;
  final Color bgColor;

  const FarmerAvatarPreset({
    required this.id,
    required this.icon,
    required this.titleMr,
    required this.titleHi,
    required this.titleEn,
    required this.color,
    required this.bgColor,
  });

  String getTitle(String lang) {
    if (lang == 'mr') return titleMr;
    if (lang == 'hi') return titleHi;
    return titleEn;
  }
}

class ProfileController extends GetxController {
  String farmerName = "Rohan Tormal";
  String farmerMobile = "+91 98765 43210";
  String farmLocation = "Dindori, Nashik";
  double farmAcreage = 4.5;
  String? primaryFarmId;
  late String selectedLanguage;
  String? profileImagePath;
  String? selectedAvatarId;
  bool isSyncing = false;

  static const List<FarmerAvatarPreset> avatarPresets = [
    FarmerAvatarPreset(
      id: "farmer_1",
      icon: Icons.agriculture_rounded,
      titleMr: "प्रगतिशील शेतकरी",
      titleHi: "प्रगतिशील किसान",
      titleEn: "Progressive Farmer",
      color: Color(0xFF1B5E20),
      bgColor: Color(0xFFE8F5E9),
    ),
    FarmerAvatarPreset(
      id: "farmer_2",
      icon: Icons.eco_rounded,
      titleMr: "कांदा बागायतदार",
      titleHi: "प्याज उत्पादक",
      titleEn: "Onion Cultivator",
      color: Color(0xFF2E7D32),
      bgColor: Color(0xFFC8E6C9),
    ),
    FarmerAvatarPreset(
      id: "farmer_3",
      icon: Icons.yard_rounded,
      titleMr: "आधुनिक शेतकरी",
      titleHi: "आधुनिक किसान",
      titleEn: "Modern Farmer",
      color: Color(0xFF00796B),
      bgColor: Color(0xFFE0F2F1),
    ),
    FarmerAvatarPreset(
      id: "farmer_4",
      icon: Icons.grass_rounded,
      titleMr: "सेंद्रिय शेतकरी",
      titleHi: "जैविक किसान",
      titleEn: "Organic Farmer",
      color: Color(0xFF558B2F),
      bgColor: Color(0xFFF1F8E9),
    ),
    FarmerAvatarPreset(
      id: "farmer_5",
      icon: Icons.nature_people_rounded,
      titleMr: "कांदा तज्ज्ञ",
      titleHi: "प्याज विशेषज्ञ",
      titleEn: "Crop Specialist",
      color: Color(0xFFE65100),
      bgColor: Color(0xFFFFF3E0),
    ),
    FarmerAvatarPreset(
      id: "farmer_6",
      icon: Icons.military_tech_rounded,
      titleMr: "आदर्श शेतकरी",
      titleHi: "आदर्श किसान",
      titleEn: "Model Farmer",
      color: Color(0xFF6A1B9A),
      bgColor: Color(0xFFF3E5F5),
    ),
  ];

  static const List<Map<String, String>> samplePhotos = [
    {
      "path": AppImages.farmerProfile,
      "titleMr": "शेतकरी पोर्ट्रेट (पगडी)",
      "titleHi": "किसान पोर्ट्रेट (पगड़ी)",
      "titleEn": "Farmer Portrait (Pheta)",
    },
    {
      "path": AppImages.onionFieldBanner,
      "titleMr": "हिरवे कांदा शेत",
      "titleHi": "हरा प्याज खेत",
      "titleEn": "Lush Onion Field",
    },
    {
      "path": AppImages.seedlingSprout,
      "titleMr": "कांदा रोपटे",
      "titleHi": "प्याज अंकुर",
      "titleEn": "Healthy Sprout",
    },
  ];

  @override
  void onInit() {
    super.onInit();
    selectedLanguage = Get.isRegistered<AppStateService>()
        ? AppStateService.to().currentLanguage
        : AppStrings.langEn;
    _loadSavedProfile();
    if (AppStateService.to().hasValidSession) {
      syncFromBackend();
    }
  }

  void _loadSavedProfile() {
    if (AppStateService.isStorageInitialized) {
      try {
        final box = GetStorage();
        farmerName = box.read(LocalStorageKeyStrings.farmerName) ?? farmerName;
        farmerMobile = box.read(LocalStorageKeyStrings.farmerMobile) ?? farmerMobile;
        farmLocation = box.read(LocalStorageKeyStrings.farmLocation) ?? farmLocation;
        farmAcreage =
            (box.read(LocalStorageKeyStrings.farmAcreage) as num?)?.toDouble() ?? farmAcreage;
        primaryFarmId = box.read(LocalStorageKeyStrings.primaryFarmId);
        profileImagePath = box.read(LocalStorageKeyStrings.profilePhoto);
        selectedAvatarId = box.read(LocalStorageKeyStrings.avatarId);
      } catch (_) {}
    }
  }

  Future<void> syncFromBackend() async {
    if (!AppStateService.to().hasValidSession || !getIt.isRegistered<NetworkService>()) {
      return;
    }
    final network = getIt<NetworkService>();
    isSyncing = true;
    try {
      final profileResp = await network.getRequest(EndPoint.userProfile);
      if (profileResp is Map && profileResp['data'] is Map) {
        final p = profileResp['data'] as Map;
        if (p['full_name'] != null) farmerName = p['full_name'].toString();
        if (p['mobile_number'] != null) farmerMobile = p['mobile_number'].toString();
        final lang = p['preferred_language']?.toString();
        if (lang != null) {
          selectedLanguage = AppStateService.fromBackendLanguage(lang);
        }
      }

      final farmResp = await network.getRequest(
        EndPoint.farms,
        queryParameters: {'page': 1, 'limit': 1},
      );
      if (farmResp is Map && farmResp['data'] is Map) {
        final items = farmResp['data']['items'];
        if (items is List && items.isNotEmpty && items.first is Map) {
          final f = items.first as Map;
          primaryFarmId = f['id']?.toString();
          if (f['location'] != null && f['location'].toString().trim().isNotEmpty) {
            farmLocation = f['location'].toString();
          }
          if (f['area'] is num) {
            farmAcreage = (f['area'] as num).toDouble();
          }
          await AppStateService.to().setPrimaryFarmId(primaryFarmId);
        }
      }

      if (AppStateService.isStorageInitialized) {
        final box = GetStorage();
        await box.write(LocalStorageKeyStrings.farmerName, farmerName);
        await box.write(LocalStorageKeyStrings.farmerMobile, farmerMobile);
        await box.write(LocalStorageKeyStrings.farmLocation, farmLocation);
        await box.write(LocalStorageKeyStrings.farmAcreage, farmAcreage);
      }
      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().update(['home_header']);
      }
    } catch (_) {
    } finally {
      isSyncing = false;
      update();
    }
  }

  Future<void> updateProfileDetails({
    required String name,
    required String mobile,
    required String location,
    required double acreage,
  }) async {
    farmerName = name.trim().isEmpty ? farmerName : name.trim();
    farmerMobile = mobile.trim().isEmpty ? farmerMobile : mobile.trim();
    farmLocation = location.trim().isEmpty ? farmLocation : location.trim();
    farmAcreage = acreage <= 0 ? farmAcreage : acreage;

    if (AppStateService.isStorageInitialized) {
      try {
        final box = GetStorage();
        await box.write(LocalStorageKeyStrings.farmerName, farmerName);
        await box.write(LocalStorageKeyStrings.farmerMobile, farmerMobile);
        await box.write(LocalStorageKeyStrings.farmLocation, farmLocation);
        await box.write(LocalStorageKeyStrings.farmAcreage, farmAcreage);
      } catch (_) {}
    }

    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().update(['home_header']);
    }
    update();

    if (AppStateService.to().hasValidSession && getIt.isRegistered<NetworkService>()) {
      final network = getIt<NetworkService>();
      try {
        await network.putRequest(
          EndPoint.userProfile,
          body: {
            'full_name': farmerName,
            'preferred_language': AppStateService.toBackendLanguage(selectedLanguage),
          },
        );
        final farmBody = {
          'farm_name': '$farmerName Farm',
          'location': farmLocation,
          'area': farmAcreage,
          'area_unit': 'acre',
        };
        if (primaryFarmId != null && primaryFarmId!.isNotEmpty) {
          await network.putRequest(EndPoint.farmById(primaryFarmId!), body: farmBody);
        } else {
          final created = await network.postRequest(EndPoint.farms, body: farmBody);
          if (created is Map && created['data'] is Map && created['data']['id'] != null) {
            primaryFarmId = created['data']['id'].toString();
            await AppStateService.to().setPrimaryFarmId(primaryFarmId);
          }
        }
      } catch (_) {}
    }
  }

  bool get hasCustomPhoto => profileImagePath != null || selectedAvatarId != null;

  FarmerAvatarPreset? get currentAvatarPreset {
    if (selectedAvatarId == null) return null;
    return avatarPresets.firstWhereOrNull((a) => a.id == selectedAvatarId);
  }

  void setProfilePhoto(String path) {
    profileImagePath = path;
    selectedAvatarId = null;
    if (AppStateService.isStorageInitialized) {
      try {
        GetStorage().write(LocalStorageKeyStrings.profilePhoto, path);
        GetStorage().remove(LocalStorageKeyStrings.avatarId);
      } catch (_) {}
    }
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().update(['home_header']);
    }
    update();
  }

  void setAvatar(String avatarId) {
    selectedAvatarId = avatarId;
    profileImagePath = null;
    if (AppStateService.isStorageInitialized) {
      try {
        GetStorage().write(LocalStorageKeyStrings.avatarId, avatarId);
        GetStorage().remove(LocalStorageKeyStrings.profilePhoto);
      } catch (_) {}
    }
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().update(['home_header']);
    }
    update();
  }

  void removePhoto() {
    profileImagePath = null;
    selectedAvatarId = null;
    if (AppStateService.isStorageInitialized) {
      try {
        GetStorage().remove(LocalStorageKeyStrings.profilePhoto);
        GetStorage().remove(LocalStorageKeyStrings.avatarId);
      } catch (_) {}
    }
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().update(['home_header']);
    }
    update();
  }

  void updateLanguage(String lang) {
    selectedLanguage = lang;
    AppStateService.to().changeLanguage(lang);
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().changeLanguage(lang);
    }
    update();
  }
}
