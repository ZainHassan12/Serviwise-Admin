import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:serviwise_admin_webapp/screens/auth/login-screen/login_screen.dart';
import 'package:serviwise_admin_webapp/screens/dashboard/controller/dashboard_controller.dart';
import 'package:serviwise_admin_webapp/screens/dashboard/dashboard-screens/analytics-screen/analytics_screen.dart';
import 'package:serviwise_admin_webapp/screens/dashboard/dashboard-screens/settings-screen/settings_screen.dart';
import 'package:serviwise_admin_webapp/screens/dashboard/dashboard-screens/user-management-screen/user_management_screen.dart';


class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DashboardController controller = Get.put(DashboardController());

    return Scaffold(
      body: Row(
        children: [
          // Sidebar Navigation
          Container(
            width: 250,
            color: Colors.blue[900],
            child: Column(
              children: [
                // Logo or App Name
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'ServiWise Admin',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Divider(color: Colors.white24),
                
                // Navigation Items
                Obx(() => Column(
                  children: [
                    _buildNavItem(
                      icon: Icons.analytics_outlined,
                      label: 'Analytics',
                      index: 0,
                      currentIndex: controller.currentIndex.value,
                      onTap: () => controller.changeScreen(0),
                    ),
                    _buildNavItem(
                      icon: Icons.people_alt_outlined,
                      label: 'User Management',
                      index: 1,
                      currentIndex: controller.currentIndex.value,
                      onTap: () => controller.changeScreen(1),
                    ),
                    _buildNavItem(
                      icon: Icons.settings_outlined,
                      label: 'Settings',
                      index: 2,
                      currentIndex: controller.currentIndex.value,
                      onTap: () => controller.changeScreen(2),
                    ),
                  ],
                )),
                
                const Spacer(),
                
                // Logout Button
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton.icon(
                    onPressed: () => Get.offAll(() => const LoginScreen()),
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[400],
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Main Content Area
          Expanded(
            child: Obx(() {
              switch (controller.currentIndex.value) {
                case 0:
                  return AnalyticsScreen();
                case 1:
                  return UserManagementScreen();
                case 2:
                  return SettingsScreen();
                default:
                  return AnalyticsScreen();
              }
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required int currentIndex,
    required VoidCallback onTap,
  }) {
    final isSelected = index == currentIndex;
    return ListTile(
      selected: isSelected,
      selectedTileColor: Colors.white12,
      leading: Icon(
        icon,
        color: isSelected ? Colors.white : Colors.white70,
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.white70,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: onTap,
    );
  }
}