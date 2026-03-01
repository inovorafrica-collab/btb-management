import 'package:flutter/material.dart';
import 'package:provider/provider.dart';                     // ← provider package
import 'package:insurance_management_app/screens/login_screen.dart';
import 'package:insurance_management_app/screens/dashboard_screen.dart';
import 'package:insurance_management_app/screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(                           // ← provide BranchProvider
      create: (_) => BranchProvider(),                       // ← defined inside dashboard_screen.dart
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'BTB Insurance',
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/dashboard': (context) => const DashboardScreen(),
        },
      ),
    );
  }
}