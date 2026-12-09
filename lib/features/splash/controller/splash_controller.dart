import 'package:get/get.dart';

class SplashController extends GetxController {
  bool isInitialized = false;

  @override
  void onInit() {
    super.onInit();
    _startTimer();
  }

  void _startTimer() async {
    await Future.delayed(const Duration(milliseconds: 2000));
    isInitialized = true;
    update();
  }
}
