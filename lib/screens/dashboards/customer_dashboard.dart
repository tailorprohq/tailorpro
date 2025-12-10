import 'package:flutter/material.dart';

class CustomerDashboard extends StatelessWidget {
  const CustomerDashboard({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: const Text('Client Dashboard'),
          backgroundColor: Colors.lightBlueAccent,
        ),
        body: const Center(
          child: Text(
            'Welcome Client 🛍️',
            style: TextStyle(color: Colors.white, fontSize: 22),
          ),
        ),
      );
}
