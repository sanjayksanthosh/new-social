import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/firebase_service.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'login_screen.dart';
import 'main_layout.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _hasSeeded = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          // Seed test data once after first sign-in
          if (!_hasSeeded) {
            _hasSeeded = true;
            FirebaseService.seedTestData();
          }
          return const MainLayout();
        }

        return ChangeNotifierProvider(
          create: (_) => AuthViewModel(),
          child: const LoginScreen(),
        );
      },
    );
  }
}
