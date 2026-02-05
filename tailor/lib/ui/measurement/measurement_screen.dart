import 'package:flutter/material.dart';
import '../../data/database/db_helper.dart';

class MeasurementScreen extends StatefulWidget {
  final int orderId;
  final String dressType;
  final String ageGroup;

  const MeasurementScreen({
    super.key,
    required this.orderId,
    required this.dressType,
    required this.ageGroup,
  });

  @override
  State<MeasurementScreen> createState() => _MeasurementScreenState();
}

class _MeasurementScreenState extends State<MeasurementScreen> {
  final Map<String, TextEditingController> controllers = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadFields();
  }

  Future<void> _loadFields() async {
    final fields = await DBHelper.getMeasurementFields(
      widget.dressType,
      widget.ageGroup,
    );

    final savedValues = await DBHelper.getMeasurements(widget.orderId);

    for (var f in fields) {
      final name = f['field_name'];
      controllers[name] = TextEditingController(
        text: savedValues[name] ?? '',
      );
    }

    setState(() {});
  }

  Future<void> _save() async {
    final Map<String, String> values = {};

    controllers.forEach((key, controller) {
      values[key] = controller.text;
    });

    await DBHelper.saveMeasurements(widget.orderId, values);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (controllers.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text("Measurements")),
        body: const Center(
          child: Text(
            "No measurement fields found.\n\nAdd fields in Settings → Measurement Fields",
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Measurements")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            ...controllers.entries.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: e.value,
                  decoration: InputDecoration(
                    labelText: e.key,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _save,
              child: const Text("Save Measurements"),
            ),
          ],
        ),
      ),
    );
  }
}
