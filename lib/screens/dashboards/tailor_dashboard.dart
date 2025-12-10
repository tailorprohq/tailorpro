import 'package:flutter/material.dart';

class TailorDashboard extends StatelessWidget {
  const TailorDashboard({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: const Text('Tailor Dashboard'),
          backgroundColor: Colors.amberAccent,
        ),
        body: const Center(
          child: Text(
            'Welcome Tailor 👕',
            style: TextStyle(color: Colors.white, fontSize: 22),
          ),
        ),
      );
}
