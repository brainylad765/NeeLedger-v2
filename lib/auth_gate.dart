import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;
    
    // If user is logged in, show dashboard
    if (session != null) {
      return const DashboardScreen();
    }
    
    // Otherwise, show auth screen
    return const AuthScreen();
  }
}
