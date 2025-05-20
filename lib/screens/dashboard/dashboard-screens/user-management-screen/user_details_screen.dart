import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'controller/user_detail_controller.dart';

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
        title: Text(
          user.name,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.blue[700],
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: () => ctrl.fetchSessions(),
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: Container(
        color: Colors.grey[50],
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildUserInfoCard(user, isMobile),
              SizedBox(height: 24),
              _buildRideHistoryHeader(context, isMobile),
              SizedBox(height: 16),
              Expanded(
                child: _buildRideHistoryList(isMobile),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Displays user's avatar, name, and phone number (instead of email).
  Widget _buildUserInfoCard(dynamic user, bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: Colors.blue[100],
                radius: isMobile ? 28 : 36,
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                  style: TextStyle(
                    color: Colors.blue[800],
                    fontWeight: FontWeight.bold,
                    fontSize: isMobile ? 20 : 24,
                  ),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: TextStyle(
                        fontSize: isMobile ? 20 : 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[800],
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.phone_outlined, size: 18, color: Colors.blue[400]),
                        SizedBox(width: 8),
                        Text(
                          user.phoneNumber,
                          style: TextStyle(
                            fontSize: isMobile ? 14 : 16,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.person_outline, size: 18, color: Colors.blue[400]),
                        SizedBox(width: 8),
                        Text(
                          'User ID: ${user.id}',
                          style: TextStyle(
                            fontSize: isMobile ? 14 : 16,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Header showing "Ride History" and count of sessions.
  Widget _buildRideHistoryHeader(BuildContext context, bool isMobile) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Ride History',
          style: TextStyle(
            fontSize: isMobile ? 18 : 20,
            fontWeight: FontWeight.w600,
            color: Colors.blue[800],
          ),
        ),
        Obx(() {
          return Text(
            '${ctrl.sessions.length} rides',
            style: TextStyle(
              fontSize: isMobile ? 14 : 16,
              color: Colors.grey[600],
            ),
          );
        }),
      ],
    );
  }

  /// Builds the list of rides (sessions). If none, shows a "No rides found" placeholder.
  Widget _buildRideHistoryList(bool isMobile) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Obx(() {
          final sessions = ctrl.sessions;

          if (sessions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.directions_car_outlined,
                    size: 64,
                    color: Colors.blue[300],
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No rides found',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.symmetric(vertical: 8),
            itemCount: sessions.length,
            separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey[200]),
            itemBuilder: (_, i) {
              final s = sessions[i];
              return _buildRideHistoryItem(s, isMobile);
            },
          );
        }),
      ),
    );
  }

  /// Builds a single ride history row, showing status, provider ID, and timestamp.
  Widget _buildRideHistoryItem(dynamic s, bool isMobile) {
    // Map ride statuses to colors
    final Map<String, Color> statusColors = {
      'completed': Colors.green,
      'pending': Colors.orange,
      'cancelled': Colors.red,
      'active': Colors.blue,
    };

    final Color statusColor = statusColors[s.status.toLowerCase()] ?? Colors.grey;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 24,
        vertical: 12,
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: statusColor.withOpacity(0.3)),
            ),
            child: Text(
              s.status,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.w600,
                fontSize: isMobile ? 12 : 14,
              ),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.person, size: 16, color: Colors.blue),
                    SizedBox(width: 4),
                    Text(
                      'Provider: ${s.otherParty.isEmpty ? 'Unknown' : s.otherParty}',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: isMobile ? 14 : 16,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 16, color: Colors.blue[400]),
                    SizedBox(width: 4),
                    Text(
                      dateFmt.format(s.createdAt),
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: isMobile ? 12 : 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.blue),
            onPressed: () {
              Get.snackbar(
                'Ride Details',
                'Viewing detailed information for ride ${s.id}',
                backgroundColor: Colors.blue[50],
                colorText: Colors.blue[800],
              );
            },
          ),
        ],
      ),
    );
  }
}