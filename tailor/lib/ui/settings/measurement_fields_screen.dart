import 'package:flutter/material.dart';
import '../../data/database/db_helper.dart';

class MeasurementFieldsScreen extends StatefulWidget {
  const MeasurementFieldsScreen({super.key});

  @override
  State<MeasurementFieldsScreen> createState() =>
      _MeasurementFieldsScreenState();
}

class _MeasurementFieldsScreenState extends State<MeasurementFieldsScreen> {
  String? dressType;
  String? ageGroup;
  final fieldCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Measurements Fields"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // Dress Type
            FutureBuilder(
              future: DBHelper.getDressTypes(),
              builder: (_, snap) {
                if (!snap.hasData) {
                  return const CircularProgressIndicator();
                }
                return DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: "Dress Type"),
                  items: snap.data!
                      .map<DropdownMenuItem<String>>(
                        (e) => DropdownMenuItem(
                          value: e['name'],
                          child: Text(e['name']),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => dressType = v),
                );
              },
            ),

            const SizedBox(height: 12),

            // Age Group
            FutureBuilder(
              future: DBHelper.getAgeGroups(),
              builder: (_, snap) {
                if (!snap.hasData) {
                  return const CircularProgressIndicator();
                }
                return DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: "Age Group"),
                  items: snap.data!
                      .map<DropdownMenuItem<String>>(
                        (e) => DropdownMenuItem(
                          value: e['name'],
                          child: Text(e['name']),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => ageGroup = v),
                );
              },
            ),

            const SizedBox(height: 12),

            // Field name
            TextField(
              controller: fieldCtrl,
              decoration: const InputDecoration(labelText: "Field Name"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                if (dressType == null ||
                    ageGroup == null ||
                    fieldCtrl.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Fill all fields")),
                  );
                  return;
                }

                await DBHelper.addMeasurementField(
                  dressType: dressType!,
                  ageGroup: ageGroup!,
                  fieldName: fieldCtrl.text,
                );

                fieldCtrl.clear();

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Field added")),
                );
              },
              child: const Text("Add Field"),
            ),
          ],
        ),
      ),
    );
  }
}
