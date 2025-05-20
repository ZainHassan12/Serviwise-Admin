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
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isDesktop = screenSize.width > 1100;
    final isTablet = screenSize.width <= 1100 && screenSize.width > 650;

    return Scaffold(
      appBar: !isDesktop ? AppBar(
        title: Text(
          'ServiWise Admin',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: isDarkMode ? Color(0xFF1F2937) : Color(0xFF1A73E8),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 16,
            backgroundColor: Colors.white24,
            child: Text(
              'A',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ) : null,
      drawer: !isDesktop ? _buildSidebar(controller, context, isDarkMode) : null,
      body: Row(
        children: [
          // Sidebar Navigation (only visible on desktop)
          if (isDesktop) _buildSidebar(controller, context, isDarkMode),
          
          // Main Content Area
          Expanded(
            child: Container(
              color: isDarkMode ? Color(0xFF111827) : Color(0xFFF9FAFB),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top app bar (only for desktop)
                  if (isDesktop)
                    Container(
                      height: 64,
                      padding: EdgeInsets.symmetric(horizontal: 24),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Color(0xFF1F2937) : Colors.white,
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
                          Obx(() => Text(
                            _getScreenTitle(controller.currentIndex.value),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: isDarkMode ? Colors.white : Color(0xFF111827),
                            ),
                          )),
                          Spacer(),
                          SizedBox(width: 16),
                          Container(
                            padding: EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isDarkMode ? Colors.white24 : Colors.grey.shade300,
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
                        padding: EdgeInsets.all(isDesktop ? 24 : 16),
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
      bottomNavigationBar: isTablet ? 
        BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeScreen,
          selectedItemColor: Color(0xFF1A73E8),
          unselectedItemColor: Colors.black54,
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics_outlined),
              label: 'Analytics',
              activeIcon: Icon(Icons.analytics),
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_alt_outlined),
              label: 'Users',
              activeIcon: Icon(Icons.people_alt),
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              label: 'Settings',
              activeIcon: Icon(Icons.settings),
            ),
          ],
        ) : null,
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

  Widget _buildSidebar(DashboardController controller, BuildContext context, bool isDarkMode) {
    final screenSize = MediaQuery.of(context).size;
    final bool isCompact = screenSize.width < 1280 && screenSize.width > 1100;
    final sidebarWidth = isCompact ? 80.0 : 280.0;

    return Drawer(
      elevation: 0,
      child: Container(
        width: sidebarWidth,
        color: isDarkMode ? Color(0xFF1F2937) : Color(0xFF0F2F61),
        child: Column(
          children: [
            // Logo or App Name
            Container(
              height: 70,
              padding: EdgeInsets.symmetric(horizontal: isCompact ? 8 : 20, vertical: 16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.white12,
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: isCompact ? MainAxisAlignment.center : MainAxisAlignment.start,
                children: [
                  Icon(
                    Icons.dashboard_customize,
                    color: Colors.white,
                    size: 28,
                  ),
                  if (!isCompact) SizedBox(width: 12),
                  if (!isCompact) Text(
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
                child: Obx(() => Column(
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
                )),
              ),
            ),
            
            // User profile and logout area
            Container(
              padding: EdgeInsets.symmetric(vertical: 16, horizontal: isCompact ? 8 : 16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Colors.white12,
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                children: [
                  if (!isCompact) Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white24,
                        child: Text(
                          'A',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Admin User',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'admin@serviwise.com',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: isCompact ? 0 : 16),
                  
                  ElevatedButton.icon(
                    onPressed: () => Get.offAll(() => const LoginScreen()),
                    icon: Icon(Icons.logout, size: isCompact ? 20 : 18),
                    label: isCompact ? SizedBox.shrink() : Text('Logout'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white10,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: isCompact ? 12 : 16,
                      ),
                      minimumSize: Size(isCompact ? 44 : double.infinity, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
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
        color: isSelected 
            ? Color(0xFF1A73E8) 
            : Colors.transparent,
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
            child: isCompact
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
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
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