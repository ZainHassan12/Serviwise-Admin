// lib/screens/dashboard/dashboard-screens/user-management-screen/user_management_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:serviwise_admin_webapp/screens/dashboard/dashboard-screens/user-management-screen/user_details_screen.dart';
import 'controller/user_management_controller.dart';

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
                onTap: () => Get.to(() => UserDetailScreen(), arguments: u),
              ),
            );
          },
        );
      }),
    );
  }
}
