import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/custom_button.dart';
import '../services/auth_service.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();
  String _email = '';
  String _password = '';
  String _confirmPassword = '';
  bool _isLoading = false;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Exercise 9: Start loading
    setState(() => _isLoading = true); 

    try {
      // Exercise 3: Create Firebase user
      User? user = await _authService.signUp(_email, _password);
      
      if (mounted && user != null) {
        // Exercise 3: Show success SnackBar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration successful! Signed in as ${user.email}')),
        );
      }
      // AuthGate handles navigation to HomeScreen

    } catch (e) {
      if (mounted) {
        String message = 'Registration failed. Please try again.';
        if (e is FirebaseAuthException) {
          // Provide specific feedback for common errors (Ex 3)
          message = e.code == 'email-already-in-use' 
              ? 'This email is already in use.' 
              : 'Registration Failed: ${e.code}';
        }
        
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
      appBar: AppBar(title: const Text('Sign Up')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0), // Exercise 10: Consistent padding
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Exercise 2: Email Field
              TextFormField(
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                onChanged: (val) => _email = val.trim(),
                // Exercise 10: Validate email format
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Email is required.';
                  if (!RegExp(r"^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+").hasMatch(val)) {
                    return 'Enter a valid email format.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              // Exercise 2: Password Field
              TextFormField(
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                onChanged: (val) => _password = val.trim(),
                // Exercise 10: Validate password strength
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Password is required.';
                  if (val.length < 6) return 'Password must be at least 6 characters.';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              // Exercise 2: Confirm Password Field
              TextFormField(
                decoration: const InputDecoration(labelText: 'Confirm Password'),
                obscureText: true,
                onChanged: (val) => _confirmPassword = val.trim(),
                // Exercise 2: Basic validation (password match)
                validator: (val) => val != _password ? 'Passwords do not match.' : null,
              ),
              const SizedBox(height: 30),
              
              // Exercise 2/8: Register button / Exercise 9: Loading Indicator
              _isLoading
                  ? const CircularProgressIndicator()
                  : CustomButton( 
                      text: 'Register',
                      onPressed: _isLoading ? null : _register,
                    ),
              
              const SizedBox(height: 20),
              
              TextButton(
                onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                child: const Text('Already have an account? Sign In'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}