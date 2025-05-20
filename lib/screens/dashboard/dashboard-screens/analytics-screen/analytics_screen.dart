import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:serviwise_admin_webapp/screens/dashboard/dashboard-screens/analytics-screen/controller/analytics_controller.dart';
import 'package:fl_chart/fl_chart.dart';

class AnalyticsScreen extends StatelessWidget {
  final ctrl = Get.put(AnalyticsController());

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isDesktop = screenSize.width > 1100;
    final isTablet = screenSize.width <= 1100 && screenSize.width > 650;
    
    return SingleChildScrollView(
      child: Obx(() {
        // Calculate total rides for percentage calculation
        final totalRides = ctrl.completed.value + ctrl.accepted.value + 
                          ctrl.ongoing.value + ctrl.cancelled.entries
                          .fold(0, (sum, item) => sum + item.value);
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with summary and period selector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ride Analytics', 
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Color(0xFF1F2937),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Overview of your ride performance',
                      style: TextStyle(
                        fontSize: 16,
                        color: isDarkMode ? Colors.white70 : Colors.black54,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDarkMode ? Color(0xFF1F2937) : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDarkMode ? Colors.white10 : Colors.grey.shade200,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'This Month',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(
                        Icons.keyboard_arrow_down,
                        size: 20,
                        color: isDarkMode ? Colors.white70 : Colors.black54,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
            
            // Main statistics cards
            GridView.count(
              crossAxisCount: isDesktop ? 4 : (isTablet ? 2 : 1),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              childAspectRatio: isDesktop ? 1.5 : 1.8,
              children: [
                _buildStatCard(
                  title: 'Completed Rides',
                  count: ctrl.completed.value,
                  icon: Icons.check_circle,
                  color: Color(0xFF4CAF50),
                  percentage: totalRides > 0 ? (ctrl.completed.value / totalRides * 100).toStringAsFixed(1) : '0',
                  trend: '+12.5%',
                  trendUp: true,
                  isDarkMode: isDarkMode,
                ),
                _buildStatCard(
                  title: 'Accepted Rides',
                  count: ctrl.accepted.value,
                  icon: Icons.thumb_up,
                  color: Color(0xFF2196F3),
                  percentage: totalRides > 0 ? (ctrl.accepted.value / totalRides * 100).toStringAsFixed(1) : '0',
                  trend: '+5.3%',
                  trendUp: true,
                  isDarkMode: isDarkMode,
                ),
                _buildStatCard(
                  title: 'Ongoing Rides',
                  count: ctrl.ongoing.value,
                  icon: Icons.directions_car,
                  color: Color(0xFFFFA000),
                  percentage: totalRides > 0 ? (ctrl.ongoing.value / totalRides * 100).toStringAsFixed(1) : '0',
                  trend: '-2.1%',
                  trendUp: false,
                  isDarkMode: isDarkMode,
                ),
                _buildStatCard(
                  title: 'Total Cancelled',
                  count: ctrl.cancelled.entries.fold(0, (sum, item) => sum + item.value),
                  icon: Icons.cancel_outlined,
                  color: Color(0xFFF44336),
                  percentage: totalRides > 0 ? (ctrl.cancelled.entries.fold(0, (sum, item) => sum + item.value) / totalRides * 100).toStringAsFixed(1) : '0',
                  trend: '-8.4%',
                  trendUp: true,
                  isDarkMode: isDarkMode,
                ),
              ],
            ),
            
            SizedBox(height: 32),
            
            // Charts Row
            if (isDesktop) 
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ride Distribution Chart
                  Expanded(
                    flex: 3,
                    child: _buildChartCard(
                      title: 'Ride Status Distribution',
                      height: 400,
                      isDarkMode: isDarkMode,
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
                                      title: '${(ctrl.completed.value / totalRides * 100).toStringAsFixed(0)}%',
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
                                      title: '${(ctrl.accepted.value / totalRides * 100).toStringAsFixed(0)}%',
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
                                      title: '${(ctrl.ongoing.value / totalRides * 100).toStringAsFixed(0)}%',
                                      radius: 60,
                                      titleStyle: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    PieChartSectionData(
                                      color: Color(0xFFF44336),
                                      value: ctrl.cancelled.entries.fold(0, (sum, item) => sum + item.value).toDouble(),
                                      title: '${(ctrl.cancelled.entries.fold(0, (sum, item) => sum + item.value) / totalRides * 100).toStringAsFixed(0)}%',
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
                            SizedBox(width: 24),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLegendItem('Completed', Color(0xFF4CAF50), isDarkMode),
                                SizedBox(height: 12),
                                _buildLegendItem('Accepted', Color(0xFF2196F3), isDarkMode),
                                SizedBox(height: 12),
                                _buildLegendItem('Ongoing', Color(0xFFFFA000), isDarkMode),
                                SizedBox(height: 12),
                                _buildLegendItem('Cancelled', Color(0xFFF44336), isDarkMode),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  
                  SizedBox(width: 16),
                  
                  // Cancellation Reasons
                  Expanded(
                    flex: 2,
                    child: _buildChartCard(
                      title: 'Cancellation Reasons',
                      height: 400,
                      isDarkMode: isDarkMode,
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: ctrl.cancelled.length,
                        separatorBuilder: (context, index) => Divider(
                          color: isDarkMode ? Colors.white10 : Colors.grey.shade200,
                          height: 1,
                        ),
                        itemBuilder: (context, index) {
                          final entry = ctrl.cancelled.entries.elementAt(index);
                          final totalCancelled = ctrl.cancelled.entries.fold(0, (sum, item) => sum + item.value);
                          final percentage = totalCancelled > 0 ? (entry.value / totalCancelled * 100) : 0;
                          
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Color(0xFFF44336).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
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
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.key,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 15,
                                          color: isDarkMode ? Colors.white : Colors.black87,
                                        ),
                                      ),
                                      SizedBox(height: 6),
                                      Stack(
                                        children: [
                                          Container(
                                            height: 6,
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              color: isDarkMode ? Colors.white10 : Colors.grey.shade200,
                                              borderRadius: BorderRadius.circular(3),
                                            ),
                                          ),
                                          Container(
                                            height: 6,
                                            width: percentage * 2, // Multiply by 2 for better visual
                                            decoration: BoxDecoration(
                                              color: Color(0xFFF44336),
                                              borderRadius: BorderRadius.circular(3),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 16),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      entry.value.toString(),
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: isDarkMode ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                    Text(
                                      '${percentage.toStringAsFixed(1)}%',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: isDarkMode ? Colors.white70 : Colors.black54,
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
                  ),
                ],
              )
            else
              Column(
                children: [
                  // Ride Distribution Chart for mobile/tablet
                  _buildChartCard(
                    title: 'Ride Status Distribution',
                    height: 300,
                    isDarkMode: isDarkMode,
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
                                    value: ctrl.cancelled.entries.fold(0, (sum, item) => sum + item.value).toDouble(),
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
                              _buildLegendItem('Completed', Color(0xFF4CAF50), isDarkMode),
                              SizedBox(height: 12),
                              _buildLegendItem('Accepted', Color(0xFF2196F3), isDarkMode),
                              SizedBox(height: 12),
                              _buildLegendItem('Ongoing', Color(0xFFFFA000), isDarkMode),
                              SizedBox(height: 12),
                              _buildLegendItem('Cancelled', Color(0xFFF44336), isDarkMode),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 24),
                  
                  // Cancellation Reasons for mobile/tablet
                  _buildChartCard(
                    title: 'Cancellation Reasons',
                    height: null,
                    isDarkMode: isDarkMode,
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: ctrl.cancelled.length,
                      separatorBuilder: (context, index) => Divider(
                        color: isDarkMode ? Colors.white10 : Colors.grey.shade200,
                        height: 1,
                      ),
                      itemBuilder: (context, index) {
                        final entry = ctrl.cancelled.entries.elementAt(index);
                        final totalCancelled = ctrl.cancelled.entries.fold(0, (sum, item) => sum + item.value);
                        final percentage = totalCancelled > 0 ? (entry.value / totalCancelled * 100) : 0;
                        
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Color(0xFFF44336).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.key,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 15,
                                        color: isDarkMode ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                    SizedBox(height: 6),
                                    Stack(
                                      children: [
                                        Container(
                                          height: 6,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            color: isDarkMode ? Colors.white10 : Colors.grey.shade200,
                                            borderRadius: BorderRadius.circular(3),
                                          ),
                                        ),
                                        Container(
                                          height: 6,
                                          width: percentage * 2, // Multiply by 2 for better visual
                                          decoration: BoxDecoration(
                                            color: Color(0xFFF44336),
                                            borderRadius: BorderRadius.circular(3),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    entry.value.toString(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: isDarkMode ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                  Text(
                                    '${percentage.toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isDarkMode ? Colors.white70 : Colors.black54,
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
            
            SizedBox(height: 32),
          ],
        );
      }),
    );
  }

  Widget _buildStatCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
    required String percentage,
    required String trend,
    required bool trendUp,
    required bool isDarkMode,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? Color(0xFF1F2937) : Colors.white,
        borderRadius: BorderRadius.circular(12),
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
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: trendUp 
                        ? Colors.green.withOpacity(0.1) 
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        trendUp ? Icons.arrow_upward : Icons.arrow_downward,
                        color: trendUp ? Colors.green : Colors.red,
                        size: 14,
                      ),
                      SizedBox(width: 4),
                      Text(
                        trend,
                        style: TextStyle(
                          color: trendUp ? Colors.green : Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                color: isDarkMode ? Colors.white70 : Colors.black54,
              ),
            ),
            SizedBox(height: 14),
            Text(
              '$percentage% of total rides',
              style: TextStyle(
                fontSize: 13,
                color: isDarkMode ? Colors.white60 : Colors.black45,
              ),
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
    required bool isDarkMode,
  }) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: isDarkMode ? Color(0xFF1F2937) : Colors.white,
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDarkMode ? Colors.white10 : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.more_horiz,
                    color: isDarkMode ? Colors.white60 : Colors.black54,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          Divider(color: isDarkMode ? Colors.white10 : Colors.grey.shade200),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, bool isDarkMode) {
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
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: isDarkMode ? Colors.white70 : Colors.black87,
          ),
        ),
      ],
    );
  }
}