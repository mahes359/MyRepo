import 'package:flutter/material.dart';
import '../home/home_screen.dart';
import '../customer/customer_list.dart';
import '../order/order_list.dart';
import '../order/order_history_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../settings/settings_screen.dart';
import '../../data/database/db_helper.dart';
import '../auth/login_screen.dart';

class AppDrawer extends StatelessWidget {
  final String role;

  const AppDrawer({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.blue),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                role.toUpperCase(),
                style: const TextStyle(fontSize: 22, color: Colors.white),
              ),
            ),
          ),

          // ADMIN MENU
          if (role == 'admin') ...[
            drawerItem(context, Icons.dashboard, "Dashboard",
                DashboardScreen(role: role)),
            drawerItem(context, Icons.people, "Customers",
                CustomerListScreen(role: role)),
            drawerItem(context, Icons.receipt_long, "Orders",
                OrderListScreen(role: role)),
            drawerItem(context, Icons.history, "Order History",
                OrderHistoryScreen(role: role)),
            drawerItem(context, Icons.settings, "Settings",
                SettingsScreen(role: role)),
          ],

          // WORKER MENU
          if (role == 'worker') ...[
            drawerItem(context, Icons.receipt_long, "Orders",
                OrderListScreen(role: role)),
            drawerItem(context, Icons.history, "Completed Work",
                OrderHistoryScreen(role: role)),
          ],

          // CUSTOMER MENU
          if (role == 'customer') ...[
            drawerItem(context, Icons.receipt, "My Orders",
                OrderListScreen(role: role)),
            drawerItem(context, Icons.history, "Order Status",
                OrderHistoryScreen(role: role)),
          ],

          const Spacer(),

          // LOGOUT BUTTON — common for all roles
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout"),
            onTap: () async {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget drawerItem(
      BuildContext context, IconData icon, String title, Widget page) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
    );
  }
}
