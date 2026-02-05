import 'package:flutter/material.dart';
import 'age_groups_screen.dart';
import 'dress_types_screen.dart';
import 'measurement_fields_screen.dart';
import '../admin/add_user_screen.dart';

class SettingsScreen extends StatelessWidget {
  final String role;
  const SettingsScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Settings"),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.checkroom),
            title: const Text("Dress Types"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const DressTypesScreen(),
                ),
              );
            },
          ),

          // 🔥 Add User

          ListTile(
            leading: const Icon(Icons.group),
            title: const Text("Age Category"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AgeGroupsScreen(),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.straighten),
            title: const Text("Measurement Fields"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MeasurementFieldsScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.person_add),
            title: const Text("Add New worker"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddUserScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}
