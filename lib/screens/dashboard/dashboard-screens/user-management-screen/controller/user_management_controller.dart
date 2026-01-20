// lib/screens/dashboard/dashboard-screens/user-management-screen/controller/user_management_controller.dart

import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:serviwise_admin_webapp/utils/constants/logger.dart';

/// Represents a user, storing Firestore doc ID, name, and phone number.
class UserModel {
  final String id;
  final String name;
  final String phoneNumber;

  UserModel({required this.id, required this.name, required this.phoneNumber});
}

/// Represents a session (ride), with its ID, status, the "other party" details,
/// and the creation timestamp.
class SessionModel {
  final String id;
  final String status;
  final String otherPartyId;
  final String otherPartyName;
  final String otherPartyPhone;
  final DateTime createdAt;

  SessionModel({
    required this.id,
    required this.status,
    required this.otherPartyId,
    this.otherPartyName = 'Unknown',
    this.otherPartyPhone = 'N/A',
    required this.createdAt,
  });
}

class UserManagementController extends GetxController {
  /// Observable list of all users
  final RxList<UserModel> users = <UserModel>[].obs;

  /// Observable list of filtered users (for search)
  final RxList<UserModel> filteredUsers = <UserModel>[].obs;

  /// Current search query
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUsers();
  }

  /// Fetches all user documents from Firestore, mapping each to UserModel.
  Future<void> fetchUsers() async {
    Logger.info('Fetching users');
    try {
      final snap = await FirebaseFirestore.instance.collection('users').get();
      users.assignAll(
        snap.docs.map((d) {
          final data = d.data();
          return UserModel(
            id: d.id,
            name: data['name'] as String? ?? 'No Name',
            phoneNumber: data['phoneNumber'] as String? ?? 'No Phone',
          );
        }).toList(),
      );

      // Initialize filtered users with all users
      filteredUsers.assignAll(users);

      Logger.success('Fetched ${users.length} users');
      print('DEBUG: users fetched = ${users.length}');
    } catch (e) {
      Logger.error('Error fetching users: $e');
    }
  }

  /// Filters users based on phone number or name containing the search query
  void filterUsersByPhone(String query) {
    searchQuery.value = query;

    if (query.isEmpty) {
      // If query is empty, show all users
      filteredUsers.assignAll(users);
    } else {
      // Filter users whose phone number or name contains the query
      filteredUsers.assignAll(
        users
            .where(
              (user) =>
                  user.phoneNumber.contains(query) ||
                  user.name.toLowerCase().contains(query.toLowerCase()),
            )
            .toList(),
      );
    }
    print(
      'DEBUG: users.length = ${users.length}, filteredUsers.length = ${filteredUsers.length}',
    );
  }

  /// Given a userId, fetch all sessions where 'userId' == userId.
  /// Returns a list of SessionModel with complete other party details.
  Future<List<SessionModel>> fetchUserSessions(String userId) async {
    Logger.info('Fetching sessions for user $userId');
    try {
      final snap =
          await FirebaseFirestore.instance
              .collection('sessions')
              .where('userId', isEqualTo: userId)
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
            createdAt: (data['createdAt'] as Timestamp).toDate(),
          ),
        );
      }

      Logger.success('Fetched ${sessions.length} sessions for user $userId');
      return sessions;
    } catch (e) {
      Logger.error('Error fetching sessions for user $userId: $e');
      return [];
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

  /// Deletes a user document from Firestore and removes it from the local list.
  Future<void> deleteUser(String id) async {
    Logger.info('Deleting user $id');
    try {
      await FirebaseFirestore.instance.collection('users').doc(id).delete();
      users.removeWhere((u) => u.id == id);

      // Also remove from filtered list
      filteredUsers.removeWhere((u) => u.id == id);

      Logger.success('Deleted user $id');
    } catch (e) {
      Logger.error('Error deleting user $id: $e');
    }
  }

  /// Updates a user's name and phoneNumber in Firestore, then refreshes the list.
  Future<void> updateUser(UserModel u) async {
    Logger.info('Updating user ${u.id}');
    try {
      await FirebaseFirestore.instance.collection('users').doc(u.id).update({
        'name': u.name,
        'phoneNumber': u.phoneNumber,
      });
      Logger.success('Updated user ${u.id}');
      Get.snackbar('Success', 'User updated');

      await fetchUsers();

      if (searchQuery.isNotEmpty) {
        filterUsersByPhone(searchQuery.value);
      }
    } catch (e) {
      Logger.error('Error updating user ${u.id}: $e');
      Get.snackbar('Error', 'Failed to update user');
    }
  }
}
