import 'package:flutter/material.dart';
import '../../data/database/db_helper.dart';
import '../drawer/app_drawer.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      drawer: const AppDrawer(role: 'admin'),
      appBar: AppBar(title: const Text("Analytics")),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: DBHelper.getOrders(),
        builder: (_, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snap.data!;
          final total = orders.length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _info("Total Orders", total, cs.primary),
            ],
          );
        },
      ),
    );
  }

  Widget _info(String title, int ct, Color color) {
    return Card(
      child: ListTile(
        leading: Icon(Icons.analytics, color: color, size: 32),
        title: Text(title),
        subtitle: Text(
          ct.toString(),
          style: TextStyle(
              fontSize: 22, fontWeight: FontWeight.bold, color: color),
        ),
      ),
    );
  }
}
