import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../services/auth_service.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends State<EmailVerificationScreen> {

  final AuthService authService = AuthService();

  bool isLoading = false;
  int remainingSeconds = 0;
  Timer? resendTimer;

  // Show feedback message
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Start resend countdown
  void startCountdown() {
    resendTimer?.cancel();

    setState(() {
      remainingSeconds = 60;
    });

    resendTimer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (remainingSeconds > 0) {
          setState(() {
            remainingSeconds--;
          });
        } else {
          timer.cancel();
        }
      },
    );
  }

  // Send verification email
  Future<void> resendEmail() async {

    if (isLoading || remainingSeconds > 0) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await authService.sendVerificationEmail();

      if (!mounted) return;

      startCountdown();

      showMessage('Verification email sent successfully.');

    } catch (error) {
      if (!mounted) return;

      showMessage(
        'Unable to send email. Please try again later.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Check email verification status
  Future<void> verifyEmail() async {

    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      bool isVerified =
      await authService.checkEmailVerification();

      if (!mounted) return;

      if (isVerified == true) {
        showMessage('Email verified successfully!');
      } else {
        showMessage(
          'Please verify your email using the link.',
        );
      }

    } catch (error) {
      if (!mounted) return;

      showMessage(
        'Verification failed. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Logout current user
  Future<void> logout() async {

    setState(() {
      isLoading = true;
    });

    try {
      await authService.logoutUser();
    } catch (error) {
      if (!mounted) return;

      showMessage('Unable to logout.');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Release timer resources
  @override
  void dispose() {
    resendTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final colorScheme = Theme.of(context).colorScheme;

    final String email =
        authService.getCurrentUser()?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Email Verification'),
        automaticallyImplyLeading: false,
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [

                // Email verification icon
                Container(
                  width: 110,
                  height: 110,

                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),

                  child: Icon(
                    Icons.mark_email_read_outlined,
                    size: 55,
                    color: colorScheme.primary,
                  ),
                ),

                const SizedBox(height: 30),

                const Text(
                  'Verify your email',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Verify your email address to activate '
                      'your account.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),

                const SizedBox(height: 20),

                // Display user email address
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),

                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(15),
                  ),

                  child: Text(
                    email,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colorScheme.onPrimaryContainer,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Open your email inbox and click the '
                      'verification link. Then return to the app.',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 30),

                // Verify email button
                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: FilledButton.icon(
                    onPressed: isLoading
                        ? null
                        : verifyEmail,

                    icon: const Icon(
                      Icons.check_circle_outline,
                    ),

                    label: const Text(
                      "I've Verified My Email",
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Resend verification email button
                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: OutlinedButton.icon(
                    onPressed:
                    isLoading || remainingSeconds > 0
                        ? null
                        : resendEmail,

                    icon: const Icon(Icons.email_outlined),

                    label: Text(
                      remainingSeconds > 0
                          ? 'Resend in ${remainingSeconds}s'
                          : 'Resend Verification Email',
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                if (isLoading)
                  const CircularProgressIndicator(),

                const SizedBox(height: 15),

                const Text(
                  "Can't find the email? Check your spam folder.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13),
                ),

                const SizedBox(height: 25),

                // Return to login button
                TextButton.icon(
                  onPressed: isLoading ? null : logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Back to Login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}