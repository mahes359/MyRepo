import 'package:flutter/material.dart';
import '../../data/database/db_helper.dart';

class AgeGroupsScreen extends StatefulWidget {
  const AgeGroupsScreen({super.key});

  @override
  State<AgeGroupsScreen> createState() => _AgeGroupsScreenState();
}

class _AgeGroupsScreenState extends State<AgeGroupsScreen> {
  final TextEditingController ctrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Age Groups")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: ctrl,
                    decoration: const InputDecoration(
                      labelText: "New age group",
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () async {
                    if (ctrl.text.isNotEmpty) {
                      await DBHelper.addAgeGroup(ctrl.text);
                      ctrl.clear();
                      setState(() {});
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: DBHelper.getAgeGroups(), // ✅ correct
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final list = snap.data!;

                if (list.isEmpty) {
                  return const Center(child: Text("No age groups added"));
                }

                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final a = list[i];
                    return ListTile(
                      title: Text(a['name']),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          await DBHelper.deleteAgeGroup(a['id']);
                          setState(() {});
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
