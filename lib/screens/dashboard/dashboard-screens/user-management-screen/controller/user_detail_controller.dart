
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:serviwise_admin_webapp/utils/constants/logger.dart';
import 'user_management_controller.dart'; // Import UserModel & SessionModel

class UserDetailController extends GetxController {
  /// The `UserModel` is passed via Get.arguments['user']
  late final UserModel user;
  
  /// Observable list of this user's sessions
  final sessions = <SessionModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    // Extract user from the arguments map
    if (Get.arguments is Map && Get.arguments['user'] is UserModel) {
      user = Get.arguments['user'];
      
      // If sessions are already provided, use them
      if (Get.arguments['sessions'] is List<SessionModel>) {
        sessions.assignAll(Get.arguments['sessions']);
      } else {
        // Otherwise fetch sessions
        fetchSessions();
      }
    } else {
      Logger.error('Invalid arguments passed to UserDetailController');
      Get.back(); // Return to previous screen
    }
  }

  /// Fetch all sessions where 'userId' == this.user.id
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
      Logger.success('Fetched ${list.length} sessions for ${user.name}');
    } catch (e) {
      Logger.error('Error fetching sessions: $e');
    }
  }
}