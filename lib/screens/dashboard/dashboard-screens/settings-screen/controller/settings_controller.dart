// lib/controllers/settings_controller.dart
import 'package:get/get.dart';
import 'package:serviwise_admin_webapp/screens/auth/login-screen/controller/login_controller.dart';
import 'package:serviwise_admin_webapp/screens/auth/login-screen/login_screen.dart';
import 'package:serviwise_admin_webapp/utils/constants/logger.dart';

class SettingsController extends GetxController {
  final auth = Get.find<LoginController>();

  void logout() {
    Logger.info('Admin logging out');
    auth.logout();
    Logger.success('Admin logged out, navigating to LoginScreen');
    Get.offAll(() => LoginScreen());
  }
}
