import 'package:flutter/material.dart';
import 'package:tailorpro/services/auth_service.dart';
import 'package:tailorpro/screens/dashboards/tailor_dashboard.dart';
import 'package:tailorpro/screens/dashboards/customer_dashboard.dart';

class DashboardRouter extends StatefulWidget {
  const DashboardRouter({super.key});

  @override
  State<DashboardRouter> createState() => _DashboardRouterState();
}

class _DashboardRouterState extends State<DashboardRouter> {
  String? userRole;

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final auth = AuthService();
    final user = await auth.getUserData();
    setState(() => userRole = user['role']);
  }

  @override
  Widget build(BuildContext context) {
    if (userRole == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    if (userRole == 'Tailor') {
      return const TailorDashboard();
    } else if (userRole == 'Client') {
      return const CustomerDashboard();
    } else {
      return const Scaffold(
        body: Center(
          child: Text(
            'Unknown role. Please log in again.',
            style: TextStyle(color: Colors.redAccent),
          ),
        ),
      );
    }
  }
}
