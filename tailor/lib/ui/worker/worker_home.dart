import 'package:flutter/material.dart';

class WorkerHome extends StatelessWidget {
  const WorkerHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Worker Panel"),
      ),
      body: const Center(child: Text("Welcome Worker")),
    );
  }
}
