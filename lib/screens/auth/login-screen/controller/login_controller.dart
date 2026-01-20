// lib/controllers/login_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:serviwise_admin_webapp/screens/dashboard/dashboard_screen.dart';
import 'package:serviwise_admin_webapp/utils/constants/logger.dart';

class LoginController extends GetxController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final RxBool isPasswordVisible = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isLoggedIn = false.obs;
  final RxBool isLoading = false.obs;

  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
    Logger.info('Password visibility: ${isPasswordVisible.value}');
  }

  Future<void> login() async {
    errorMessage.value = '';
    isLoading.value = true;
    Logger.info('Login attempt: ${usernameController.text}');

    if (!formKey.currentState!.validate()) {
      Logger.error('Validation failed');
      isLoading.value = false;
      return;
    }

    try {
      // Query the admin collection for matching username and password
      QuerySnapshot adminSnapshot =
          await _firestore
              .collection('admin')
              .where('username', isEqualTo: usernameController.text.trim())
              .where('password', isEqualTo: passwordController.text.trim())
              .limit(1)
              .get();

      if (adminSnapshot.docs.isNotEmpty) {
        // Login successful
        isLoggedIn.value = true;
        Logger.success('Login successful for user: ${usernameController.text}');

        // Clear form fields
        usernameController.clear();
        passwordController.clear();

        // Navigate to dashboard
        Get.offAll(() => const DashboardScreen());
      } else {
        // Check if username exists but password is wrong
        QuerySnapshot usernameCheck =
            await _firestore
                .collection('admin')
                .where('username', isEqualTo: usernameController.text.trim())
                .limit(1)
                .get();

        if (usernameCheck.docs.isNotEmpty) {
          errorMessage.value = 'Invalid password';
          Logger.error('Invalid password for user: ${usernameController.text}');
        } else {
          errorMessage.value = 'Invalid username or password';
          Logger.error('User not found: ${usernameController.text}');
        }
      }
    } catch (e) {
      errorMessage.value = 'Login failed. Please try again.';
      Logger.error('Firestore error during login: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void logout() {
    isLoggedIn.value = false;
    usernameController.clear();
    passwordController.clear();
    errorMessage.value = '';
    Logger.info('Logged out');
    // Navigate to login screen - replace with your actual login screen
    // Get.offAll(() => const LoginScreen());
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
