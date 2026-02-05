import 'package:flutter/material.dart';
import '../../data/database/db_helper.dart';

class AddUserScreen extends StatefulWidget {
  const AddUserScreen({super.key});

  @override
  State<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {
  final username = TextEditingController();
  final password = TextEditingController();
  String role = "worker";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add User")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: username,
              decoration: const InputDecoration(labelText: "Username"),
            ),
            TextField(
              controller: password,
              decoration: const InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            DropdownButtonFormField(
              initialValue: role,
              decoration: const InputDecoration(labelText: "Role"),
              items: const [
                DropdownMenuItem(value: 'worker', child: Text("Worker")),
                DropdownMenuItem(value: 'customer', child: Text("Customer")),
              ],
              onChanged: (v) {
                setState(() => role = v!);
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              child: const Text("Save User"),
              onPressed: () async {
                await DBHelper.addUser(
                  username.text,
                  password.text,
                  role,
                );
                Navigator.pop(context);
              },
            )
          ],
        ),
      ),
    );
  }
}
