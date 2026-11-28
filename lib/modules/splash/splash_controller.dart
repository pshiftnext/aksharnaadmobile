import 'package:get/get.dart';
import '../../routes/app_routes.dart';

class SplashController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    // Give the splash animation time to play before navigating.
    Future.delayed(const Duration(milliseconds: 2800), () {
      Get.offAllNamed(Routes.homeScreen);
    });
  }
}
