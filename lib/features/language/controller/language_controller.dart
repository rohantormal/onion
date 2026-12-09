import 'package:get/get.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/services/app_state_service.dart';
import '../../home/controller/home_controller.dart';

class LanguageController extends GetxController {
  String selectedLanguage = AppStrings.langMr;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<AppStateService>()) {
      selectedLanguage = AppStateService.to().currentLanguage;
    }
  }

  void setLanguage(String code) {
    selectedLanguage = code;
    AppStateService.to().changeLanguage(code);
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().changeLanguage(code);
    }
    update();
  }
}
