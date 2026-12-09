
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

// Forgot password screen
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {

  // Authentication service
  final AuthService authService = AuthService();

  // Email controller
  final TextEditingController emailController =
  TextEditingController();

  // Form key
  final GlobalKey<FormState> formKey =
  GlobalKey<FormState>();

  // Screen state
  bool isLoading = false;

  // Display messages
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // Send password reset email
  Future<void> resetPassword() async {

    // Validate email
    if (formKey.currentState!.validate() == false) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {

      // Send reset link using Firebase
      await authService.resetPassword(
        emailController.text.trim(),
      );

      if (!mounted) {
        return;
      }

      showMessage(
        'If an account exists, a password reset link will be sent. Check your email.',
      );

    } on FirebaseAuthException catch (e) {

      if (!mounted) {
        return;
      }

      // Handle password reset errors
      if (e.code == 'invalid-email') {

        showMessage('Please enter a valid email.');

      } else if (e.code == 'user-not-found') {

        showMessage(
          'If an account exists, a password reset link will be sent. Check your email.',
        );

      } else if (e.code == 'network-request-failed') {

        showMessage(
          'Please check your internet connection.',
        );

      } else if (e.code == 'too-many-requests') {

        showMessage(
          'Too many attempts. Please try again later.',
        );

      } else {

        showMessage(
          'Unable to send reset link. Please try again.',
        );

      }

    } catch (e) {

      if (mounted) {
        showMessage('Something went wrong.');
      }

    } finally {

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }

    }
  }

  // Release email controller
  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    // Get theme colors
    Color mainColor =
        Theme.of(context).colorScheme.primary;

    Color cardColor =
        Theme.of(context).cardColor;

    return Scaffold(

      // Screen title
      appBar: AppBar(
        title: const Text('Reset Password'),
      ),

      body: SafeArea(

        child: Center(

          child: SingleChildScrollView(

            padding: const EdgeInsets.all(24),

            child: Form(

              key: formKey,

              child: Column(

                crossAxisAlignment:
                CrossAxisAlignment.stretch,

                children: [

                  // Password reset icon
                  Center(
                    child: Container(

                      width: 85,
                      height: 85,

                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius:
                        BorderRadius.circular(24),
                      ),

                      child: Icon(
                        Icons.lock_reset,
                        size: 48,
                        color: mainColor,
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Screen heading
                  const Text(
                    'Forgot Password?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Screen description
                  const Text(
                    'Enter your email address to receive a password reset link.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Email field
                  TextFormField(

                    controller: emailController,

                    keyboardType:
                    TextInputType.emailAddress,

                    enabled: !isLoading,

                    decoration: InputDecoration(

                      labelText: 'Email',
                      hintText: 'Enter your email',

                      prefixIcon: const Icon(
                        Icons.email_outlined,
                      ),

                      filled: true,
                      fillColor: cardColor,

                      border: OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(14),
                      ),
                    ),

                    // Email validation
                    validator: (value) {

                      if (value == null ||
                          value.trim().isEmpty) {

                        return 'Please enter your email';

                      } else if (!RegExp(
                        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                      ).hasMatch(value.trim())) {

                        return 'Please enter a valid email';

                      } else {

                        return null;

                      }
                    },
                  ),

                  const SizedBox(height: 24),

                  // Send reset link button
                  SizedBox(

                    height: 55,

                    child: FilledButton(

                      onPressed:
                      isLoading ? null : resetPassword,

                      child: isLoading

                          ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                        ),
                      )

                          : const Text(
                        'Send Reset Link',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Return to login screen
                  TextButton(

                    onPressed: isLoading
                        ? null
                        : () {
                      Navigator.pop(context);
                    },

                    child: const Text(
                      'Back to Sign In',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
