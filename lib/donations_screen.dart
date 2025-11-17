import 'package:flutter/material.dart';

class DonationsScreen extends StatelessWidget {
  const DonationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Donations')),
      body: const Center(
        child: Text('List of past and active donations will appear here.'),
      ),
    );
  }
}
