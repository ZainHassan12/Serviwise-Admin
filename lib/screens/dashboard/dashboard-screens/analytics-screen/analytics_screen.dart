import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:serviwise_admin_webapp/screens/dashboard/dashboard-screens/analytics-screen/controller/analytics_controller.dart';
import 'package:fl_chart/fl_chart.dart';

class AnalyticsScreen extends StatelessWidget {
  final ctrl = Get.put(AnalyticsController());

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isDesktop = screenSize.width > 1100;
    final isTablet = screenSize.width <= 1100 && screenSize.width > 650;

    return SingleChildScrollView(
      child: Obx(() {
        // Calculate total rides for percentage calculation
        final totalRides =
            ctrl.completed.value +
            ctrl.accepted.value +
            ctrl.ongoing.value +
            ctrl.cancelled.entries.fold(0, (sum, item) => sum + item.value);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with summary and date range selector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ride Analytics',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                // Date Range Selector
                _buildDateRangeSelector(context),
              ],
            ),

            // Show selected date range info
            if (ctrl.startDate.value != null || ctrl.endDate.value != null)
              Container(
                margin: EdgeInsets.only(top: 12),
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.date_range,
                      size: 16,
                      color: Colors.blue.shade600,
                    ),
                    SizedBox(width: 8),
                    Text(
                      ctrl.getDateRangeDisplayText(),
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                    SizedBox(width: 12),
                    GestureDetector(
                      onTap: ctrl.clearDateRange,
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade600,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.close, size: 12, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

            SizedBox(height: 15),

            // Loading indicator
            if (ctrl.isLoadingStats.value)
              Container(
                height: 200,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.blueAccent,
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Loading analytics data...',
                        style: TextStyle(color: Colors.black54, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              // Main statistics cards
              GridView.count(
                crossAxisCount: isDesktop ? 4 : (isTablet ? 2 : 1),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                childAspectRatio: isDesktop ? 2 : 2.0,
                children: [
                  _buildStatCard(
                    title: 'Completed Services',
                    count: ctrl.completed.value,
                    icon: Icons.check_circle,
                    color: Color(0xFF4CAF50),
                    percentage:
                        totalRides > 0
                            ? (ctrl.completed.value / totalRides * 100)
                                .toStringAsFixed(1)
                            : '0',
                  ),
                  _buildStatCard(
                    title: 'Ongoing Services',
                    count: ctrl.ongoing.value,
                    icon: Icons.directions_car,
                    color: Color(0xFFFFA000),
                    percentage:
                        totalRides > 0
                            ? (ctrl.ongoing.value / totalRides * 100)
                                .toStringAsFixed(1)
                            : '0',
                  ),
                  _buildStatCard(
                    title: 'Canceled Services',
                    count: ctrl.cancelled.entries.fold(
                      0,
                      (sum, item) => sum + item.value,
                    ),
                    icon: Icons.cancel_outlined,
                    color: Colors.redAccent,
                    percentage:
                        totalRides > 0
                            ? (ctrl.cancelled.entries.fold(
                                      0,
                                      (sum, item) => sum + item.value,
                                    ) /
                                    totalRides *
                                    100)
                                .toStringAsFixed(1)
                            : '0',
                  ),
                  _buildStatCard(
                    title: 'Total Amount (RS)',
                    count: ctrl.totalAmount.value.toInt(),
                    icon: Icons.money,
                    color: Colors.blueAccent,
                    percentage: "",
                  ),
                ],
              ),

              SizedBox(height: 24),

              // Charts and Top Users Row
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Pie Chart
                    Expanded(
                      flex: 2,
                      child: _buildChartCard(
                        title: 'Ride Status Distribution',
                        height: 300,
                        child: Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: PieChart(
                                  PieChartData(
                                    sections: [
                                      PieChartSectionData(
                                        color: Color(0xFF4CAF50),
                                        value: ctrl.completed.value.toDouble(),
                                        title:
                                            totalRides > 0
                                                ? '${(ctrl.completed.value / totalRides * 100).toStringAsFixed(0)}%'
                                                : '0%',
                                        radius: 60,
                                        titleStyle: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      PieChartSectionData(
                                        color: Color(0xFF2196F3),
                                        value: ctrl.accepted.value.toDouble(),
                                        title:
                                            totalRides > 0
                                                ? '${(ctrl.accepted.value / totalRides * 100).toStringAsFixed(0)}%'
                                                : '0%',
                                        radius: 60,
                                        titleStyle: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      PieChartSectionData(
                                        color: Color(0xFFFFA000),
                                        value: ctrl.ongoing.value.toDouble(),
                                        title:
                                            totalRides > 0
                                                ? '${(ctrl.ongoing.value / totalRides * 100).toStringAsFixed(0)}%'
                                                : '0%',
                                        radius: 60,
                                        titleStyle: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      PieChartSectionData(
                                        color: Color(0xFFF44336),
                                        value:
                                            ctrl.cancelled.entries
                                                .fold(
                                                  0,
                                                  (sum, item) =>
                                                      sum + item.value,
                                                )
                                                .toDouble(),
                                        title:
                                            totalRides > 0
                                                ? '${(ctrl.cancelled.entries.fold(0, (sum, item) => sum + item.value) / totalRides * 100).toStringAsFixed(0)}%'
                                                : '0%',
                                        radius: 60,
                                        titleStyle: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                    sectionsSpace: 0,
                                    centerSpaceRadius: 40,
                                  ),
                                ),
                              ),
                              SizedBox(width: 10),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLegendItem(
                                    'Completed',
                                    Color(0xFF4CAF50),
                                  ),
                                  SizedBox(height: 12),
                                  _buildLegendItem(
                                    'Accepted',
                                    Color(0xFF2196F3),
                                  ),
                                  SizedBox(height: 12),
                                  _buildLegendItem(
                                    'Ongoing',
                                    Color(0xFFFFA000),
                                  ),
                                  SizedBox(height: 12),
                                  _buildLegendItem(
                                    'Cancelled',
                                    Color(0xFFF44336),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    // Top Providers and Users
                    Expanded(flex: 1, child: _buildTopUsersCard()),
                  ],
                )
              else
                Column(
                  children: [
                    // Ride Distribution Chart for mobile/tablet
                    _buildChartCard(
                      title: 'Ride Status Distribution',
                      height: 300,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: PieChart(
                                PieChartData(
                                  sections: [
                                    PieChartSectionData(
                                      color: Color(0xFF4CAF50),
                                      value: ctrl.completed.value.toDouble(),
                                      title: '',
                                      radius: 50,
                                    ),
                                    PieChartSectionData(
                                      color: Color(0xFF2196F3),
                                      value: ctrl.accepted.value.toDouble(),
                                      title: '',
                                      radius: 50,
                                    ),
                                    PieChartSectionData(
                                      color: Color(0xFFFFA000),
                                      value: ctrl.ongoing.value.toDouble(),
                                      title: '',
                                      radius: 50,
                                    ),
                                    PieChartSectionData(
                                      color: Color(0xFFF44336),
                                      value:
                                          ctrl.cancelled.entries
                                              .fold(
                                                0,
                                                (sum, item) => sum + item.value,
                                              )
                                              .toDouble(),
                                      title: '',
                                      radius: 50,
                                    ),
                                  ],
                                  sectionsSpace: 0,
                                  centerSpaceRadius: 30,
                                ),
                              ),
                            ),
                            SizedBox(width: 24),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLegendItem(
                                  'Completed',
                                  Color(0xFF4CAF50),
                                ),
                                SizedBox(height: 12),
                                _buildLegendItem('Accepted', Color(0xFF2196F3)),
                                SizedBox(height: 12),
                                _buildLegendItem('Ongoing', Color(0xFFFFA000)),
                                SizedBox(height: 12),
                                _buildLegendItem(
                                  'Cancelled',
                                  Color(0xFFF44336),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 24),

                    // Top Providers and Users for mobile/tablet
                    _buildTopUsersCard(),

                    SizedBox(height: 24),

                    // Cancellation Reasons for mobile/tablet
                    _buildChartCard(
                      title: 'Cancellation Reasons',
                      height: null,
                      child:
                          ctrl.cancelled.isEmpty
                              ? Container(
                                height: 100,
                                child: Center(
                                  child: Text(
                                    'No cancellations found',
                                    style: TextStyle(
                                      color: Colors.black54,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              )
                              : ListView.separated(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: ctrl.cancelled.length,
                                separatorBuilder:
                                    (context, index) => Divider(
                                      color: Colors.grey.shade200,
                                      height: 1,
                                    ),
                                itemBuilder: (context, index) {
                                  final entry = ctrl.cancelled.entries
                                      .elementAt(index);
                                  final totalCancelled = ctrl.cancelled.entries
                                      .fold(0, (sum, item) => sum + item.value);
                                  final percentage =
                                      totalCancelled > 0
                                          ? (entry.value / totalCancelled * 100)
                                          : 0;

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                      horizontal: 16,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: Color(
                                              0xFFF44336,
                                            ).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.cancel_outlined,
                                            color: Color(0xFFF44336),
                                            size: 20,
                                          ),
                                        ),
                                        SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                entry.key,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 15,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                              SizedBox(height: 6),
                                              Stack(
                                                children: [
                                                  Container(
                                                    height: 6,
                                                    width: double.infinity,
                                                    decoration: BoxDecoration(
                                                      color:
                                                          Colors.grey.shade200,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            3,
                                                          ),
                                                    ),
                                                  ),
                                                  Container(
                                                    height: 6,
                                                    width:
                                                        percentage *
                                                        2, // Multiply by 2 for better visual
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFFF44336),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            3,
                                                          ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: 16),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              entry.value.toString(),
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                                color: Colors.black87,
                                              ),
                                            ),
                                            Text(
                                              '${percentage.toStringAsFixed(1)}%',
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.black54,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                    ),
                  ],
                ),
            ],
          ],
        );
      }),
    );
  }

  Widget _buildDateRangeSelector(BuildContext context) {
    return Container(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Start Date Button
          _buildDateButton(
            context: context,
            label: 'From',
            date: ctrl.startDate.value,
            onPressed: () => _selectStartDate(context),
            icon: Icons.calendar_today,
          ),
          SizedBox(width: 8),
          // End Date Button
          _buildDateButton(
            context: context,
            label: 'To',
            date: ctrl.endDate.value,
            onPressed: () => _selectEndDate(context),
            icon: Icons.event,
          ),
          SizedBox(width: 8),
          // Quick filters
          PopupMenuButton<String>(
            icon: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Icon(Icons.filter_list, size: 16, color: Colors.black54),
            ),
            onSelected: (value) => ctrl.setQuickDateRange(value),
            itemBuilder:
                (context) => [
                  PopupMenuItem(value: 'today', child: Text('Today')),
                  PopupMenuItem(value: 'yesterday', child: Text('Yesterday')),
                  PopupMenuItem(value: 'thisWeek', child: Text('This Week')),
                  PopupMenuItem(value: 'lastWeek', child: Text('Last Week')),
                  PopupMenuItem(value: 'thisMonth', child: Text('This Month')),
                  PopupMenuItem(value: 'lastMonth', child: Text('Last Month')),
                  PopupMenuItem(value: 'last7Days', child: Text('Last 7 Days')),
                  PopupMenuItem(
                    value: 'last30Days',
                    child: Text('Last 30 Days'),
                  ),
                ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateButton({
    required BuildContext context,
    required String label,
    required DateTime? date,
    required VoidCallback onPressed,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: date != null ? Colors.blue.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: date != null ? Colors.blue.shade300 : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: date != null ? Colors.blue.shade600 : Colors.black54,
            ),
            SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  date != null
                      ? '${date.day}/${date.month}/${date.year}'
                      : 'Select',
                  style: TextStyle(
                    fontSize: 13,
                    color: date != null ? Colors.blue.shade700 : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          ctrl.startDate.value ?? DateTime.now().subtract(Duration(days: 30)),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Select Start Date',
      cancelText: 'Cancel',
      confirmText: 'OK',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blueAccent,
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

  Future<void> _selectEndDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: ctrl.endDate.value ?? DateTime.now(),
      firstDate: ctrl.startDate.value ?? DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Select End Date',
      cancelText: 'Cancel',
      confirmText: 'OK',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blueAccent,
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

  // ... rest of the methods remain the same
  Widget _buildStatCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
    required String percentage,
  }) {
    return Container(
      padding: EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blueAccent.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(2.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 15),
                ),
              ],
            ),
            SizedBox(height: 5),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            Text(title, style: TextStyle(fontSize: 12, color: Colors.black54)),
            SizedBox(height: 3),
            if (percentage != '')
              Text(
                '$percentage% of total services',
                style: TextStyle(fontSize: 12, color: Colors.black45),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard({
    required String title,
    required Widget child,
    double? height,
  }) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          Divider(color: Colors.blueAccent.withOpacity(0.5)),
          height != null ? Expanded(child: child) : child,
        ],
      ),
    );
  }

  Widget _buildTopUsersCard() {
    return Obx(() {
      final isProviders = ctrl.selectedTab.value == 'providers';
      final users = isProviders ? ctrl.topProviders : ctrl.topUsers;
      final title = isProviders ? 'Top Providers' : 'Top Users';
      final icon = isProviders ? Icons.business : Icons.person;
      final color = isProviders ? Color(0xFF4CAF50) : Color(0xFF2196F3);

      return Container(
        height: 300,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with toggle buttons
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(icon, color: color, size: 20),
                      ),
                      SizedBox(width: 12),
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  // Toggle buttons
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => ctrl.switchTab('providers'),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color:
                                    ctrl.selectedTab.value == 'providers'
                                        ? Color(0xFF4CAF50)
                                        : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  'Providers',
                                  style: TextStyle(
                                    color:
                                        ctrl.selectedTab.value == 'providers'
                                            ? Colors.white
                                            : Colors.black54,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => ctrl.switchTab('users'),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color:
                                    ctrl.selectedTab.value == 'users'
                                        ? Color(0xFF2196F3)
                                        : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  'Users',
                                  style: TextStyle(
                                    color:
                                        ctrl.selectedTab.value == 'users'
                                            ? Colors.white
                                            : Colors.black54,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: Colors.blueAccent.withOpacity(0.5)),
            Expanded(
              child:
                  ctrl.isLoadingTopData.value
                      ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: color),
                            SizedBox(height: 12),
                            Text(
                              'Loading...',
                              style: TextStyle(color: Colors.black54),
                            ),
                          ],
                        ),
                      )
                      : users.isEmpty
                      ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isProviders
                                  ? Icons.business_outlined
                                  : Icons.people_outline,
                              size: 48,
                              color: Colors.grey.shade400,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'No ${isProviders ? 'providers' : 'users'} found',
                              style: TextStyle(color: Colors.black54),
                            ),
                          ],
                        ),
                      )
                      : ListView.separated(
                        padding: EdgeInsets.all(16),
                        itemCount: users.length,
                        separatorBuilder:
                            (context, index) => SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final user = users[index];
                          return Row(
                            children: [
                              // Rank badge
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color:
                                      index == 0
                                          ? Colors.amber
                                          : index == 1
                                          ? Colors.grey.shade400
                                          : Colors.brown.shade300,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 12),
                              // User info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                        color: Colors.black87,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      user.number,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              // Sessions count
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${user.completedSessions}',
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(width: 8),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.black87)),
      ],
    );
  }
}
