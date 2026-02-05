import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../data/database/db_helper.dart';
import '../drawer/app_drawer.dart';

class MonthlySalesChart extends StatelessWidget {
  const MonthlySalesChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(role: 'admin'),
      appBar: AppBar(title: const Text("Monthly Sales")),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: DBHelper.getOrders(),
        builder: (_, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snap.data!;
          List<int> monthly = List.filled(12, 0);

          for (var o in orders) {
            final d = DateTime.parse(o['order_date']);
            monthly[d.month - 1]++;
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: BarChart(
              BarChartData(
                barGroups: List.generate(
                  12,
                  (i) => BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: monthly[i].toDouble(),
                        color: Theme.of(context).colorScheme.primary,
                        width: 16,
                      )
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
