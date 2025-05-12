import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:serviwise_admin_webapp/utils/constants/logger.dart';

class AnalyticsController extends GetxController {
  final completed = 0.obs;
  final accepted  = 0.obs;
  final ongoing   = 0.obs;
  final cancelled = <String,int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchStats();
  }

  Future<void> fetchStats() async {
    Logger.info('Starting to fetch ride statistics');
    try {
      final col = FirebaseFirestore.instance.collection('sessions');

      final compSnap = await col.where('status', isEqualTo: 'completed').get();
      completed.value = compSnap.size;

      final accSnap = await col.where('status', isEqualTo: 'accepted').get();
      accepted.value = accSnap.size;

      final ongSnap = await col.where('status', isEqualTo: 'ongoing').get();
      ongoing.value = ongSnap.size;

      final canSnap = await col.where('status', isEqualTo: 'cancelled').get();
      final reasons = <String,int>{};
      for (var doc in canSnap.docs) {
        final r = doc.data()['cancelReason'] as String? ?? 'Unknown';
        reasons[r] = (reasons[r] ?? 0) + 1;
      }
      cancelled.assignAll(reasons);

      Logger.success('Fetched stats: completed=${completed.value}, accepted=${accepted.value}, ongoing=${ongoing.value}, cancelledReasons=${cancelled.length}');
    } catch (e) {
      Logger.error('Error fetching ride statistics: $e');
    }
  }
}
