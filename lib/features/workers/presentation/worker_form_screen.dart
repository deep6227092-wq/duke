import 'package:flutter/material.dart';

class WorkerFormScreen extends StatelessWidget {
  final int? workerId;
  const WorkerFormScreen({super.key, this.workerId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Worker Form')),
      body: const Center(child: Text('Worker Form')),
    );
  }
}
