// lib/controllers/dashboard_controller.dart
import 'package:get/get.dart';
import 'package:serviwise_admin_webapp/utils/constants/logger.dart';

class DashboardController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void changeScreen(int index) {
    Logger.info('Changing dashboard screen from $currentIndex to $index');
    currentIndex.value = index;
    Logger.success('Dashboard screen changed to $index');
  }
}
