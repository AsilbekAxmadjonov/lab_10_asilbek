import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/custom_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  final _profileFormKey = GlobalKey<FormState>();
  String? _newDisplayName;
  bool _isSaving = false;

  // Exercise 7: Update Firebase user profile
  Future<void> _updateProfile() async {
    if (!_profileFormKey.currentState!.validate()) return;
    if (_newDisplayName == null || _newDisplayName!.trim().isEmpty) return;

    setState(() => _isSaving = true);

    try {
      await _authService.updateDisplayName(_newDisplayName!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update profile.')),
        );
      }
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get current user info for display (Ex 6, 7)
    final String userEmail = _authService.currentUserEmail;
    final String userName = _authService.currentUserName;

    return Scaffold(
      appBar: AppBar(title: const Text('Home Screen')),
      body: SingleChildScrollView(
        // Exercise 6: Style UI using Container, Padding, and colors
        padding: const EdgeInsets.all(30.0), 
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Exercise 6: Display welcome message
            Card(
              elevation: 4,
              color: Colors.teal.shade50,
              margin: const EdgeInsets.only(bottom: 30),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Text(
                      'Hello, $userName!',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.teal.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Signed in as: $userEmail',
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            // Exercise 7: Profile Update Form
            const Text(
              'Update Display Name',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            Form(
              key: _profileFormKey,
              child: Column(
                children: [
                  TextFormField(
                    initialValue: userName != 'N/A' ? userName : '',
                    decoration: const InputDecoration(
                      labelText: 'New Display Name',
                    ),
                    onChanged: (val) => _newDisplayName = val.trim(),
                    validator: (val) => (val == null || val.isEmpty) ? 'Name cannot be empty.' : null,
                  ),
                  const SizedBox(height: 20),
                  // Update Profile Button
                  _isSaving
                      ? const Center(child: CircularProgressIndicator())
                      : CustomButton(
                          text: 'Update Profile',
                          onPressed: _isSaving ? null : _updateProfile,
                          color: Colors.teal.shade400,
                        ),
                ],
              ),
            ),

            const SizedBox(height: 50),

            // Exercise 6: Logout button
            CustomButton(
              text: 'Logout',
              onPressed: () async {
                await _authService.signOut();
                // AuthGate handles navigation back to SignInScreen
              },
              color: Colors.redAccent,
            ),
          ],
        ),
      ),
    );
  }
}