import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../data/database/db_helper.dart';
import '../drawer/app_drawer.dart';
import 'dart:math';

class DashboardScreen extends StatefulWidget {
  final String role;
  const DashboardScreen({super.key, required this.role});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<List<Map<String, dynamic>>> ordersFuture;
  List<double> monthlyRevenue = List.filled(12, 0.0);
  List<double> monthlyOrders = List.filled(12, 0.0);
  List<Map<String, dynamic>> workerStats = [];

  @override
  void initState() {
    super.initState();

    // FIX: initialize future
    ordersFuture = DBHelper.getOrders();

    // load charts
    loadMonthlyRevenue();
    loadMonthlyOrders();
    loadWorkerPerformance();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AppDrawer(role: widget.role),
      appBar: AppBar(
        title: const Text("Dashboard"),
        leading: const BackButton(),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: ordersFuture,
        builder: (_, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snap.data!;
          final today = DateTime.now();

          // ===================== CALCULATIONS =====================
          final pending = orders.where((o) => o['status'] == 'Pending').length;
          final ready = orders.where((o) => o['status'] == 'Ready').length;
          final delivered =
              orders.where((o) => o['status'] == 'Delivered').length;

          final todaysDeliveries = orders.where((o) {
            final d = DateTime.tryParse(o['delivery_date'] ?? '');
            return d != null &&
                d.year == today.year &&
                d.month == today.month &&
                d.day == today.day;
          }).toList();

          // REVENUE BY MONTH
          final Map<int, double> revenue = {};
          for (var o in orders) {
            final created = DateTime.tryParse(o["order_created_at"] ?? "");
            final price =
                o["price"] == null ? 0 : (o["price"] as num).toDouble();

            if (created != null) {
              revenue[created.month] = (revenue[created.month] ?? 0) + price;
            }
          }

          // ORDERS PER MONTH
          final Map<int, int> ordersCount = {};
          for (var o in orders) {
            final created = DateTime.tryParse(o["order_created_at"] ?? "");
            if (created != null) {
              ordersCount[created.month] =
                  (ordersCount[created.month] ?? 0) + 1;
            }
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ===================== SUMMARY CARDS =====================
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _summaryCard("Pending", pending, Colors.red),
                    _summaryCard("Ready", ready, Colors.orange),
                    _summaryCard("Delivered", delivered, Colors.green),
                  ],
                ),
                const SizedBox(height: 20),

                // ===================== TODAY’S DELIVERY =====================
                Text("Today's Deliveries",
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                todaysDeliveries.isEmpty
                    ? const Text("No deliveries today")
                    : Column(
                        children: todaysDeliveries.map((o) {
                          final completedBy = (o['worker_name'] != null &&
                                  o['worker_name'] != "")
                              ? o['worker_name']
                              : "Admin";

                          return Card(
                            child: ListTile(
                              title: Text(o['dress_type']),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Customer: ${o['customer_name']}"),
                                  Text("Completed By: $completedBy",
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                const SizedBox(height: 30),

                // ===================== MONTHLY ORDERS CHART =====================
                Text("Orders Per Month",
                    style: Theme.of(context).textTheme.titleLarge),
                SizedBox(
                  height: 200,
                  child: BarChart(
                    BarChartData(
                      borderData: FlBorderData(show: false),
                      barGroups: List.generate(12, (i) {
                        final count = ordersCount[i + 1] ?? 0;
                        return BarChartGroupData(
                          x: i + 1,
                          barRods: [
                            BarChartRodData(
                                toY: count.toDouble(),
                                color: Colors.blue,
                                width: 15)
                          ],
                        );
                      }),
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // ===================== MONTHLY REVENUE CHART =====================
                Text("Revenue Per Month",
                    style: Theme.of(context).textTheme.titleLarge),
                SizedBox(
                  height: 200,
                  child: BarChart(
                    BarChartData(
                      borderData: FlBorderData(show: false),
                      barGroups: List.generate(12, (i) {
                        final income = revenue[i + 1] ?? 0.0;
                        return BarChartGroupData(
                          x: i + 1,
                          barRods: [
                            BarChartRodData(
                                toY: income, color: Colors.green, width: 15)
                          ],
                        );
                      }),
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // ===================== WORKER PERFORMANCE =====================
                Text("Worker Performance",
                    style: Theme.of(context).textTheme.titleLarge),
                ..._workerPerformance(orders),
              ],
            ),
          );
        },
      ),
    );
  }

  // =====================================================================
  // SUMMARY CARD
  // =====================================================================
  Widget _summaryCard(String title, int count, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(.15),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Text(count.toString(),
                style: TextStyle(
                    fontSize: 28, color: color, fontWeight: FontWeight.bold)),
            Text(title, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }

  // =====================================================================
  // WORKER PERFORMANCE
  // =====================================================================
  List<Widget> _workerPerformance(List<Map<String, dynamic>> orders) {
    final Map<String, int> count = {};

    for (var o in orders) {
      if (o['status'] == 'Delivered') {
        final worker = (o['worker_name'] != null && o['worker_name'] != "")
            ? o['worker_name']
            : "Admin";

        count[worker] = (count[worker] ?? 0) + 1;
      }
    }

    if (count.isEmpty) {
      return [const Text("No worker performance data available")];
    }

    return count.entries.map((e) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.person),
          title: Text(e.key), // worker name
          trailing: Text("Delivered: ${e.value}"),
        ),
      );
    }).toList();
  }

  Future<void> loadMonthlyRevenue() async {
    final rows = await DBHelper.getMonthlyRevenue();

    monthlyRevenue = List.filled(12, 0.0);

    for (var row in rows) {
      int monthIndex = int.parse(row['month']) - 1;
      monthlyRevenue[monthIndex] = (row['total'] ?? 0).toDouble();
    }

    setState(() {});
  }

  Future<void> loadMonthlyOrders() async {
    final rows = await DBHelper.getMonthlyOrders();

    monthlyOrders = List.filled(12, 0.0);

    for (var row in rows) {
      int monthIndex = int.parse(row['month']) - 1;
      monthlyOrders[monthIndex] = (row['total'] ?? 0).toDouble();
    }

    setState(() {});
  }

  Future<void> loadWorkerPerformance() async {
    workerStats = await DBHelper.getWorkerPerformance();
    setState(() {});
  }
}
