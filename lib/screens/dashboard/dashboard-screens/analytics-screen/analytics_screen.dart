import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:serviwise_admin_webapp/screens/dashboard/dashboard-screens/analytics-screen/controller/analytics_controller.dart';

class AnalyticsScreen extends StatelessWidget {
  final ctrl = Get.put(AnalyticsController());

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(24),
      child: Obx(() {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ride Analytics', style: Theme.of(context).textTheme.headlineMedium),
            SizedBox(height: 16),
            Wrap(
              spacing: 16,
              children: [
                _statCard('Completed', ctrl.completed.value, Icons.check_circle),
                _statCard('Accepted',  ctrl.accepted.value,  Icons.thumb_up),
                _statCard('Ongoing',   ctrl.ongoing.value,   Icons.directions_run),
              ],
            ),
            SizedBox(height: 24),
            Text('Cancelled (by reason)', style: Theme.of(context).textTheme.headlineSmall),
            ...ctrl.cancelled.entries.map((e) => ListTile(
              leading: Icon(Icons.cancel_outlined),
              title: Text(e.key),
              trailing: Text(e.value.toString()),
            )),
          ],
        );
      }),
    );
  }

  Widget _statCard(String title, int count, IconData icon) => Card(
    child: Container(
      width: 140, padding: EdgeInsets.all(12),
      child: Column(
        children: [
          Icon(icon, size: 36),
          SizedBox(height: 8),
          Text('$count', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text(title),
        ],
      ),
    ),
  );
}
