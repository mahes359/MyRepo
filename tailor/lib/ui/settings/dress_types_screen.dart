import 'package:flutter/material.dart';
import '../../data/database/db_helper.dart';

class DressTypesScreen extends StatefulWidget {
  const DressTypesScreen({super.key});

  @override
  State<DressTypesScreen> createState() => _DressTypesScreenState();
}

class _DressTypesScreenState extends State<DressTypesScreen> {
  final TextEditingController ctrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Dress Types")),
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
                      labelText: "New dress type",
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () async {
                    if (ctrl.text.isNotEmpty) {
                      await DBHelper.addDressType(ctrl.text);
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
              future: DBHelper.getDressTypes(), // ✅ FIXED
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final list = snap.data!; // ✅ FIXED

                if (list.isEmpty) {
                  return const Center(child: Text("No dress types added"));
                }

                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final d = list[i];
                    return ListTile(
                      title: Text(d['name']),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          await DBHelper.deleteDressType(d['id']);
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
