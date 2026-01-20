import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:serviwise_admin_webapp/screens/auth/login-screen/controller/login_controller.dart';
import 'package:serviwise_admin_webapp/screens/auth/login-screen/login_screen.dart';
import 'package:serviwise_admin_webapp/utils/constants/logger.dart';

class SettingsController extends GetxController {
  final auth = Get.find<LoginController>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Loading states
  final RxBool isChangingPassword = false.obs;
  final RxBool isLoadingHistory = false.obs;
  final RxBool isVerifyingPassword = false.obs;

  void logout() {
    Get.defaultDialog(
      title: 'Confirm Logout',
      titleStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      middleText: 'Are you sure you want to logout?',
      middleTextStyle: TextStyle(fontSize: 14),
      backgroundColor: Colors.white,
      radius: 12,
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: Text('Cancel', style: TextStyle(color: Colors.grey[600])),
        ),
        ElevatedButton(
          onPressed: () {
            Get.back();
            Logger.info('Admin logging out');
            auth.logout();
            Logger.success('Admin logged out, navigating to LoginScreen');
            Get.offAll(() => LoginScreen());
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text('Logout'),
        ),
      ],
    );
  }

  void showChangePasswordDialog() {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    RxBool showCurrentPassword = false.obs;
    RxBool showNewPassword = false.obs;
    RxBool showConfirmPassword = false.obs;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 500,
          padding: EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lock_outline, color: Colors.blue[700]),
                    SizedBox(width: 8),
                    Text(
                      'Change Password',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    Spacer(),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: Icon(Icons.close, color: Colors.grey[600]),
                    ),
                  ],
                ),
                SizedBox(height: 24),

                // Current Password
                Obx(
                  () => TextFormField(
                    controller: currentPasswordController,
                    obscureText: !showCurrentPassword.value,
                    decoration: InputDecoration(
                      labelText: 'Current Password',
                      prefixIcon: Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          showCurrentPassword.value
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () => showCurrentPassword.toggle(),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter current password';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 16),

                // New Password
                Obx(
                  () => TextFormField(
                    controller: newPasswordController,
                    obscureText: !showNewPassword.value,
                    decoration: InputDecoration(
                      labelText: 'New Password',
                      prefixIcon: Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                          showNewPassword.value
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () => showNewPassword.toggle(),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter new password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      if (value == currentPasswordController.text) {
                        return 'New password cannot be same as current password';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 16),

                // Confirm Password
                Obx(
                  () => TextFormField(
                    controller: confirmPasswordController,
                    obscureText: !showConfirmPassword.value,
                    decoration: InputDecoration(
                      labelText: 'Confirm Password',
                      prefixIcon: Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                          showConfirmPassword.value
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () => showConfirmPassword.toggle(),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please confirm password';
                      }
                      if (value != newPasswordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 24),

                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text(
                        'Cancel',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                    SizedBox(width: 12),
                    Obx(
                      () => ElevatedButton(
                        onPressed:
                            isChangingPassword.value
                                ? null
                                : () {
                                  if (formKey.currentState!.validate()) {
                                    changePassword(
                                      currentPasswordController.text,
                                      newPasswordController.text,
                                    );
                                  }
                                },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        child:
                            isChangingPassword.value
                                ? SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                : Text('Change Password'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    isChangingPassword.value = true;

    try {
      // Get current username from auth controller
      String currentUsername =
          auth.usernameController.text.isNotEmpty
              ? auth.usernameController.text
              : await getCurrentUsername();

      // Verify current password
      QuerySnapshot adminQuery =
          await _firestore
              .collection('admin')
              .where('username', isEqualTo: currentUsername)
              .where('password', isEqualTo: currentPassword)
              .limit(1)
              .get();

      if (adminQuery.docs.isEmpty) {
        Get.snackbar(
          'Error',
          'Current password is incorrect',
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
          snackPosition: SnackPosition.TOP,
        );
        return;
      }

      String docId = adminQuery.docs.first.id;

      // Update password in admin collection
      await _firestore.collection('admin').doc(docId).update({
        'password': newPassword,
      });

      // Add to password change history
      await _firestore
          .collection('admin')
          .doc(docId)
          .collection('password_change_history')
          .add({
            'previous_password': currentPassword,
            'new_password': newPassword,
            'timestamp': FieldValue.serverTimestamp(),
            'changed_by': currentUsername,
          });

      Get.back(); // Close dialog

      Get.snackbar(
        'Success',
        'Password changed successfully',
        backgroundColor: Colors.green[100],
        colorText: Colors.green[800],
        snackPosition: SnackPosition.TOP,
      );

      Logger.success('Password changed for user: $currentUsername');
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to change password. Please try again.',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
        snackPosition: SnackPosition.TOP,
      );
      Logger.error('Error changing password: $e');
    } finally {
      isChangingPassword.value = false;
    }
  }

  Future<String> getCurrentUsername() async {
    try {
      // If we can't get from controller, get the first admin user
      QuerySnapshot adminQuery =
          await _firestore.collection('admin').limit(1).get();
      if (adminQuery.docs.isNotEmpty) {
        return adminQuery.docs.first.get('username') ?? 'admin';
      }
    } catch (e) {
      Logger.error('Error getting current username: $e');
    }
    return 'admin'; // fallback
  }

  void showPasswordHistory() {
    final passwordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    RxBool showPassword = false.obs;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 400,
          padding: EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(Icons.security, color: Colors.blue[700]),
                    SizedBox(width: 8),
                    Text(
                      'Verify Identity',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    Spacer(),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: Icon(Icons.close, color: Colors.grey[600]),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Text(
                  'Please enter your password to view password history',
                  style: TextStyle(color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24),

                Obx(
                  () => TextFormField(
                    controller: passwordController,
                    obscureText: !showPassword.value,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          showPassword.value
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () => showPassword.toggle(),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text(
                        'Cancel',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                    SizedBox(width: 12),
                    Obx(
                      () => ElevatedButton(
                        onPressed:
                            isVerifyingPassword.value
                                ? null
                                : () {
                                  if (formKey.currentState!.validate()) {
                                    verifyPasswordAndShowHistory(
                                      passwordController.text,
                                    );
                                  }
                                },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        child:
                            isVerifyingPassword.value
                                ? SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                : Text('Verify'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> verifyPasswordAndShowHistory(String password) async {
    isVerifyingPassword.value = true;

    try {
      String currentUsername = await getCurrentUsername();

      // Verify password
      QuerySnapshot adminQuery =
          await _firestore
              .collection('admin')
              .where('username', isEqualTo: currentUsername)
              .where('password', isEqualTo: password)
              .limit(1)
              .get();

      if (adminQuery.docs.isEmpty) {
        Get.snackbar(
          'Error',
          'Wrong password',
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
          snackPosition: SnackPosition.TOP,
        );
        return;
      }

      Get.back(); // Close verification dialog
      await _showPasswordHistoryDialog(adminQuery.docs.first.id);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Verification failed. Please try again.',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
        snackPosition: SnackPosition.TOP,
      );
      Logger.error('Error verifying password: $e');
    } finally {
      isVerifyingPassword.value = false;
    }
  }

  Future<void> _showPasswordHistoryDialog(String adminDocId) async {
    isLoadingHistory.value = true;

    try {
      QuerySnapshot historyQuery =
          await _firestore
              .collection('admin')
              .doc(adminDocId)
              .collection('password_change_history')
              .orderBy('timestamp', descending: true)
              .get();

      Get.dialog(
        Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            width: 700,
            height: 600,
            padding: EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.history, color: Colors.blue[700]),
                    SizedBox(width: 8),
                    Text(
                      'Password Change History',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    Spacer(),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: Icon(Icons.close, color: Colors.grey[600]),
                    ),
                  ],
                ),
                SizedBox(height: 16),

                if (historyQuery.docs.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.history,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          SizedBox(height: 16),
                          Text(
                            'No password change history',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Password changes will appear here',
                            style: TextStyle(color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: historyQuery.docs.length,
                      itemBuilder: (context, index) {
                        var doc = historyQuery.docs[index];
                        var data = doc.data() as Map<String, dynamic>;

                        DateTime? timestamp;
                        if (data['timestamp'] != null) {
                          timestamp = (data['timestamp'] as Timestamp).toDate();
                        }

                        return Card(
                          margin: EdgeInsets.only(bottom: 12),
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.schedule,
                                      size: 16,
                                      color: Colors.grey[600],
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      timestamp != null
                                          ? '${timestamp.day}/${timestamp.month}/${timestamp.year} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}'
                                          : 'Unknown date',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Previous Password',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          SizedBox(height: 4),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.red[50],
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                color: Colors.red[200]!,
                                              ),
                                            ),
                                            child: Text(
                                              data['previous_password'] ??
                                                  'N/A',
                                              style: TextStyle(
                                                fontFamily: 'monospace',
                                                color: Colors.red[700],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 16),
                                    Icon(
                                      Icons.arrow_forward,
                                      color: Colors.grey[400],
                                    ),
                                    SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'New Password',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          SizedBox(height: 4),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.green[50],
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                color: Colors.green[200]!,
                                              ),
                                            ),
                                            child: Text(
                                              data['new_password'] ?? 'N/A',
                                              style: TextStyle(
                                                fontFamily: 'monospace',
                                                color: Colors.green[700],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load password history',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
        snackPosition: SnackPosition.TOP,
      );
      Logger.error('Error loading password history: $e');
    } finally {
      isLoadingHistory.value = false;
    }
  }
}
