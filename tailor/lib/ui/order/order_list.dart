import 'package:flutter/material.dart';
import '../../data/database/db_helper.dart';
import '../measurement/measurement_screen.dart';
import 'delivery_screen.dart';

class OrderListScreen extends StatefulWidget {
  final String role;
  const OrderListScreen({super.key, required this.role});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  late Future<List<Map<String, dynamic>>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _refreshOrders();
  }

  void _refreshOrders() {
    _ordersFuture = DBHelper.getOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Orders"),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _ordersFuture,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Text(
                "ERROR: ${snap.error}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snap.data!;
          if (orders.isEmpty) {
            return const Center(child: Text("No orders"));
          }

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (_, i) {
              final o = orders[i];

              return Card(
                child: ListTile(
                  title: Text(
                    "${o['dress_type']}  -  ₹${o['total_price'] ?? 0}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Customer: ${o['customer_name']}"),
                      Text("Age Group: ${o['age_group']}"),
                      Text("Delivery: ${o['delivery_date']}"),
                      Text("Worker: ${o['worker_name'] ?? 'Not Assigned'}"),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'status') {
                        final next = nextStatus(o['status']);
                        await DBHelper.updateOrderStatus(o['id'], next);
                        setState(() => _refreshOrders());
                      }

                      if (value == 'delivery') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DeliveryScreen(orderId: o['id']),
                          ),
                        );
                      }

                      if (value == 'delete') {
                        final ok = await _confirmDelete(context);
                        if (ok) {
                          await DBHelper.deleteOrder(o['id']);
                          setState(() => _refreshOrders());
                        }
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'status',
                        child: Text("Update Status"),
                      ),
                      PopupMenuItem(
                        value: 'delivery',
                        child: Text("Mark Delivered"),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text("Delete"),
                      ),
                    ],
                    child: Chip(
                      label: Text(
                        o['status'],
                        style: const TextStyle(color: Colors.white),
                      ),
                      backgroundColor: statusColor(o['status']),
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MeasurementScreen(
                          orderId: o['id'],
                          dressType: o['dress_type'],
                          ageGroup: o['age_group'],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// =================== CONFIRM DELETE ===================

Future<bool> _confirmDelete(BuildContext context) async {
  return await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Delete Order"),
          content: const Text("Are you sure you want to delete this order?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Delete"),
            ),
          ],
        ),
      ) ??
      false;
}

// =================== STATUS HANDLER ===================

String nextStatus(String current) {
  if (current == 'Pending') return 'Ready';
  if (current == 'Ready') return 'Delivered';
  return 'Delivered';
}

Color statusColor(String status) {
  switch (status) {
    case 'Delivered':
      return Colors.green;
    case 'Ready':
      return Colors.orange;
    default:
      return Colors.red;
  }
}
