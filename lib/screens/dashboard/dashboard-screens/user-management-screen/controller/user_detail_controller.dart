import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:serviwise_admin_webapp/utils/constants/logger.dart';
import 'user_management_controller.dart';

class SessionModel {
  final String id;
  final String status;
  final String otherPartyId;
  final String otherPartyName;
  final String otherPartyPhone;
  final DateTime createdAt;
  final DateTime updatedAt;
  final double amount; // Added amount field

  SessionModel({
    required this.id,
    required this.status,
    required this.otherPartyId,
    required this.otherPartyName,
    required this.otherPartyPhone,
    required this.createdAt,
    required this.updatedAt,
    required this.amount, // Added amount parameter
  });
}

class UserDetailController extends GetxController {
  late final UserModel user;

  final userSessions = <SessionModel>[].obs;
  final providerSessions = <SessionModel>[].obs;

  /// Filtered sessions based on date range
  final filteredUserSessions = <SessionModel>[].obs;
  final filteredProviderSessions = <SessionModel>[].obs;

  /// Currently selected tab ('user' or 'provider')
  final selectedTab = 'user'.obs;

  /// Date filter variables
  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();
  final isDateFilterApplied = false.obs;

  /// Loading states
  final isLoadingUserSessions = false.obs;
  final isLoadingProviderSessions = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Extract user from the arguments map
    if (Get.arguments is Map && Get.arguments['user'] is UserModel) {
      user = Get.arguments['user'];

      // Initialize filtered sessions
      filteredUserSessions.assignAll(userSessions);
      filteredProviderSessions.assignAll(providerSessions);

      // Fetch both types of sessions
      fetchBothSessions();
    } else {
      Logger.error('Invalid arguments passed to UserDetailController');
      Get.back(); // Return to previous screen
    }
  }

  /// Get total earnings as provider (sum of completed provider sessions)
  double get totalEarnings {
    final sessions =
        isDateFilterApplied.value ? filteredProviderSessions : providerSessions;
    return sessions
        .where((session) => session.status.toLowerCase() == 'completed')
        .fold(0.0, (sum, session) => sum + session.amount);
  }

  /// Get total spending as user (sum of completed user sessions)
  double get totalSpending {
    final sessions =
        isDateFilterApplied.value ? filteredUserSessions : userSessions;
    return sessions
        .where((session) => session.status.toLowerCase() == 'completed')
        .fold(0.0, (sum, session) => sum + session.amount);
  }

  /// Format amount in PKR currency
  String formatPKR(double amount) {
    final formatter = NumberFormat.currency(symbol: 'PKR ', decimalDigits: 0);
    return formatter.format(amount);
  }

  void switchTab(String tab) {
    selectedTab.value = tab;
  }

  void setStartDate(DateTime date) {
    startDate.value = DateTime(date.year, date.month, date.day);

    // If end date is before start date, clear it
    if (endDate.value != null && endDate.value!.isBefore(startDate.value!)) {
      endDate.value = null;
    }
  }

  void setEndDate(DateTime date) {
    // Set end date to end of day (23:59:59)
    endDate.value = DateTime(date.year, date.month, date.day, 23, 59, 59);
  }

  /// Apply date range filter
  void applyDateFilter() {
    if (startDate.value == null && endDate.value == null) {
      clearDateFilter();
      return;
    }

    isDateFilterApplied.value = true;
    _applyFilterToSessions();
    Logger.info('Applied date filter: ${startDate.value} to ${endDate.value}');
  }

  /// Clear date range filter
  void clearDateFilter() {
    startDate.value = null;
    endDate.value = null;
    isDateFilterApplied.value = false;

    // Reset filtered sessions to show all
    filteredUserSessions.assignAll(userSessions);
    filteredProviderSessions.assignAll(providerSessions);

    Logger.info('Cleared date filter');
  }

  /// Apply filter logic to sessions
  void _applyFilterToSessions() {
    final start = startDate.value;
    final end = endDate.value;

    // Filter user sessions
    filteredUserSessions.assignAll(
      userSessions
          .where((session) => _isSessionInDateRange(session, start, end))
          .toList(),
    );

    // Filter provider sessions
    filteredProviderSessions.assignAll(
      providerSessions
          .where((session) => _isSessionInDateRange(session, start, end))
          .toList(),
    );
  }

  /// Check if session's updatedAt is within the date range
  bool _isSessionInDateRange(
    SessionModel session,
    DateTime? start,
    DateTime? end,
  ) {
    final sessionDate = session.updatedAt;

    if (start == null && end == null) return true;

    // If only start date is set
    if (start != null && end == null) {
      return sessionDate.isAfter(start) || _isSameDay(sessionDate, start);
    }

    // If only end date is set
    if (start == null && end != null) {
      return sessionDate.isBefore(end) || _isSameDay(sessionDate, end);
    }

    // Both dates are set
    if (start != null && end != null) {
      return (sessionDate.isAfter(start) || _isSameDay(sessionDate, start)) &&
          (sessionDate.isBefore(end) || _isSameDay(sessionDate, end));
    }

    return false;
  }

  /// Helper method to check if two dates are on the same day
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  /// Get current sessions to display based on filter state
  List<SessionModel> getCurrentDisplaySessions() {
    if (selectedTab.value == 'user') {
      return isDateFilterApplied.value ? filteredUserSessions : userSessions;
    } else {
      return isDateFilterApplied.value
          ? filteredProviderSessions
          : providerSessions;
    }
  }

  /// Get current user sessions based on filter state
  List<SessionModel> get currentUserSessions {
    return isDateFilterApplied.value ? filteredUserSessions : userSessions;
  }

  /// Get current provider sessions based on filter state
  List<SessionModel> get currentProviderSessions {
    return isDateFilterApplied.value
        ? filteredProviderSessions
        : providerSessions;
  }

  /// Fetch sessions for both roles (user and provider)
  Future<void> fetchBothSessions() async {
    await Future.wait([fetchUserSessions(), fetchProviderSessions()]);

    // Apply existing filter if any
    if (isDateFilterApplied.value) {
      _applyFilterToSessions();
    }
  }

  /// Fetch all sessions where 'userId' == this.user.id (user taking rides)
  Future<void> fetchUserSessions() async {
    isLoadingUserSessions.value = true;
    Logger.info('Fetching USER sessions for ${user.id}');

    try {
      final snap =
          await FirebaseFirestore.instance
              .collection('sessions')
              .where('userId', isEqualTo: user.id)
              .orderBy('updatedAt', descending: true)
              .get();

      final List<SessionModel> sessions = [];

      for (final doc in snap.docs) {
        final data = doc.data();
        final providerId = data['providerId'] as String? ?? '';

        // Fetch provider details
        final providerDetails = await _fetchUserDetails(providerId);

        sessions.add(
          SessionModel(
            id: doc.id,
            status: data['status'] as String? ?? 'unknown',
            otherPartyId: providerId,
            otherPartyName: providerDetails['name'] ?? 'Unknown Provider',
            otherPartyPhone: providerDetails['phone'] ?? 'N/A',
            createdAt: _parseTimestamp(data['createdAt']),
            updatedAt: _parseTimestamp(data['updatedAt']),
            amount: _parseAmount(data['amount']), // Parse amount field
          ),
        );
      }

      userSessions.assignAll(sessions);

      // Update filtered sessions if no filter is applied
      if (!isDateFilterApplied.value) {
        filteredUserSessions.assignAll(sessions);
      }

      Logger.success(
        'Fetched ${sessions.length} USER sessions for ${user.name}',
      );
    } catch (e) {
      Logger.error('Error fetching USER sessions: $e');
      userSessions.clear();
      filteredUserSessions.clear();
    } finally {
      isLoadingUserSessions.value = false;
    }
  }

  /// Fetch all sessions where 'providerId' == this.user.id (user providing rides)
  Future<void> fetchProviderSessions() async {
    isLoadingProviderSessions.value = true;
    Logger.info('Fetching PROVIDER sessions for ${user.id}');

    try {
      final snap =
          await FirebaseFirestore.instance
              .collection('sessions')
              .where('providerId', isEqualTo: user.id)
              .orderBy('updatedAt', descending: true)
              .get();

      final List<SessionModel> sessions = [];

      for (final doc in snap.docs) {
        final data = doc.data();
        final userId = data['userId'] as String? ?? '';

        // Fetch user details
        final userDetails = await _fetchUserDetails(userId);

        sessions.add(
          SessionModel(
            id: doc.id,
            status: data['status'] as String? ?? 'unknown',
            otherPartyId: userId,
            otherPartyName: userDetails['name'] ?? 'Unknown User',
            otherPartyPhone: userDetails['phone'] ?? 'N/A',
            createdAt: _parseTimestamp(data['createdAt']),
            updatedAt: _parseTimestamp(data['updatedAt']),
            amount: _parseAmount(data['amount']), // Parse amount field
          ),
        );
      }

      providerSessions.assignAll(sessions);

      // Update filtered sessions if no filter is applied
      if (!isDateFilterApplied.value) {
        filteredProviderSessions.assignAll(sessions);
      }

      Logger.success(
        'Fetched ${sessions.length} PROVIDER sessions for ${user.name}',
      );
    } catch (e) {
      Logger.error('Error fetching PROVIDER sessions: $e');
      providerSessions.clear();
      filteredProviderSessions.clear();
    } finally {
      isLoadingProviderSessions.value = false;
    }
  }

  /// Fetch user details (name and phone) from Firestore
  Future<Map<String, String>> _fetchUserDetails(String userId) async {
    if (userId.isEmpty) {
      return {'name': 'Unknown', 'phone': 'N/A'};
    }

    try {
      final userDoc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(userId)
              .get();

      if (userDoc.exists) {
        final userData = userDoc.data();
        return {
          'name': userData?['name'] as String? ?? 'Unknown',
          'phone': userData?['phoneNumber'] as String? ?? 'N/A',
        };
      }
    } catch (e) {
      Logger.error('Error fetching user details for $userId: $e');
    }

    return {'name': 'Unknown', 'phone': 'N/A'};
  }

  /// Helper method to parse amount safely
  double _parseAmount(dynamic amount) {
    if (amount == null) return 0.0;

    try {
      if (amount is double) {
        return amount;
      } else if (amount is int) {
        return amount.toDouble();
      } else if (amount is String) {
        return double.tryParse(amount) ?? 0.0;
      }
    } catch (e) {
      Logger.error('Error parsing amount: $e');
    }

    return 0.0;
  }

  /// Helper method to parse Firestore timestamps safely
  DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp == null) return DateTime.now();

    try {
      if (timestamp is Timestamp) {
        return timestamp.toDate();
      } else if (timestamp is String) {
        return DateTime.parse(timestamp);
      } else if (timestamp is int) {
        return DateTime.fromMillisecondsSinceEpoch(timestamp);
      }
    } catch (e) {
      Logger.error('Error parsing timestamp: $e');
    }

    return DateTime.now();
  }

  /// Get total rides count across both roles (filtered or unfiltered)
  int get totalRidesCount =>
      currentUserSessions.length + currentProviderSessions.length;

  /// Check if currently loading any sessions
  bool get isLoading =>
      isLoadingUserSessions.value || isLoadingProviderSessions.value;

  /// Refresh all data
  Future<void> refreshAll() async {
    await fetchBothSessions();
  }

  /// Get session statistics for the user (based on current filter)
  Map<String, int> getUserSessionStats() {
    final sessions = currentUserSessions;
    final userStats = _getSessionStatsByRole(sessions);
    return {
      'total_as_user': sessions.length,
      'completed_as_user': userStats['completed'] ?? 0,
      'pending_as_user': userStats['pending'] ?? 0,
      'cancelled_as_user': userStats['cancelled'] ?? 0,
      'active_as_user': userStats['active'] ?? 0,
    };
  }

  /// Get session statistics for the provider (based on current filter)
  Map<String, int> getProviderSessionStats() {
    final sessions = currentProviderSessions;
    final providerStats = _getSessionStatsByRole(sessions);
    return {
      'total_as_provider': sessions.length,
      'completed_as_provider': providerStats['completed'] ?? 0,
      'pending_as_provider': providerStats['pending'] ?? 0,
      'cancelled_as_provider': providerStats['cancelled'] ?? 0,
      'active_as_provider': providerStats['active'] ?? 0,
    };
  }

  /// Helper method to get statistics by session status
  Map<String, int> _getSessionStatsByRole(List<SessionModel> sessions) {
    final Map<String, int> stats = {
      'completed': 0,
      'pending': 0,
      'cancelled': 0,
      'active': 0,
    };

    for (final session in sessions) {
      final status = session.status.toLowerCase();
      if (stats.containsKey(status)) {
        stats[status] = stats[status]! + 1;
      }
    }

    return stats;
  }

  /// Get combined statistics for both roles (based on current filter)
  Map<String, dynamic> getCombinedStats() {
    return {
      'total_rides': totalRidesCount,
      'as_user': getUserSessionStats(),
      'as_provider': getProviderSessionStats(),
      'filter_applied': isDateFilterApplied.value,
      'date_range':
          isDateFilterApplied.value
              ? {
                'start': startDate.value?.toIso8601String(),
                'end': endDate.value?.toIso8601String(),
              }
              : null,
      'total_earnings': totalEarnings,
      'total_spending': totalSpending,
    };
  }

  /// Get date filter summary text
  String getDateFilterSummary() {
    if (!isDateFilterApplied.value) return 'All dates';

    final start = startDate.value;
    final end = endDate.value;

    if (start != null && end != null) {
      return '${DateFormat.yMd().format(start)} - ${DateFormat.yMd().format(end)}';
    } else if (start != null) {
      return 'From ${DateFormat.yMd().format(start)}';
    } else if (end != null) {
      return 'Until ${DateFormat.yMd().format(end)}';
    }

    return 'All dates';
  }

  bool get isDateRangeValid {
    if (startDate.value == null || endDate.value == null) return true;
    return !startDate.value!.isAfter(endDate.value!);
  }

  void applyPredefinedDateRange(String range) {
    final now = DateTime.now();
    DateTime? start;
    DateTime? end = DateTime(now.year, now.month, now.day, 23, 59, 59);

    switch (range) {
      case 'today':
        start = DateTime(now.year, now.month, now.day);
        break;
      case 'yesterday':
        final yesterday = now.subtract(Duration(days: 1));
        start = DateTime(yesterday.year, yesterday.month, yesterday.day);
        end = DateTime(
          yesterday.year,
          yesterday.month,
          yesterday.day,
          23,
          59,
          59,
        );
        break;
      case 'last7days':
        start = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(Duration(days: 6));
        break;
      case 'last30days':
        start = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(Duration(days: 29));
        break;
      case 'thisMonth':
        start = DateTime(now.year, now.month, 1);
        break;
      case 'lastMonth':
        final lastMonth = DateTime(now.year, now.month - 1, 1);
        start = lastMonth;
        end = DateTime(
          now.year,
          now.month,
          0,
          23,
          59,
          59,
        ); // Last day of previous month
        break;
      default:
        return;
    }

    startDate.value = start;
    endDate.value = end;
    applyDateFilter();
  }
}
