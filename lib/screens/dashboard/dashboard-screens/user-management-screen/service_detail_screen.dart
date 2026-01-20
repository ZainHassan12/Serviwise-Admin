import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'controller/service_detail_controller.dart';

class ServiceDetailScreen extends StatelessWidget {
  final ServiceDetailController ctrl = Get.put(ServiceDetailController());
  final dateFmt = DateFormat('MMM dd, yyyy \'at\' hh:mm a');

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isMobile = screenSize.width < 650;

    return Scaffold(
      backgroundColor: Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          'Service Details',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1976D2), Color(0xFF1565C0), Color(0xFF0D47A1)],
            ),
          ),
        ),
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
              onPressed: () => ctrl.refreshData(),
              tooltip: 'Refresh Data',
              splashRadius: 20,
            ),
          ),
          SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (ctrl.isLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Color(0xFF1976D2)),
                SizedBox(height: 16),
                Text(
                  'Loading service details...',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 16),
                ),
              ],
            ),
          );
        }

        if (ctrl.sessionData.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Color(0xFFEF4444)),
                SizedBox(height: 16),
                Text(
                  'Session not found',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'The requested session could not be loaded',
                  style: TextStyle(color: Color(0xFF64748B)),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSessionInfoCard(isMobile),
              SizedBox(height: 15),
              isMobile
                  ? Column(
                    children: [
                      _buildParticipantsSection(isMobile),
                      SizedBox(height: 16),
                      _buildRatingsSection(isMobile),
                    ],
                  )
                  : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 350,
                          child: _buildParticipantsSection(isMobile),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: SizedBox(
                          height: 350, // ⬅ Same height as participant
                          child: _buildRatingsSection(isMobile),
                        ),
                      ),
                    ],
                  ),

              SizedBox(height: 15),
              _buildConversationSection(isMobile),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSessionInfoCard(bool isMobile) {
    final session = ctrl.sessionData;
    final status = session['status']?.toString().toLowerCase() ?? 'unknown';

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
      'accepted': {
        'color': Color(0xFF8B5CF6),
        'icon': Icons.handshake,
        'label': 'Accepted',
      },
    };

    final config = statusConfig[status] ?? statusConfig['pending']!;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF1976D2).withOpacity(0.3),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.receipt_long, color: Colors.white, size: 28),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Service Session',
                      style: TextStyle(
                        fontSize: isMobile ? 18 : 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: config['color'],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(config['icon'], size: 12, color: Colors.white),
                          SizedBox(width: 6),
                          Text(
                            config['label'],
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          _buildSessionDetail(
            'Session ID',
            ctrl.sessionId,
            Icons.badge,
            isMobile,
          ),
          SizedBox(height: 8),
          if (session['createdAt'] != null)
            _buildSessionDetail(
              'Started At',
              dateFmt.format(session['createdAt'].toDate()),
              Icons.schedule,
              isMobile,
            ),
          SizedBox(height: 8),
          if (session['updatedAt'] != null)
            _buildSessionDetail(
              'Last Updated',
              dateFmt.format(session['updatedAt'].toDate()),
              Icons.update,
              isMobile,
            ),
        ],
      ),
    );
  }

  Widget _buildSessionDetail(
    String label,
    String value,
    IconData icon,
    bool isMobile,
  ) {
    return Row(
      children: [
        Icon(icon, size: 15, color: Colors.white.withOpacity(0.9)),
        SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: isMobile ? 12 : 14,
            color: Colors.white.withOpacity(0.9),
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: isMobile ? 12 : 14,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildParticipantsSection(bool isMobile) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            padding: EdgeInsets.all(10),
            child: Row(
              children: [
                Icon(Icons.people, color: Color(0xFF1976D2), size: 24),
                SizedBox(width: 8),
                Text(
                  'Participants',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: Color(0xFFE2E8F0)),
          Obx(
            () => _buildParticipantTile(
              title: 'Service User',
              user: ctrl.userData.value,
              color: Color(0xFF3B82F6),
              icon: Icons.person,
              isMobile: isMobile,
            ),
          ),
          Divider(
            height: 1,
            color: Color(0xFFE2E8F0),
            indent: 20,
            endIndent: 20,
          ),
          Obx(
            () => _buildParticipantTile(
              title: 'Service Provider',
              user: ctrl.providerData.value,
              color: Color(0xFF10B981),
              icon: Icons.drive_eta,
              isMobile: isMobile,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantTile({
    required String title,
    required Map<String, dynamic> user,
    required Color color,
    required IconData icon,
    required bool isMobile,
  }) {
    if (user.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(10),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: color,
                      fontSize: isMobile ? 12 : 14,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Loading...',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: isMobile ? 13 : 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.all(10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Center(
              child: Text(
                user['name']?.toString().isNotEmpty == true
                    ? user['name'].toString()[0].toUpperCase()
                    : '?',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: color,
                    fontSize: isMobile ? 12 : 16,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  user['name']?.toString() ?? 'Unknown User',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: isMobile ? 14 : 18,
                    color: Color(0xFF1E293B),
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.phone, size: 14, color: Color(0xFF64748B)),
                    SizedBox(width: 6),
                    Text(
                      user['phoneNumber']?.toString() ?? 'No phone number',
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: isMobile ? 10 : 14,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      Icons.perm_identity,
                      size: 14,
                      color: Color(0xFF64748B),
                    ),
                    SizedBox(width: 6),
                    Text(
                      user['id']?.toString() ?? 'No Id',
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: isMobile ? 10 : 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingsSection(bool isMobile) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            padding: EdgeInsets.all(10),
            child: Row(
              children: [
                Icon(Icons.star, color: Color(0xFFF59E0B), size: 24),
                SizedBox(width: 8),
                Text(
                  'Ratings & Feedback',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: Color(0xFFE2E8F0)),
          Obx(
            () =>
                ctrl.userRating.value.isNotEmpty
                    ? _buildRatingTile(
                      title: 'User Rating',
                      rating: ctrl.userRating.value,
                      color: Color(0xFF3B82F6),
                      icon: Icons.person,
                      isMobile: isMobile,
                    )
                    : _buildNoRatingTile(
                      'User Rating',
                      Color(0xFF3B82F6),
                      Icons.person,
                      isMobile,
                    ),
          ),
          Divider(
            height: 1,
            color: Color(0xFFE2E8F0),
            indent: 20,
            endIndent: 20,
          ),
          Obx(
            () =>
                ctrl.providerRating.value.isNotEmpty
                    ? _buildRatingTile(
                      title: 'Provider Rating',
                      rating: ctrl.providerRating.value,
                      color: Color(0xFF10B981),
                      icon: Icons.drive_eta,
                      isMobile: isMobile,
                    )
                    : _buildNoRatingTile(
                      'Provider Rating',
                      Color(0xFF10B981),
                      Icons.drive_eta,
                      isMobile,
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingTile({
    required String title,
    required Map<String, dynamic> rating,
    required Color color,
    required IconData icon,
    required bool isMobile,
  }) {
    final ratingValue = rating['rating']?.toDouble() ?? 0.0;
    final feedback =
        rating['feedback'] == ''
            ? 'No feedback provided'
            : rating['feedback'].toString();
    final timestamp = rating['timestamp'];

    return Padding(
      padding: EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                  fontWeight: FontWeight.w600,
                  color: color,
                  fontSize: isMobile ? 12 : 14,
                ),
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Color(0xFFF59E0B).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star, color: Color(0xFFF59E0B), size: 14),
                    SizedBox(width: 4),
                    Text(
                      ratingValue.toStringAsFixed(1),
                      style: TextStyle(
                        color: Color(0xFFF59E0B),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Feedback:',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  feedback,
                  style: TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: isMobile ? 12 : 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          if (timestamp != null) ...[
            SizedBox(height: 5),
            Row(
              children: [
                Icon(Icons.access_time, size: 10, color: Color(0xFF94A3B8)),
                SizedBox(width: 4),
                Text(
                  dateFmt.format(timestamp.toDate()),
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 10),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNoRatingTile(
    String title,
    Color color,
    IconData icon,
    bool isMobile,
  ) {
    return Padding(
      padding: EdgeInsets.all(20),
      child: Row(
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
              fontWeight: FontWeight.w600,
              color: color,
              fontSize: isMobile ? 14 : 16,
            ),
          ),
          Spacer(),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Color(0xFF94A3B8).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'No rating yet',
              style: TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConversationSection(bool isMobile) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            padding: EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(Icons.chat, color: Color(0xFF8B5CF6), size: 24),
                SizedBox(width: 8),
                Text(
                  'Conversation',
                  style: TextStyle(
                    fontSize: isMobile ? 18 : 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Spacer(),
                Obx(
                  () => Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Color(0xFF8B5CF6).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${ctrl.messages.length} messages',
                      style: TextStyle(
                        color: Color(0xFF8B5CF6),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: Color(0xFFE2E8F0)),
          Obx(() {
            if (ctrl.messages.isEmpty) {
              return Padding(
                padding: EdgeInsets.all(40),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 48,
                        color: Color(0xFF94A3B8),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No conversation yet',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'No messages were exchanged during this session',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF94A3B8),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }

            return Container(
              height: 400,
              child: ListView.separated(
                padding: EdgeInsets.all(16),
                itemCount: ctrl.messages.length,
                separatorBuilder: (_, __) => SizedBox(height: 12),
                itemBuilder: (_, index) {
                  final message = ctrl.messages[index];
                  return _buildMessageBubble(message, isMobile);
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message, bool isMobile) {
    final isFromUser = message['senderId'] == ctrl.sessionData['userId'];
    final senderName = message['senderName']?.toString() ?? 'Unknown';
    final content = message['content']?.toString() ?? '';
    final timestamp = message['timestamp'];

    return Row(
      mainAxisAlignment:
          isFromUser ? MainAxisAlignment.start : MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (isFromUser) ...[
          CircleAvatar(
            radius: 16,
            backgroundColor: Color(0xFF3B82F6).withOpacity(0.1),
            child: Text(
              senderName.isNotEmpty ? senderName[0].toUpperCase() : 'U',
              style: TextStyle(
                color: Color(0xFF3B82F6),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          SizedBox(width: 8),
        ],
        Flexible(
          child: Container(
            constraints: BoxConstraints(maxWidth: Get.width * 0.7),
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color:
                  isFromUser
                      ? Color(0xFF3B82F6).withOpacity(0.1)
                      : Color(0xFF10B981).withOpacity(0.1),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(isFromUser ? 4 : 16),
                bottomRight: Radius.circular(isFromUser ? 16 : 4),
              ),
              border: Border.all(
                color:
                    isFromUser
                        ? Color(0xFF3B82F6).withOpacity(0.2)
                        : Color(0xFF10B981).withOpacity(0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color:
                            isFromUser ? Color(0xFF3B82F6) : Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isFromUser ? 'User' : 'Provider',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      senderName,
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6),
                Text(
                  content,
                  style: TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: isMobile ? 14 : 15,
                    height: 1.4,
                  ),
                ),
                if (timestamp != null) ...[
                  SizedBox(height: 4),
                  Text(
                    DateFormat('MMM dd, hh:mm a').format(timestamp.toDate()),
                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (!isFromUser) ...[
          SizedBox(width: 8),
          CircleAvatar(
            radius: 16,
            backgroundColor: Color(0xFF10B981).withOpacity(0.1),
            child: Text(
              senderName.isNotEmpty ? senderName[0].toUpperCase() : 'P',
              style: TextStyle(
                color: Color(0xFF10B981),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
