import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_screen.dart';
import 'sign_in_screen.dart';
import '../services/auth_service.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // Listens to the Firebase auth state stream
    return StreamBuilder<User?>(
      stream: AuthService().user,
      builder: (context, snapshot) {
        // Show loading indicator while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // If user is logged in (User object is not null)
        if (snapshot.hasData) {
          return const HomeScreen();
        } 
        
        // If user is NOT logged in (User object is null)
        return const SignInScreen();
      },
    );
  }
}