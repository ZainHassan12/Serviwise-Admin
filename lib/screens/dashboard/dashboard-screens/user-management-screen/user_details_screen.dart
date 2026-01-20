import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'controller/user_detail_controller.dart';
import 'package:serviwise_admin_webapp/screens/dashboard/dashboard-screens/user-management-screen/service_detail_screen.dart';

class UserDetailScreen extends StatelessWidget {
  final UserDetailController ctrl = Get.put(UserDetailController());
  final dateFmt = DateFormat.yMd().add_jm();

  @override
  Widget build(BuildContext context) {
    final user = ctrl.user;
    final screenSize = MediaQuery.of(context).size;
    final isMobile = screenSize.width < 650;

    return Scaffold(
      appBar: AppBar(
        title: Container(
          height: 80,
          padding: EdgeInsets.symmetric(vertical: 15),
          child: Row(
            children: [
              // User Avatar
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: isMobile ? 18 : 22,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // User Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // User Name
                    Text(
                      user.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // User Details Row
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            // ID Badge
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                  width: 0.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.badge_outlined,
                                    size: 12,
                                    color: Colors.white.withOpacity(0.9),
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    user.id.length > 8
                                        ? user.id.substring(0, 8)
                                        : user.id,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.white.withOpacity(0.95),
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 8),

                            // Phone Badge
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                  width: 0.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.phone_outlined,
                                    size: 12,
                                    color: Colors.white.withOpacity(0.9),
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    user.phoneNumber,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.white.withOpacity(0.95),
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 8),

                            // Earnings Badge
                            Obx(
                              () => Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      Colors
                                          .white, //Color(0xFF10B981).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Color(0xFF10B981).withOpacity(0.3),
                                    width: 0.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.trending_up,
                                      size: 12,
                                      color: Color(0xFF10B981),
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      ctrl.formatPKR(ctrl.totalEarnings),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF10B981),
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(width: 8),

                            // Spending Badge
                            Obx(
                              () => Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      Colors
                                          .white, //Color(0xFFEF4444).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Color(0xFFEF4444).withOpacity(0.3),
                                    width: 0.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.trending_down,
                                      size: 12,
                                      color: Color(0xFFEF4444),
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      ctrl.formatPKR(ctrl.totalSpending),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFFEF4444),
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Enhanced gradient background
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1976D2), Color(0xFF1565C0), Color(0xFF0D47A1)],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
        ),

        elevation: 4,
        shadowColor: Color(0xFF1976D2).withOpacity(0.3),

        // Enhanced leading button
        leading: Container(
          margin: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
          ),
          child: IconButton(
            icon: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            onPressed: () => Get.back(),
            padding: EdgeInsets.zero,
            splashRadius: 20,
          ),
        ),

        // Enhanced actions
        actions: [
          Container(
            margin: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: IconButton(
              icon: Icon(Icons.refresh_rounded, color: Colors.white, size: 22),
              onPressed: () => ctrl.fetchBothSessions(),
              tooltip: 'Refresh Data',
              splashRadius: 20,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        color: Color(0xFFF8FAFC),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCompactDateFilter(isMobile),
              SizedBox(height: 16),
              _buildRideHistoryTabs(isMobile),
              SizedBox(height: 16),
              _buildTabContent(isMobile),
            ],
          ),
        ),
      ),
    );
  }

  /// Compact Date Range Filter Widget
  Widget _buildCompactDateFilter(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Icon(Icons.date_range, color: Color(0xFF1976D2), size: 20),
              SizedBox(width: 8),
              Text(
                'Filter',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
              Spacer(),
              Obx(
                () =>
                    ctrl.isDateFilterApplied.value
                        ? Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Color(0xFF10B981).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Color(0xFF10B981).withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.filter_alt,
                                size: 12,
                                color: Color(0xFF10B981),
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Active',
                                style: TextStyle(
                                  color: Color(0xFF10B981),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                        : SizedBox.shrink(),
              ),
            ],
          ),

          SizedBox(height: 12),

          // Date Selection in horizontal layout
          Row(
            children: [
              // Start Date
              Expanded(
                child: Obx(
                  () => InkWell(
                    onTap: () => _selectStartDate(),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Color(0xFFE2E8F0)),
                        borderRadius: BorderRadius.circular(6),
                        color: Color(0xFFF8FAFC),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: Color(0xFF64748B),
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              ctrl.startDate.value != null
                                  ? DateFormat(
                                    'MMM dd',
                                  ).format(ctrl.startDate.value!)
                                  : 'From',
                              style: TextStyle(
                                fontSize: 12,
                                color:
                                    ctrl.startDate.value != null
                                        ? Color(0xFF1E293B)
                                        : Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(width: 8),

              // End Date
              Expanded(
                child: Obx(
                  () => InkWell(
                    onTap: () => _selectEndDate(),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Color(0xFFE2E8F0)),
                        borderRadius: BorderRadius.circular(6),
                        color: Color(0xFFF8FAFC),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: Color(0xFF64748B),
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              ctrl.endDate.value != null
                                  ? DateFormat(
                                    'MMM dd',
                                  ).format(ctrl.endDate.value!)
                                  : 'To',
                              style: TextStyle(
                                fontSize: 12,
                                color:
                                    ctrl.endDate.value != null
                                        ? Color(0xFF1E293B)
                                        : Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(width: 8),

              // Apply Button
              ElevatedButton(
                onPressed: () => ctrl.applyDateFilter(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF1976D2),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  minimumSize: Size(0, 32),
                ),
                child: Text('Apply', style: TextStyle(fontSize: 12)),
              ),

              SizedBox(width: 4),

              // Clear Button
              OutlinedButton(
                onPressed: () => ctrl.clearDateFilter(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Color(0xFF64748B),
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  side: BorderSide(color: Color(0xFFE2E8F0)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  minimumSize: Size(0, 32),
                ),
                child: Icon(Icons.clear, size: 16),
              ),
            ],
          ),

          // Quick filters row (optional - only show on larger screens)
          if (!isMobile) ...[
            SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildQuickDateButton('Today', 'today', true),
                  SizedBox(width: 4),
                  _buildQuickDateButton('7 Days', 'last7days', true),
                  SizedBox(width: 4),
                  _buildQuickDateButton('30 Days', 'last30days', true),
                  SizedBox(width: 4),
                  _buildQuickDateButton('This Month', 'thisMonth', true),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Compact quick date selection button
  Widget _buildQuickDateButton(String label, String range, bool compact) {
    return OutlinedButton(
      onPressed: () => ctrl.applyPredefinedDateRange(range),
      child: Text(label, style: TextStyle(fontSize: 10)),
      style: OutlinedButton.styleFrom(
        foregroundColor: Color(0xFF1976D2),
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        side: BorderSide(color: Color(0xFF1976D2).withOpacity(0.3)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        minimumSize: Size(0, 24),
      ),
    );
  }

  /// Date picker for start date
  Future<void> _selectStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: Get.context!,
      initialDate:
          ctrl.startDate.value ?? DateTime.now().subtract(Duration(days: 30)),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Color(0xFF1976D2),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      ctrl.setStartDate(picked);
    }
  }

  /// Date picker for end date
  Future<void> _selectEndDate() async {
    final DateTime? picked = await showDatePicker(
      context: Get.context!,
      initialDate: ctrl.endDate.value ?? DateTime.now(),
      firstDate: ctrl.startDate.value ?? DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Color(0xFF1976D2),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      ctrl.setEndDate(picked);
    }
  }

  /// Enhanced tab buttons for Provider and User roles
  Widget _buildRideHistoryTabs(bool isMobile) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.history, color: Color(0xFF1976D2), size: 20),
                SizedBox(width: 8),
                Text(
                  'Ride History',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Spacer(),
                Obx(
                  () =>
                      ctrl.isDateFilterApplied.value
                          ? Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Color(0xFF3B82F6).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${ctrl.filteredProviderSessions.length + ctrl.filteredUserSessions.length} rides',
                              style: TextStyle(
                                color: Color(0xFF3B82F6),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                          : SizedBox.shrink(),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Obx(
                    () => _buildTabButton(
                      title: 'As Provider',
                      icon: Icons.drive_eta,
                      count: ctrl.currentProviderSessions.length,
                      isSelected: ctrl.selectedTab.value == 'provider',
                      onTap: () => ctrl.switchTab('provider'),
                      color: Color(0xFF10B981),
                      isMobile: isMobile,
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Obx(
                    () => _buildTabButton(
                      title: 'As User',
                      icon: Icons.person,
                      count: ctrl.currentUserSessions.length,
                      isSelected: ctrl.selectedTab.value == 'user',
                      onTap: () => ctrl.switchTab('user'),
                      color: Color(0xFF3B82F6),
                      isMobile: isMobile,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
        ],
      ),
    );
  }

  /// Individual tab button with enhanced styling
  Widget _buildTabButton({
    required String title,
    required IconData icon,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
    required Color color,
    required bool isMobile,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? color : Color(0xFFE2E8F0),
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    color: isSelected ? color : Color(0xFF64748B),
                    size: 18,
                  ),
                  SizedBox(width: 6),
                  Text(
                    title,
                    style: TextStyle(
                      color: isSelected ? color : Color(0xFF64748B),
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? color : Color(0xFF64748B),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Tab content showing the selected ride history
  Widget _buildTabContent(bool isMobile) {
    return Container(
      constraints: BoxConstraints(minHeight: 400, maxHeight: 600),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Obx(() {
          final selectedTab = ctrl.selectedTab.value;
          final sessions = ctrl.getCurrentDisplaySessions();

          if (sessions.isEmpty) {
            return _buildEmptyState(selectedTab, isMobile);
          }

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color:
                      selectedTab == 'provider'
                          ? Color(0xFF10B981).withOpacity(0.1)
                          : Color(0xFF3B82F6).withOpacity(0.1),
                  border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                child: Row(
                  children: [
                    Icon(
                      selectedTab == 'provider'
                          ? Icons.drive_eta
                          : Icons.person,
                      color:
                          selectedTab == 'provider'
                              ? Color(0xFF10B981)
                              : Color(0xFF3B82F6),
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Rides as ${selectedTab == 'provider' ? 'Provider' : 'User'} (${sessions.length})',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E293B),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: sessions.length,
                  separatorBuilder:
                      (_, __) => Divider(
                        height: 1,
                        color: Color(0xFFE2E8F0),
                        indent: 16,
                        endIndent: 16,
                      ),
                  itemBuilder:
                      (_, i) => _buildRideHistoryItem(
                        sessions[i],
                        selectedTab,
                        isMobile,
                      ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildRideHistoryItem(
    dynamic session,
    String userRole,
    bool isMobile,
  ) {
    final Map<String, Map<String, dynamic>> statusConfig = {
      'completed': {
        'color': Color(0xFF10B981),
        'icon': Icons.check_circle,
        'label': 'Completed',
      },
      'pending': {
        'color': Color(0xFFF59E0B),
        'icon': Icons.pending,
        'label': 'Pending',
      },
      'cancelled': {
        'color': Color(0xFFEF4444),
        'icon': Icons.cancel,
        'label': 'Cancelled',
      },
      'active': {
        'color': Color(0xFF3B82F6),
        'icon': Icons.directions_car,
        'label': 'Active',
      },
    };

    final config =
        statusConfig[session.status.toLowerCase()] ?? statusConfig['pending']!;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Get.to(
            () => ServiceDetailScreen(),
            arguments: {'sessionId': session.id},
          );
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: config['color'].withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: config['color'].withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Icon(config['icon'], color: config['color'], size: 20),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: config['color'].withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: config['color'].withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            config['label'],
                            style: TextStyle(
                              color: config['color'],
                              fontWeight: FontWeight.w600,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        // Amount Badge
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Color(0xFF1976D2).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: Color(0xFF1976D2).withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            ctrl.formatPKR(session.amount),
                            style: TextStyle(
                              color: Color(0xFF1976D2),
                              fontWeight: FontWeight.w600,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        Spacer(),
                        Text(
                          'ID: ${session.id.substring(0, 8)}...',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 10,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                userRole == 'provider'
                                    ? Icons.person
                                    : Icons.drive_eta,
                                size: 14,
                                color: Color(0xFF64748B),
                              ),
                              SizedBox(width: 4),
                              Text(
                                userRole == 'provider'
                                    ? 'Customer:'
                                    : 'Provider:',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Text(
                            session.otherPartyName,
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          Text(
                            session.otherPartyPhone,
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 12,
                          color: Color(0xFF64748B),
                        ),
                        SizedBox(width: 4),
                        Text(
                          dateFmt.format(session.updatedAt),
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF94A3B8)),
            ],
          ),
        ),
      ),
    );
  }

  /// Enhanced empty state with better visuals
  Widget _buildEmptyState(String tab, bool isMobile) {
    final bool isProvider = tab == 'provider';
    final bool isFiltered = ctrl.isDateFilterApplied.value;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: (isProvider ? Color(0xFF10B981) : Color(0xFF3B82F6))
                    .withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isFiltered
                    ? Icons.filter_alt_off
                    : (isProvider ? Icons.drive_eta : Icons.person),
                size: 48,
                color: isProvider ? Color(0xFF10B981) : Color(0xFF3B82F6),
              ),
            ),
            SizedBox(height: 16),
            Text(
              isFiltered
                  ? 'No rides found in selected date range'
                  : 'No rides as ${isProvider ? 'Provider' : 'User'}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
            SizedBox(height: 6),
            Text(
              isFiltered
                  ? 'Try adjusting your date range or clear the filter to see all rides'
                  : isProvider
                  ? 'This user hasn\'t provided any rides yet'
                  : 'This user hasn\'t taken any rides yet',
              style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
              textAlign: TextAlign.center,
            ),
            if (isFiltered) ...[
              SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => ctrl.clearDateFilter(),
                icon: Icon(Icons.clear, size: 16),
                label: Text('Clear Filter'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF64748B),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
