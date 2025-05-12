import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:serviwise_admin_webapp/screens/dashboard/dashboard-screens/user-management-screen/controller/user_management_controller.dart';

class UserManagementScreen extends StatelessWidget {
  final ctrl = Get.put(UserManagementController());
  final dateFmt = DateFormat.yMd().add_jm();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(24),
      child: Obx(() {
        return ListView.builder(
          itemCount: ctrl.users.length,
          itemBuilder: (_, i) {
            final u = ctrl.users[i];
            return Card(
              child: ListTile(
                title: Text(u.name),
                subtitle: Text(u.email),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit),
                      onPressed: () {
                        // simple inline edit dialog
                        final nameC = TextEditingController(text: u.name);
                        final emailC = TextEditingController(text: u.email);
                        Get.defaultDialog(
                          title: 'Update User',
                          content: Column(
                            children: [
                              TextField(controller: nameC, decoration: InputDecoration(labelText: 'Name')),
                              TextField(controller: emailC, decoration: InputDecoration(labelText: 'Email')),
                            ],
                          ),
                          textConfirm: 'Save',
                          onConfirm: () {
                            ctrl.updateUser(UserModel(id: u.id, name: nameC.text, email: emailC.text));
                            Get.back();
                          },
                          textCancel: 'Cancel',
                        );
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => ctrl.deleteUser(u.id),
                    ),
                  ],
                ),
                onTap: () {
                  // show ride history
                  Get.bottomSheet(
                    FutureBuilder<List<SessionModel>>(
                      future: ctrl.fetchUserSessions(u.id),
                      builder: (ctx, snap) {
                        if (!snap.hasData) return Center(child: CircularProgressIndicator());
                        final sessions = snap.data!;
                        return Container(
                          height: 300,
                          color: Colors.white,
                          padding: EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Text('Rides for ${u.name}', style: TextStyle(fontSize: 18)),
                              SizedBox(height: 8),
                              Expanded(
                                child: ListView.builder(
                                  itemCount: sessions.length,
                                  itemBuilder: (_, j) {
                                    final s = sessions[j];
                                    return ListTile(
                                      title: Text(s.status),
                                      subtitle: Text('With ${s.otherParty} at ${dateFmt.format(s.createdAt)}'),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    isScrollControlled: true,
                  );
                },
              ),
            );
          },
        );
      }),
    );
  }
}
