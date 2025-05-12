// lib/screens/dashboard/dashboard-screens/user-management-screen/controller/user_detail_controller.dart
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:serviwise_admin_webapp/utils/constants/logger.dart';
import 'user_management_controller.dart';

class UserDetailController extends GetxController {
  final UserModel user = Get.arguments as UserModel;
  final sessions = <SessionModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchSessions();
  }

  Future<void> fetchSessions() async {
    Logger.info('Fetching sessions for user ${user.id}');
    try {
      final snap = await FirebaseFirestore.instance
        .collection('sessions')
        .where('userId', isEqualTo: user.id)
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
      sessions.assignAll(list);
      Logger.success('Fetched ${list.length} sessions');
    } catch (e) {
      Logger.error('Error fetching sessions: $e');
    }
  }
}
