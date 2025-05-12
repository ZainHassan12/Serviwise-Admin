// lib/controllers/login_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:serviwise_admin_webapp/screens/dashboard/dashboard_screen.dart';
import 'package:serviwise_admin_webapp/utils/constants/logger.dart';

class LoginController extends GetxController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final RxBool isPasswordVisible = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isLoggedIn = false.obs;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
    Logger.info('Password visibility: ${isPasswordVisible.value}');
  }

  void login() {
    errorMessage.value = '';
    Logger.info('Login attempt: ${usernameController.text}');
    if (!formKey.currentState!.validate()) {
      Logger.error('Validation failed');
      return;
    }
    if (usernameController.text == 'admin' && passwordController.text == 'admin') {
      isLoggedIn.value = true;
      Logger.success('Login successful');
      Get.offAll(() => const DashboardScreen());
    } else {
      errorMessage.value = 'Invalid username or password';
      Logger.error('Login failed');
    }
  }

  void logout() {
    isLoggedIn.value = false;
    Logger.info('Logged out');
    Get.offAll(() => throw UnimplementedError());
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    Logger.info('LoginController disposed');
    super.onClose();
  }
}
