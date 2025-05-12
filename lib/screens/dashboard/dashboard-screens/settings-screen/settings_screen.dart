import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:serviwise_admin_webapp/screens/dashboard/dashboard-screens/settings-screen/controller/settings_controller.dart';

class SettingsScreen extends StatelessWidget {
  final ctrl = Get.put(SettingsController());

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton.icon(
        icon: Icon(Icons.logout),
        label: Text('Logout'),
        onPressed: ctrl.logout,
      ),
    );
  }
}
