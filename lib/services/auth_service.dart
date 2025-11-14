import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream to listen to auth state changes (Used by AuthGate)
  Stream<User?> get user => _auth.authStateChanges();

  // Exercise 3: User Registration
  Future<User?> signUp(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Automatically assign a basic display name upon creation
      await result.user?.updateDisplayName('New User');
      return result.user;
    } 
    // Generic catch (e) is used to handle web's JavaScript errors gracefully
    catch (e) {
      rethrow; 
    }
  }

  // Exercise 4: User Sign-In
  Future<User?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } 
    catch (e) {
      rethrow;
    }
  }

  // Exercise 6: User Logout
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Exercise 5: Password Reset
  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // Exercise 7: Update Profile
  Future<void> updateDisplayName(String newName) async {
    await _auth.currentUser?.updateDisplayName(newName);
  }
  
  // Getter for the current user's email or display name
  String get currentUserName => _auth.currentUser?.displayName ?? 'N/A';
  String get currentUserEmail => _auth.currentUser?.email ?? 'N/A';
}