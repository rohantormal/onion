import 'package:get/get.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/services/app_state_service.dart';
import '../../profile/controller/profile_controller.dart';

class AuthController extends GetxController {
  bool isSignUpMode = false; // false = Sign In, true = Sign Up
  String name = "";
  String mobileNumber = "";
  String password = "";
  bool isPasswordVisible = false;
  bool isLoading = false;
  String? errorMessage;

  final NetworkService _network = getIt<NetworkService>();

  void toggleAuthMode() {
    isSignUpMode = !isSignUpMode;
    errorMessage = null;
    update();
  }

  void setMode(bool isSignUp) {
    isSignUpMode = isSignUp;
    errorMessage = null;
    update();
  }

  void setName(String val) {
    name = val;
    if (errorMessage != null) {
      errorMessage = null;
      update();
    }
  }

  void setMobileNumber(String val) {
    mobileNumber = val;
    if (errorMessage != null) {
      errorMessage = null;
      update();
    }
  }

  void setPassword(String val) {
    password = val;
    if (errorMessage != null) {
      errorMessage = null;
      update();
    }
  }

  void togglePasswordVisibility() {
    isPasswordVisible = !isPasswordVisible;
    update();
  }

  Future<bool> submit() async {
    if (isSignUpMode) {
      return await signUp();
    } else {
      return await signIn();
    }
  }

  String _normalizeIdentifier(String input) {
    final trimmed = input.trim();
    if (trimmed.contains('@')) return trimmed.toLowerCase();
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 12 && digits.startsWith('91')) {
      return '+$digits';
    }
    return digits;
  }

  Future<void> _handleAuthSuccess(Map<String, dynamic> payload) async {
    final data = payload['data'] is Map<String, dynamic>
        ? payload['data'] as Map<String, dynamic>
        : payload;
    final accessToken = data['access_token']?.toString() ?? '';
    final refreshToken = data['refresh_token']?.toString() ?? '';
    final userMap = data['user'] is Map<String, dynamic>
        ? data['user'] as Map<String, dynamic>
        : <String, dynamic>{};

    await AppStateService.to().saveAuthSession(
      accessToken: accessToken,
      refreshToken: refreshToken,
      user: userMap,
    );

    if (Get.isRegistered<ProfileController>()) {
      await Get.find<ProfileController>().syncFromBackend();
    }
  }

  // ==========================================
  // 1. SIGN IN (लॉगिन)
  // ==========================================
  Future<bool> signIn() async {
    final cleanMobile = mobileNumber.trim();
    final cleanPassword = password;

    if (cleanMobile.isEmpty) {
      errorMessage = "कृपया मोबाईल नंबर किंवा ईमेल टाका (Please enter mobile number or email)";
      update();
      return false;
    }

    final isEmail = cleanMobile.contains('@');
    if (!isEmail) {
      final digits = cleanMobile.replaceAll(RegExp(r'\D'), '');
      if (!(digits.length == 10 || (digits.length == 12 && digits.startsWith('91')))) {
        errorMessage =
            "कृपया १० अंकी वैध मोबाईल नंबर टाका (Please enter a valid 10-digit mobile number)";
        update();
        return false;
      }
    }

    if (cleanPassword.isEmpty) {
      errorMessage = "कृपया पासवर्ड टाका (Please enter password)";
      update();
      return false;
    }

    isLoading = true;
    errorMessage = null;
    update();

    try {
      final resp = await _network.postRequest(
        EndPoint.login,
        body: {
          'identifier': _normalizeIdentifier(cleanMobile),
          'password': cleanPassword,
        },
        unauthorizedFallback: true,
      );
      if (resp is Map<String, dynamic> && resp['success'] == true) {
        // Register returns UserPublic; automatically exchange credentials for JWT tokens
        final loginResp = await _network.postRequest(
          EndPoint.login,
          body: {
            'identifier': _normalizeIdentifier(cleanMobile),
            'password': cleanPassword,
          },
          unauthorizedFallback: true,
        );
        if (loginResp is Map<String, dynamic> && loginResp['success'] == true) {
          await _handleAuthSuccess(loginResp);
          isLoading = false;
          update();
          return true;
        }
      }
      errorMessage = resp is Map ? (resp['message']?.toString() ?? 'Login failed') : 'Login failed';
    } catch (e) {
      errorMessage = NetworkService.extractErrorMessage(
        e,
        fallback: "लॉगिन अयशस्वी. कृपया माहिती तपासा (Login failed)",
      );
    }

    isLoading = false;
    update();
    return false;
  }

  // ==========================================
  // 2. SIGN UP (नवीन नोंदणी)
  // ==========================================
  Future<bool> signUp() async {
    final cleanName = name.trim();
    final cleanMobile = mobileNumber.trim();
    final cleanPassword = password;

    if (cleanName.length < 2) {
      errorMessage =
          "कृपया शेतकऱ्याचे पूर्ण नाव टाका (Please enter farmer name, min 2 characters)";
      update();
      return false;
    }

    final digits = cleanMobile.replaceAll(RegExp(r'\D'), '');
    if (!(digits.length == 10 || (digits.length == 12 && digits.startsWith('91')))) {
      errorMessage =
          "कृपया १० अंकी वैध मोबाईल नंबर टाका (Please enter a valid 10-digit mobile number)";
      update();
      return false;
    }

    if (cleanPassword.length < 8) {
      errorMessage =
          "पासवर्ड किमान ८ अक्षरांचा असावा (मोठे/छोटे अक्षर, अंक व चिन्ह उदा. Farmer@123)";
      update();
      return false;
    }

    isLoading = true;
    errorMessage = null;
    update();

    try {
      final langName = AppStateService.toBackendLanguage(AppStateService.to().currentLanguage);
      final resp = await _network.postRequest(
        EndPoint.register,
        body: {
          'full_name': cleanName,
          'mobile_number': _normalizeIdentifier(cleanMobile),
          'password': cleanPassword,
          'preferred_language': langName,
        },
        unauthorizedFallback: true,
      );

      if (resp is Map<String, dynamic> && resp['success'] == true) {
        // Register returns UserPublic; automatically exchange credentials for JWT tokens
        final loginResp = await _network.postRequest(
          EndPoint.login,
          body: {
            'identifier': _normalizeIdentifier(cleanMobile),
            'password': cleanPassword,
          },
          unauthorizedFallback: true,
        );
        if (loginResp is Map<String, dynamic> && loginResp['success'] == true) {
          await _handleAuthSuccess(loginResp);
          isLoading = false;
          update();
          return true;
        }
      }
      errorMessage =
          resp is Map ? (resp['message']?.toString() ?? 'Registration failed') : 'Registration failed';
    } catch (e) {
      errorMessage = NetworkService.extractErrorMessage(
        e,
        fallback: "नोंदणी अयशस्वी. कृपया पुन्हा प्रयत्न करा (Registration failed)",
      );
    }

    isLoading = false;
    update();
    return false;
  }

  Future<bool> login() async => await submit();

  // ==========================================
  // 3. FORGOT / RESET / CHANGE PASSWORD
  // ==========================================
  Future<Map<String, dynamic>?> forgotPassword(String identifier) async {
    final cleanId = _normalizeIdentifier(identifier);
    if (cleanId.isEmpty) {
      errorMessage = "कृपया मोबाईल नंबर किंवा ईमेल टाका";
      update();
      return null;
    }
    try {
      final resp = await _network.postRequest(
        EndPoint.forgotPassword,
        body: {'identifier': cleanId},
        unauthorizedFallback: true,
      );
      if (resp is Map<String, dynamic>) return resp;
    } catch (e) {
      errorMessage = NetworkService.extractErrorMessage(e);
      update();
    }
    return null;
  }

  Future<bool> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    try {
      final resp = await _network.postRequest(
        EndPoint.resetPassword,
        body: {
          'reset_token': resetToken.trim(),
          'new_password': newPassword,
        },
        unauthorizedFallback: true,
      );
      return resp is Map && resp['success'] == true;
    } catch (e) {
      errorMessage = NetworkService.extractErrorMessage(e);
      update();
      return false;
    }
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final resp = await _network.postRequest(
        EndPoint.changePassword,
        body: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );
      if (resp is Map && resp['success'] == true) {
        return null;
      }
      return resp is Map ? (resp['message']?.toString() ?? 'Password update failed') : 'Failed';
    } catch (e) {
      return NetworkService.extractErrorMessage(e);
    }
  }
}
