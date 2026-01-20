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
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      body: Row(
        children: [
          // Sidebar Navigation (only visible on desktop)
          _buildSidebar(controller, context),

          // Main Content Area
          Expanded(
            child: Container(
              color: Color(0xFFF9FAFB),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 50,
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Obx(
                          () => Text(
                            _getScreenTitle(controller.currentIndex.value),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ),
                        Spacer(),
                        SizedBox(width: 16),
                        Container(
                          padding: EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.grey.shade300,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: CircleAvatar(
                            radius: 18,
                            backgroundColor: Color(0xFF1A73E8).withOpacity(0.1),
                            child: Text(
                              'A',
                              style: TextStyle(
                                color: Color(0xFF1A73E8),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                      ],
                    ),
                  ),

                  // Page Content
                  Expanded(
                    child: Obx(() {
                      final Widget contentWidget;
                      switch (controller.currentIndex.value) {
                        case 0:
                          contentWidget = AnalyticsScreen();
                          break;
                        case 1:
                          contentWidget = UserManagementScreen();
                          break;
                        case 2:
                          contentWidget = SettingsScreen();
                          break;
                        default:
                          contentWidget = AnalyticsScreen();
                      }

                      return Padding(
                        padding: EdgeInsets.all(24),
                        child: contentWidget,
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getScreenTitle(int index) {
    switch (index) {
      case 0:
        return 'Analytics Dashboard';
      case 1:
        return 'User Management';
      case 2:
        return 'System Settings';
      default:
        return 'Dashboard';
    }
  }

  Widget _buildSidebar(DashboardController controller, BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final bool isCompact = screenSize.width < 1280 && screenSize.width > 1100;
    final sidebarWidth = isCompact ? 80.0 : 280.0;

    return Drawer(
      elevation: 0,
      child: Container(
        width: sidebarWidth,
        color: Color(0xFF0F2F61),
        child: Column(
          children: [
            // Logo or App Name
            Container(
              height: 70,
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 8 : 20,
                vertical: 16,
              ),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.white12, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment:
                    isCompact
                        ? MainAxisAlignment.center
                        : MainAxisAlignment.start,
                children: [
                  Icon(
                    Icons.dashboard_customize,
                    color: Colors.white,
                    size: 28,
                  ),
                  if (!isCompact) SizedBox(width: 12),
                  if (!isCompact)
                    Text(
                      'ServiWise Admin',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                ],
              ),
            ),

            SizedBox(height: 16),

            // Navigation Items
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Obx(
                  () => Column(
                    children: [
                      _buildNavItem(
                        icon: Icons.analytics,
                        activeIcon: Icons.analytics,
                        label: 'Analytics',
                        index: 0,
                        isCompact: isCompact,
                        currentIndex: controller.currentIndex.value,
                        onTap: () => controller.changeScreen(0),
                      ),
                      _buildNavItem(
                        icon: Icons.people_alt_outlined,
                        activeIcon: Icons.people_alt,
                        label: 'User Management',
                        index: 1,
                        isCompact: isCompact,
                        currentIndex: controller.currentIndex.value,
                        onTap: () => controller.changeScreen(1),
                      ),
                      _buildNavItem(
                        icon: Icons.settings_outlined,
                        activeIcon: Icons.settings,
                        label: 'Settings',
                        index: 2,
                        isCompact: isCompact,
                        currentIndex: controller.currentIndex.value,
                        onTap: () => controller.changeScreen(2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
    required bool isCompact,
    required int currentIndex,
    required VoidCallback onTap,
  }) {
    final isSelected = index == currentIndex;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: isSelected ? Color(0xFF1A73E8) : Colors.transparent,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 8 : 16,
              vertical: isCompact ? 16 : 12,
            ),
            child:
                isCompact
                    ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSelected ? activeIcon : icon,
                          color: isSelected ? Colors.white : Colors.white70,
                          size: 24,
                        ),
                        if (isSelected)
                          Container(
                            width: 24,
                            height: 2,
                            margin: EdgeInsets.only(top: 4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                      ],
                    )
                    : Row(
                      children: [
                        Icon(
                          isSelected ? activeIcon : icon,
                          color: isSelected ? Colors.white : Colors.white70,
                          size: 20,
                        ),
                        SizedBox(width: 12),
                        Text(
                          label,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white70,
                            fontWeight:
                                isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
          ),
        ),
      ),
    );
  }
}
