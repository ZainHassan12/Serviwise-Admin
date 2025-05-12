// lib/screens/dashboard/dashboard-screens/user-management-screen/user_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'controller/user_detail_controller.dart';

class UserDetailScreen extends StatelessWidget {
  final ctrl = Get.put(UserDetailController());
  final dateFmt = DateFormat.yMd().add_jm();

  @override
  Widget build(BuildContext context) {
    final user = ctrl.user;
    return Scaffold(
      appBar: AppBar(
        title: Text(user.name),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email: ${user.email}', style: TextStyle(fontSize: 16)),
            SizedBox(height: 16),
            Text('Ride History', style: Theme.of(context).textTheme.headlineMedium),
            SizedBox(height: 8),
            Expanded(
              child: Obx(() {
                final sessions = ctrl.sessions;
                if (sessions.isEmpty) {
                  return Center(child: Text('No rides found'));
                }
                return ListView.builder(
                  itemCount: sessions.length,
                  itemBuilder: (_, i) {
                    final s = sessions[i];
                    return Card(
                      child: ListTile(
                        title: Text(s.status),
                        subtitle: Text('With ${s.otherParty} at ${dateFmt.format(s.createdAt)}'),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
