import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:serviwise_admin_webapp/utils/constants/logger.dart';

class AnalyticsController extends GetxController {
  // Stats observables
  final completed = 0.obs;
  final accepted = 0.obs;
  final ongoing = 0.obs;
  final cancelled = <String, int>{}.obs;
  final totalAmount = 0.0.obs;

  // Top providers and users observables
  final topProviders = <TopUserData>[].obs;
  final topUsers = <TopUserData>[].obs;
  final isLoadingTopData = false.obs;
  final selectedTab = 'providers'.obs; // 'providers' or 'users'

  // Date range filtering
  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();
  final isLoadingStats = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchStats();
    fetchTopProvidersAndUsers();
  }

  /// Set start date for filtering
  void setStartDate(DateTime date) {
    startDate.value = DateTime(date.year, date.month, date.day, 0, 0, 0);
    _refreshData();
  }

  /// Set end date for filtering
  void setEndDate(DateTime date) {
    endDate.value = DateTime(date.year, date.month, date.day, 23, 59, 59);
    _refreshData();
  }

  /// Clear date range filter
  void clearDateRange() {
    startDate.value = null;
    endDate.value = null;
    _refreshData();
  }

  /// Set quick date ranges
  void setQuickDateRange(String range) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (range) {
      case 'today':
        startDate.value = today;
        endDate.value = DateTime(now.year, now.month, now.day, 23, 59, 59);
        break;

      case 'yesterday':
        final yesterday = today.subtract(Duration(days: 1));
        startDate.value = yesterday;
        endDate.value = DateTime(
          yesterday.year,
          yesterday.month,
          yesterday.day,
          23,
          59,
          59,
        );
        break;

      case 'thisWeek':
        final weekStart = today.subtract(Duration(days: today.weekday - 1));
        startDate.value = weekStart;
        endDate.value = DateTime(now.year, now.month, now.day, 23, 59, 59);
        break;

      case 'lastWeek':
        final lastWeekEnd = today.subtract(Duration(days: today.weekday));
        final lastWeekStart = lastWeekEnd.subtract(Duration(days: 6));
        startDate.value = lastWeekStart;
        endDate.value = DateTime(
          lastWeekEnd.year,
          lastWeekEnd.month,
          lastWeekEnd.day,
          23,
          59,
          59,
        );
        break;

      case 'thisMonth':
        startDate.value = DateTime(now.year, now.month, 1);
        endDate.value = DateTime(now.year, now.month, now.day, 23, 59, 59);
        break;

      case 'lastMonth':
        final lastMonth = DateTime(now.year, now.month - 1, 1);
        final lastMonthEnd = DateTime(now.year, now.month, 0);
        startDate.value = lastMonth;
        endDate.value = DateTime(
          lastMonthEnd.year,
          lastMonthEnd.month,
          lastMonthEnd.day,
          23,
          59,
          59,
        );
        break;

      case 'last7Days':
        startDate.value = today.subtract(Duration(days: 6));
        endDate.value = DateTime(now.year, now.month, now.day, 23, 59, 59);
        break;

      case 'last30Days':
        startDate.value = today.subtract(Duration(days: 29));
        endDate.value = DateTime(now.year, now.month, now.day, 23, 59, 59);
        break;
    }

    _refreshData();
  }

  /// Get display text for selected date range
  String getDateRangeDisplayText() {
    if (startDate.value == null && endDate.value == null) {
      return 'All Time';
    }

    String formatDate(DateTime date) {
      return '${date.day}/${date.month}/${date.year}';
    }

    if (startDate.value != null && endDate.value != null) {
      return '${formatDate(startDate.value!)} - ${formatDate(endDate.value!)}';
    } else if (startDate.value != null) {
      return 'From ${formatDate(startDate.value!)}';
    } else if (endDate.value != null) {
      return 'Until ${formatDate(endDate.value!)}';
    }

    return 'All Time';
  }

  /// Refresh all data when date range changes
  void _refreshData() {
    fetchStats();
    fetchTopProvidersAndUsers();
  }

  /// Build query with date range filter
  Query _buildFilteredQuery(CollectionReference collection) {
    Query query = collection;

    if (startDate.value != null) {
      query = query.where(
        'createdAt',
        isGreaterThanOrEqualTo: Timestamp.fromDate(startDate.value!),
      );
    }

    if (endDate.value != null) {
      query = query.where(
        'createdAt',
        isLessThanOrEqualTo: Timestamp.fromDate(endDate.value!),
      );
    }

    return query;
  }

  /// Fetch analytics statistics with date range filtering
  Future<void> fetchStats() async {
    Logger.info('Starting to fetch ride statistics with date range filter');
    isLoadingStats.value = true;

    try {
      final sessionsCollection = FirebaseFirestore.instance.collection(
        'sessions',
      );

      // Build base query with date filter
      Query baseQuery = _buildFilteredQuery(sessionsCollection);

      // Fetch completed sessions
      final completedQuery = baseQuery.where('status', isEqualTo: 'completed');
      final compSnap = await completedQuery.get();
      completed.value = compSnap.size;

      // Calculate total amount from completed sessions
      double amountSum = 0.0;
      for (var doc in compSnap.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final amount =
            (data['amount'] is int)
                ? (data['amount'] as int).toDouble()
                : (data['amount'] is double)
                ? data['amount'] as double
                : 0.0;
        amountSum += amount;
      }
      totalAmount.value = amountSum;

      // Fetch accepted sessions
      final acceptedQuery = baseQuery.where('status', isEqualTo: 'accepted');
      final accSnap = await acceptedQuery.get();
      accepted.value = accSnap.size;

      // Fetch ongoing sessions
      final ongoingQuery = baseQuery.where('status', isEqualTo: 'ongoing');
      final ongSnap = await ongoingQuery.get();
      ongoing.value = ongSnap.size;

      // Fetch cancelled sessions and their reasons
      final cancelledQuery = baseQuery.where('status', isEqualTo: 'cancelled');
      final canSnap = await cancelledQuery.get();
      final reasons = <String, int>{};
      for (var doc in canSnap.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final reason = data['cancelReason'] as String? ?? 'Unknown';
        reasons[reason] = (reasons[reason] ?? 0) + 1;
      }
      cancelled.assignAll(reasons);

      Logger.success(
        'Fetched stats with date range filter: completed=${completed.value}, accepted=${accepted.value}, ongoing=${ongoing.value}, cancelled=${cancelled.length}, totalAmount=${totalAmount.value}',
      );
    } catch (e) {
      Logger.error('Error fetching stats: $e');
    } finally {
      isLoadingStats.value = false;
    }
  }

  /// Fetch top providers and users with date range filtering
  Future<void> fetchTopProvidersAndUsers() async {
    Logger.info(
      'Starting to fetch top providers and users with date range filter',
    );
    isLoadingTopData.value = true;

    try {
      final sessionsCol = FirebaseFirestore.instance.collection('sessions');
      final usersCol = FirebaseFirestore.instance.collection('users');

      // Build query for completed sessions with date filter
      Query completedQuery = _buildFilteredQuery(
        sessionsCol,
      ).where('status', isEqualTo: 'completed');

      final completedSessions = await completedQuery.get();

      // Count sessions per provider and user
      Map<String, int> providerCounts = {};
      Map<String, int> userCounts = {};

      for (var doc in completedSessions.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final providerId = data['providerId'] as String?;
        final userId = data['userId'] as String?;

        if (providerId != null) {
          providerCounts[providerId] = (providerCounts[providerId] ?? 0) + 1;
        }

        if (userId != null) {
          userCounts[userId] = (userCounts[userId] ?? 0) + 1;
        }
      }

      // Get top 3 providers
      final topProviderIds =
          providerCounts.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

      final top3ProviderIds = topProviderIds.take(3).toList();

      // Get top 3 users
      final topUserIds =
          userCounts.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

      final top3UserIds = topUserIds.take(3).toList();

      // Fetch provider details
      List<TopUserData> providerDataList = [];
      for (var entry in top3ProviderIds) {
        try {
          final userDoc = await usersCol.doc(entry.key).get();
          if (userDoc.exists) {
            final userData = userDoc.data() as Map<String, dynamic>;
            providerDataList.add(
              TopUserData(
                id: entry.key,
                name: userData['name'] ?? 'Unknown Provider',
                number: userData['phoneNumber'] ?? '',
                completedSessions: entry.value,
              ),
            );
          }
        } catch (e) {
          Logger.error('Error fetching provider ${entry.key}: $e');
        }
      }

      // Fetch user details
      List<TopUserData> userDataList = [];
      for (var entry in top3UserIds) {
        try {
          final userDoc = await usersCol.doc(entry.key).get();
          if (userDoc.exists) {
            final userData = userDoc.data() as Map<String, dynamic>;
            userDataList.add(
              TopUserData(
                id: entry.key,
                name: userData['name'] ?? 'Unknown User',
                number: userData['phoneNumber'] ?? '',
                completedSessions: entry.value,
              ),
            );
          }
        } catch (e) {
          Logger.error('Error fetching user ${entry.key}: $e');
        }
      }

      topProviders.assignAll(providerDataList);
      topUsers.assignAll(userDataList);

      Logger.success(
        'Fetched top data with date range filter: ${topProviders.length} providers, ${topUsers.length} users',
      );
    } catch (e) {
      Logger.error('Error fetching top providers and users: $e');
    } finally {
      isLoadingTopData.value = false;
    }
  }

  /// Switch between providers and users tab
  void switchTab(String tab) {
    selectedTab.value = tab;
  }

  /// Helper method to check if date range is selected
  bool get hasDateRangeFilter =>
      startDate.value != null || endDate.value != null;

  /// Get filtered date range as string for logging
  String get dateRangeInfo {
    if (!hasDateRangeFilter) return 'All Time';

    final start = startDate.value?.toString() ?? 'Beginning';
    final end = endDate.value?.toString() ?? 'Now';
    return 'From: $start To: $end';
  }

  /// Reset all filters and reload data
  void resetFilters() {
    startDate.value = null;
    endDate.value = null;
    selectedTab.value = 'providers';
    _refreshData();
  }

  /// Export analytics data (for future implementation)
  Map<String, dynamic> getAnalyticsSnapshot() {
    return {
      'dateRange': {
        'startDate': startDate.value?.toIso8601String(),
        'endDate': endDate.value?.toIso8601String(),
        'displayText': getDateRangeDisplayText(),
      },
      'stats': {
        'completed': completed.value,
        'accepted': accepted.value,
        'ongoing': ongoing.value,
        'cancelled': Map.from(cancelled),
        'totalAmount': totalAmount.value,
      },
      'topProviders':
          topProviders
              .map(
                (p) => {
                  'id': p.id,
                  'name': p.name,
                  'number': p.number,
                  'completedSessions': p.completedSessions,
                },
              )
              .toList(),
      'topUsers':
          topUsers
              .map(
                (u) => {
                  'id': u.id,
                  'name': u.name,
                  'number': u.number,
                  'completedSessions': u.completedSessions,
                },
              )
              .toList(),
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  @override
  void onClose() {
    // Clean up any resources if needed
    super.onClose();
  }
}

class TopUserData {
  final String id;
  final String name;
  final String number;
  final int completedSessions;

  TopUserData({
    required this.id,
    required this.name,
    required this.number,
    required this.completedSessions,
  });

  @override
  String toString() {
    return 'TopUserData(id: $id, name: $name, number: $number, sessions: $completedSessions)';
  }

  // For equality comparison
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TopUserData &&
        other.id == id &&
        other.name == name &&
        other.number == number &&
        other.completedSessions == completedSessions;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        number.hashCode ^
        completedSessions.hashCode;
  }
}
