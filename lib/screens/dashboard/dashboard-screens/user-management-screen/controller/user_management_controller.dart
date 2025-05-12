import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:serviwise_admin_webapp/utils/constants/logger.dart';

class UserModel {
  final String id, name, email;
  UserModel({required this.id, required this.name, required this.email});
}

class SessionModel {
  final String id, status, otherParty;
  final DateTime createdAt;
  SessionModel({
    required this.id,
    required this.status,
    required this.otherParty,
    required this.createdAt,
  });
}

class UserManagementController extends GetxController {
  final users = <UserModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    Logger.info('Fetching users');
    try {
      final snap = await FirebaseFirestore.instance.collection('users').get();
      users.assignAll(snap.docs.map((d) => UserModel(
        id:    d.id,
        name:  d.data()['name']  ?? 'No Name',
        email: d.data()['email'] ?? 'no-email',
      )));
      Logger.success('Fetched ${users.length} users');
    } catch (e) {
      Logger.error('Error fetching users: $e');
    }
  }

  Future<List<SessionModel>> fetchUserSessions(String userId) async {
    Logger.info('Fetching sessions for user $userId');
    try {
      final snap = await FirebaseFirestore.instance
        .collection('sessions')
        .where('userId', isEqualTo: userId)
        .get();
      final list = snap.docs.map((d) {
        final data = d.data();
        return SessionModel(
          id: d.id,
          status: data['status'] as String? ?? 'unknown',
          otherParty: data['providerId'] as String? ?? '',
          createdAt: (data['createdAt'] as Timestamp).toDate(),
        );
      }).toList();
      Logger.success('Fetched ${list.length} sessions for user $userId');
      return list;
    } catch (e) {
      Logger.error('Error fetching sessions for user $userId: $e');
      return [];
    }
  }

  Future<void> deleteUser(String id) async {
    Logger.info('Deleting user $id');
    try {
      await FirebaseFirestore.instance.collection('users').doc(id).delete();
      users.removeWhere((u) => u.id == id);
      Logger.success('Deleted user $id');
    } catch (e) {
      Logger.error('Error deleting user $id: $e');
    }
  }

  Future<void> updateUser(UserModel u) async {
    Logger.info('Updating user ${u.id}');
    try {
      await FirebaseFirestore.instance.collection('users').doc(u.id).update({
        'name': u.name,
        'email': u.email,
      });
      Logger.success('Updated user ${u.id}');
      Get.snackbar('Success', 'User updated');
    } catch (e) {
      Logger.error('Error updating user ${u.id}: $e');
      Get.snackbar('Error', 'Failed to update user');
    }
  }
}
