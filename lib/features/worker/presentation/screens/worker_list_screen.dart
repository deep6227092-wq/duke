import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WorkerListScreen extends StatelessWidget {
  const WorkerListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workers'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
        ],
      ),
      body: const Center(
        child: Text('No workers found. Tap + to add.'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/workers/add');
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
