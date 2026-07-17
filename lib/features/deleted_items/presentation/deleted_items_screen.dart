import 'package:flutter/material.dart';

class DeletedItemsScreen extends StatelessWidget {
  const DeletedItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Deleted Items')),
      body: const Center(child: Text('Deleted Items')),
    );
  }
}
