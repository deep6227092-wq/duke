import 'package:flutter/material.dart';

class FaceRegistrationScreen extends StatelessWidget {
  final int workerId;
  const FaceRegistrationScreen({super.key, required this.workerId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Face Registration')),
      body: const Center(child: Text('Face Registration')),
    );
  }
}
