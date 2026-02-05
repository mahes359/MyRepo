import 'package:flutter/material.dart';
import '../../data/database/db_helper.dart';

class EditCustomerScreen extends StatefulWidget {
  final Map<String, dynamic> customer;

  const EditCustomerScreen({super.key, required this.customer});

  @override
  State<EditCustomerScreen> createState() => _EditCustomerScreenState();
}

class _EditCustomerScreenState extends State<EditCustomerScreen> {
  late TextEditingController name;
  late TextEditingController phone;
  late TextEditingController address;

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.customer['name']);
    phone = TextEditingController(text: widget.customer['phone']);
    address = TextEditingController(text: widget.customer['address']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Customer')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: phone,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
            TextField(
              controller: address,
              decoration: const InputDecoration(labelText: 'Address'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await DBHelper.updateCustomer({
                  'id': widget.customer['id'],
                  'name': name.text,
                  'phone': phone.text,
                  'address': address.text,
                });
                Navigator.pop(context);
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }
}
