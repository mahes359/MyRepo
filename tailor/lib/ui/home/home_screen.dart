import 'package:flutter/material.dart';
import '../drawer/app_drawer.dart';

class HomeScreen extends StatelessWidget {
  final String role;
  const HomeScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      drawer: AppDrawer(role: role), // <-- Correct role passed here
      appBar: AppBar(
        title: const Text("Tailor Management"),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),

      // ---------- CLEAN HOME PAGE ----------
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.checkroom, size: 90, color: cs.primary),
            const SizedBox(height: 20),
            Text(
              "Welcome!",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: cs.primary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Use the left menu to navigate",
              style: TextStyle(
                fontSize: 16,
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
