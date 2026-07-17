import 'package:flutter/material.dart';

class WorkerProfileScreen extends StatelessWidget {
  final int workerId;
  const WorkerProfileScreen({super.key, required this.workerId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Worker Profile')),
      body: const Center(child: Text('Worker Profile')),
    );
  }
}
