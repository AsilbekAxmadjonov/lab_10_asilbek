import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/custom_button.dart';
import '../services/auth_service.dart';
import 'sign_up_screen.dart';
import 'reset_password_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();
  String _email = '';
  String _password = '';
  bool _isLoading = false; // Exercise 9: Loading Indicator

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Exercise 9: Start loading
    setState(() => _isLoading = true);

    try {
      // Exercise 4: Authenticate with Firebase
      await _authService.signIn(_email, _password);
      // Navigation is handled automatically by AuthGate on success!

    } catch (e) {
      if (mounted) {
        String message = 'Login failed. Check your email and password.';
        if (e is FirebaseAuthException) {
          // Provide specific feedback for common errors
          message = e.code == 'user-not-found' 
              ? 'No account found for this email.' 
              : e.code == 'wrong-password' ? 'Incorrect password.' : 'Login Failed.';
        }
        
        // Show error message (Ex 4)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } finally {
      // Exercise 9: Stop loading
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      // Exercise 1: Simple Column layout with padding
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0), // Exercise 10: Consistent padding
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Exercise 1: Email TextField
              TextFormField(
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                onChanged: (val) => _email = val.trim(),
                // Exercise 10: Validate email format
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Email is required.'; // Ex 1: Validate empty
                  if (!RegExp(r"^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+").hasMatch(val)) {
                    return 'Enter a valid email format.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              // Exercise 1: Password TextField
              TextFormField(
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                onChanged: (val) => _password = val.trim(),
                 // Exercise 10: Validate password strength
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Password is required.'; // Ex 1: Validate empty
                  if (val.length < 6) return 'Password must be at least 6 characters.';
                  return null;
                },
              ),
              const SizedBox(height: 10),
              
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  // Exercise 5: Forgot Password link
                  onPressed: _isLoading ? null : () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const ResetPasswordScreen()),
                    );
                  },
                  child: const Text('Forgot Password?', style: TextStyle(color: Colors.teal)),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Exercise 1/8: Login button / Exercise 9: Loading Indicator
              _isLoading
                  ? const CircularProgressIndicator()
                  : CustomButton( 
                      text: 'Login',
                      onPressed: _isLoading ? null : _signIn, // Ex 9: Disable when loading
                    ),
              
              const SizedBox(height: 20),
              
              TextButton(
                onPressed: _isLoading ? null : () {
                  // Navigate to sign-up screen
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const SignUpScreen()),
                  );
                },
                child: const Text('Need an account? Register'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}