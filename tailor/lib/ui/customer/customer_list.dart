import 'package:flutter/material.dart';
import '../../data/database/db_helper.dart';
import 'add_customer.dart';
import '../order/add_order.dart';

class CustomerListScreen extends StatefulWidget {
  final String role;
  const CustomerListScreen({super.key, required this.role});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Customers")),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddCustomerScreen()),
          );
          setState(() {});
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder(
        future: DBHelper.getCustomers(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final customers = snapshot.data!;
          return ListView.builder(
            itemCount: customers.length,
            itemBuilder: (_, i) {
              final c = customers[i];
              return ListTile(
                title: Text(c['name']),
                subtitle: Text(c['phone']),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    await DBHelper.deleteCustomer(c['id']);
                    setState(() {});
                  },
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddOrderScreen(customerId: c['id']),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
