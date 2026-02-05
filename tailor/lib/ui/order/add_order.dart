import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/database/db_helper.dart';

class AddOrderScreen extends StatefulWidget {
  final int customerId;
  const AddOrderScreen({super.key, required this.customerId});

  @override
  State<AddOrderScreen> createState() => _AddOrderScreenState();
}

class _AddOrderScreenState extends State<AddOrderScreen> {
  String? dressType;
  String? ageGroup;
  int? selectedWorkerId;
  String? selectedWorkerName;
  String? deliveryDate;
  String? imagePath;

  final _formKey = GlobalKey<FormState>();
  final deliveryCtrl = TextEditingController();

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() => imagePath = picked.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Order")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Dress Type
              FutureBuilder<List<Map<String, dynamic>>>(
                future: DBHelper.getDressTypes(),
                builder: (_, snap) {
                  if (!snap.hasData) return const CircularProgressIndicator();
                  final items = snap.data!;

                  return DropdownButtonFormField<String>(
                    initialValue: dressType,
                    validator: (v) => v == null ? "Required" : null,
                    items: items
                        .map((e) => DropdownMenuItem<String>(
                            value: e['name'] as String, child: Text(e['name'])))
                        .toList(),
                    onChanged: (v) => setState(() => dressType = v),
                    decoration: const InputDecoration(labelText: "Dress type"),
                  );
                },
              ),
              const SizedBox(height: 12),

              // Age group
              FutureBuilder<List<Map<String, dynamic>>>(
                future: DBHelper.getAgeGroups(),
                builder: (_, snap) {
                  if (!snap.hasData) return const CircularProgressIndicator();
                  final items = snap.data!;

                  return DropdownButtonFormField<String>(
                    initialValue: ageGroup,
                    validator: (v) => v == null ? "Required" : null,
                    items: items
                        .map((e) => DropdownMenuItem<String>(
                              value: e['name'] as String,
                              child: Text(e['name']),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => ageGroup = v),
                    decoration: const InputDecoration(labelText: "Age group"),
                  );
                },
              ),
              const SizedBox(height: 12),

              // Worker or Admin
              FutureBuilder<List<Map<String, dynamic>>>(
                future: DBHelper.getWorkersWithAdmin(),
                builder: (_, snap) {
                  if (!snap.hasData) return const CircularProgressIndicator();
                  final workers = snap.data!;

                  return DropdownButtonFormField<int>(
                    initialValue: selectedWorkerId,
                    decoration: const InputDecoration(labelText: "Stitched by"),
                    items: workers
                        .map((w) => DropdownMenuItem(
                              value: w['id'] as int,
                              child: Text(w['username']),
                            ))
                        .toList(),
                    onChanged: (id) {
                      setState(() {
                        selectedWorkerId = id;
                        selectedWorkerName = workers
                            .firstWhere((w) => w['id'] == id)['username'];
                      });
                    },
                  );
                },
              ),
              const SizedBox(height: 12),

              // Image picker
              const Text("Attach design image",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),

              Row(
                children: [
                  ElevatedButton.icon(
                      onPressed: pickImage,
                      icon: const Icon(Icons.image),
                      label: const Text("Pick image")),
                  const SizedBox(width: 10),
                  if (imagePath != null)
                    Image.file(File(imagePath!), width: 80, height: 80),
                ],
              ),

              const SizedBox(height: 20),

              // Delivery date
              TextField(
                controller: deliveryCtrl,
                readOnly: true,
                decoration: const InputDecoration(
                    labelText: "Delivery date",
                    suffixIcon: Icon(Icons.calendar_month)),
                onTap: () async {
                  final pick = await showDatePicker(
                    context: context,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                    initialDate: DateTime.now(),
                  );

                  if (pick != null) {
                    deliveryDate = pick.toIso8601String();
                    deliveryCtrl.text =
                        "${pick.year}-${pick.month}-${pick.day}";
                  }
                },
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;

                  await DBHelper.addOrder({
                    'customer_id': widget.customerId,
                    'dress_type': dressType,
                    'age_group': ageGroup,
                    'worker_id': selectedWorkerId,
                    'worker_name': selectedWorkerName,
                    'order_created_at': DateTime.now().toIso8601String(),
                    'delivery_date': deliveryDate,
                    'image_path': imagePath,
                    'status': 'Pending'
                  });

                  Navigator.pop(context);
                },
                child: const Text("Save order"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
