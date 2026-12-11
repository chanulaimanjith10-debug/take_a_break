import 'package:firebase_auth/firebase_auth.dart';

// Authentication service
class AuthService {

  // Firebase authentication instance
  final FirebaseAuth auth = FirebaseAuth.instance;

  // Register new user
  Future<UserCredential> registerUser(
      String name,
      String email,
      String password,
      ) async {

    // Create Firebase user account
    UserCredential userCredential =
    await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    // Save user name
    await userCredential.user?.updateDisplayName(
      name.trim(),
    );

    return userCredential;
  }

  // Send email verification link
  Future<void> sendVerificationEmail() async {

    User? user = auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    } else {
      if (user.emailVerified == false) {
        await user.sendEmailVerification();
      }
    }
  }

  // Check email verification status
  Future<bool> checkEmailVerification() async {

    User? user = auth.currentUser;

    if (user == null) {
      return false;
    } else {

      // Refresh user information
      await user.reload();

      User? updatedUser = auth.currentUser;

      if (updatedUser != null) {
        if (updatedUser.emailVerified == true) {

          // Refresh authentication token
          await updatedUser.getIdToken(true);

          return true;
        }
      }

      return false;
    }
  }

  // Login user
  Future<UserCredential> loginUser(
      String email,
      String password,
      ) async {

    UserCredential userCredential =
    await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    return userCredential;
  }

  // Logout user
  Future<void> logoutUser() async {

    await auth.signOut();

  }

  // Send password reset email
  Future<void> resetPassword(String email) async {

    await auth.sendPasswordResetEmail(
      email: email.trim(),
    );

  }

  // Get current logged-in user
  User? getCurrentUser() {

    return auth.currentUser;

  }

  // Check authentication state
  Stream<User?> authStateChanges() {

    return auth.authStateChanges();

  }
}