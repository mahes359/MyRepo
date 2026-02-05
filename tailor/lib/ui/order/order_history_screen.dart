import 'package:flutter/material.dart';
import '../../data/database/db_helper.dart';

class OrderHistoryScreen extends StatelessWidget {
  final String role;
  const OrderHistoryScreen({super.key, required this.role});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Order History"),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: DBHelper.getOrders(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final delivered =
              snapshot.data!.where((o) => o['status'] == 'Delivered').toList();

          if (delivered.isEmpty) {
            return const Center(child: Text("No delivered orders"));
          }

          return ListView.builder(
            itemCount: delivered.length,
            itemBuilder: (_, i) {
              final o = delivered[i];
              return ListTile(
                title: Text("${o['dress_type']}  —  ₹${o['price'] ?? 0}"),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Customer: ${o['customer_name']}"),
                    Text("Delivered on: ${o['delivery_date']}"),
                    Text("Worker: ${o['worker_name'] ?? 'Not Assigned'}"),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
