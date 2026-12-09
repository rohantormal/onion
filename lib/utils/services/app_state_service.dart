import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../constants/app_strings/app_strings.dart';
import '../constants/app_strings/local_storage_key_strings.dart';
import '../dependency_locator.dart';
import '../networks/end_point.dart';
import '../networks/network_service.dart';

class AppStateService extends GetxController {
  static bool isStorageInitialized = false;

  bool isLoggedIn = false;
  String? userId;
  String? accessToken;
  String? refreshToken;
  String? primaryFarmId;
  String currentLanguage = AppStrings.langEn;

  bool get hasValidSession =>
      isLoggedIn && accessToken != null && accessToken!.isNotEmpty;

  static String toBackendLanguage(String langCode) {
    switch (langCode.toLowerCase()) {
      case 'mr':
      case 'marathi':
        return 'Marathi';
      case 'hi':
      case 'hindi':
        return 'Hindi';
      default:
        return 'English';
    }
  }

  static String fromBackendLanguage(String? backendName) {
    switch ((backendName ?? '').trim().toLowerCase()) {
      case 'marathi':
      case 'mr':
        return AppStrings.langMr;
      case 'hindi':
      case 'hi':
        return AppStrings.langHi;
      default:
        return AppStrings.langEn;
    }
  }

  @override
  void onInit() {
    fetchFromLocalStorage();
    super.onInit();
  }

  void fetchFromLocalStorage() {
    if (!isStorageInitialized) {
      isLoggedIn = false;
      accessToken = null;
      refreshToken = null;
      userId = null;
      primaryFarmId = null;
      currentLanguage = AppStrings.langEn;
      update();
      return;
    }
    try {
      final box = GetStorage();
      accessToken = box.read<String>(LocalStorageKeyStrings.accessToken);
      refreshToken = box.read<String>(LocalStorageKeyStrings.refreshToken);
      userId = box.read<String>(LocalStorageKeyStrings.userId);
      primaryFarmId = box.read<String>(LocalStorageKeyStrings.primaryFarmId);
      isLoggedIn = (box.read<bool>(LocalStorageKeyStrings.isLogin) ?? false) &&
          (accessToken != null && accessToken!.isNotEmpty);
      currentLanguage =
          box.read<String>(LocalStorageKeyStrings.selectedLanguage) ?? AppStrings.langEn;
    } catch (_) {
      isLoggedIn = false;
      currentLanguage = AppStrings.langEn;
    }
    update();
  }

  Future<void> saveAuthSession({
    required String accessToken,
    required String refreshToken,
    required Map<String, dynamic> user,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
    userId = user['id']?.toString();
    isLoggedIn = accessToken.isNotEmpty;

    final backendLang = user['preferred_language']?.toString();
    if (backendLang != null && backendLang.isNotEmpty) {
      currentLanguage = fromBackendLanguage(backendLang);
    }

    if (isStorageInitialized) {
      try {
        final box = GetStorage();
        await box.write(LocalStorageKeyStrings.isLogin, true);
        await box.write(LocalStorageKeyStrings.accessToken, accessToken);
        await box.write(LocalStorageKeyStrings.refreshToken, refreshToken);
        await box.write(LocalStorageKeyStrings.selectedLanguage, currentLanguage);
        if (userId != null) {
          await box.write(LocalStorageKeyStrings.userId, userId);
        }
        if (user['full_name'] != null) {
          await box.write(LocalStorageKeyStrings.farmerName, user['full_name'].toString());
        }
        if (user['mobile_number'] != null) {
          await box.write(
              LocalStorageKeyStrings.farmerMobile, user['mobile_number'].toString());
        }
        if (user['email'] != null) {
          await box.write(LocalStorageKeyStrings.userEmail, user['email'].toString());
        }
        if (user['role'] != null) {
          await box.write(LocalStorageKeyStrings.userRole, user['role'].toString());
        }
      } catch (_) {}
    }

    if (getIt.isRegistered<NetworkService>()) {
      getIt<NetworkService>().updateAuthToken(accessToken);
    }
    update();
  }

  Future<void> setPrimaryFarmId(String? farmId) async {
    primaryFarmId = farmId;
    if (isStorageInitialized) {
      try {
        final box = GetStorage();
        if (farmId == null || farmId.isEmpty) {
          await box.remove(LocalStorageKeyStrings.primaryFarmId);
        } else {
          await box.write(LocalStorageKeyStrings.primaryFarmId, farmId);
        }
      } catch (_) {}
    }
  }

  void changeLanguage(String langCode) {
    currentLanguage = langCode;
    if (isStorageInitialized) {
      try {
        GetStorage().write(LocalStorageKeyStrings.selectedLanguage, langCode);
      } catch (_) {}
    }
    update();

    if (hasValidSession && getIt.isRegistered<NetworkService>()) {
      getIt<NetworkService>()
          .putRequest(
            EndPoint.userLanguage,
            body: {'preferred_language': toBackendLanguage(langCode)},
          )
          .catchError((_) => null);
    }
  }

  Future<void> clearLogin() async {
    final activeRefresh = refreshToken;
    if (hasValidSession && getIt.isRegistered<NetworkService>()) {
      try {
        await getIt<NetworkService>().postRequest(
          EndPoint.logout,
          body: activeRefresh != null ? {'refresh_token': activeRefresh} : {},
          unauthorizedFallback: true,
        );
      } catch (_) {}
    }

    if (isStorageInitialized) {
      try {
        final box = GetStorage();
        await box.remove(LocalStorageKeyStrings.isLogin);
        await box.remove(LocalStorageKeyStrings.accessToken);
        await box.remove(LocalStorageKeyStrings.refreshToken);
        await box.remove(LocalStorageKeyStrings.userId);
        await box.remove(LocalStorageKeyStrings.userRole);
        await box.remove(LocalStorageKeyStrings.userEmail);
        await box.remove(LocalStorageKeyStrings.primaryFarmId);
      } catch (_) {}
    }
    isLoggedIn = false;
    userId = null;
    accessToken = null;
    refreshToken = null;
    primaryFarmId = null;
    if (getIt.isRegistered<NetworkService>()) {
      getIt<NetworkService>().updateAuthToken('');
    }
    update();
  }

  static AppStateService to() {
    if (!Get.isRegistered<AppStateService>()) {
      Get.put(AppStateService());
    }
    return Get.find<AppStateService>();
  }
}
