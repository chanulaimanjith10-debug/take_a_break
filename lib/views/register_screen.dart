import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

// Registration screen
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {

  // Authentication service
  final AuthService authService = AuthService();

  // Text field controllers
  final TextEditingController nameController =
  TextEditingController();

  final TextEditingController emailController =
  TextEditingController();

  final TextEditingController passwordController =
  TextEditingController();

  final TextEditingController confirmPasswordController =
  TextEditingController();

  // Form key
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Screen state
  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool isLoading = false;

  // Display messages
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // Registration function
  Future<void> register() async {

    // Prevent multiple registration attempts
    if (isLoading) {
      return;
    }

    // Validate input fields
    if (formKey.currentState!.validate() == false) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {

      // Create Firebase user account
      await authService.registerUser(
        nameController.text.trim(),
        emailController.text.trim(),
        passwordController.text,
      );

      // Send verification email
      try {

        await authService.sendVerificationEmail();

        if (!mounted) {
          return;
        }

        showMessage(
          'Verification email sent successfully!',
        );

      } catch (error) {

        debugPrint('Verification email error: $error');

        if (!mounted) {
          return;
        }

        showMessage(
          'Account created. Please resend the verification email.',
        );
      }

      // Return to authentication screen
      if (!mounted) {
        return;
      }

      Navigator.popUntil(
        context,
            (route) => route.isFirst,
      );

    } on FirebaseAuthException catch (e) {

      debugPrint('Registration error code: ${e.code}');

      if (!mounted) {
        return;
      }

      // Handle registration errors
      if (e.code == 'email-already-in-use') {

        showMessage('This email is already registered.');

      } else if (e.code == 'weak-password') {

        showMessage('Please enter a stronger password.');

      } else if (e.code == 'invalid-email') {

        showMessage('Please enter a valid email.');

      } else if (e.code == 'network-request-failed') {

        showMessage('Please check your internet connection.');

      } else if (e.code == 'too-many-requests') {

        showMessage('Too many attempts. Please try again later.');

      } else {

        showMessage('Registration failed. Please try again.');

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

  // Release controllers
  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    // Get theme colors
    Color mainColor = Theme.of(context).colorScheme.primary;
    Color cardColor = Theme.of(context).cardColor;

    return Scaffold(

      // Screen title
      appBar: AppBar(
        title: const Text('Create Account'),
      ),

      body: SafeArea(

        child: Center(

          child: SingleChildScrollView(

            padding: const EdgeInsets.all(24),

            child: Form(

              key: formKey,

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.stretch,

                children: [

                  // Application logo
                  Center(
                    child: Container(
                      width: 85,
                      height: 85,

                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(24),
                      ),

                      child: Icon(
                        Icons.spa_outlined,
                        size: 48,
                        color: mainColor,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Application name
                  const Text(
                    'Take a Break',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Small breaks, healthier days.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14),
                  ),

                  const SizedBox(height: 30),

                  // Welcome section
                  const Text(
                    'Create your account',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Start your wellness journey today.',
                  ),

                  const SizedBox(height: 28),

                  // Full name field
                  TextFormField(

                    controller: nameController,

                    decoration: InputDecoration(
                      labelText: 'Full Name',
                      hintText: 'Enter your full name',
                      prefixIcon: const Icon(
                        Icons.person_outline,
                      ),
                      filled: true,
                      fillColor: cardColor,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),

                    // Name validation
                    validator: (value) {

                      if (value == null || value.trim().isEmpty) {

                        return 'Please enter your full name';

                      } else {

                        return null;

                      }
                    },
                  ),

                  const SizedBox(height: 18),

                  // Email field
                  TextFormField(

                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,

                    decoration: InputDecoration(
                      labelText: 'Email',
                      hintText: 'Enter your email',
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                      ),
                      filled: true,
                      fillColor: cardColor,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),

                    // Email validation
                    validator: (value) {

                      if (value == null || value.trim().isEmpty) {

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

                  const SizedBox(height: 18),

                  // Password field
                  TextFormField(

                    controller: passwordController,
                    obscureText: hidePassword,

                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: 'Enter your password',
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                      ),
                      filled: true,
                      fillColor: cardColor,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),

                      // Show or hide password
                      suffixIcon: IconButton(

                        onPressed: () {
                          setState(() {
                            hidePassword = !hidePassword;
                          });
                        },

                        icon: Icon(
                          hidePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),

                    // Password validation
                    validator: (value) {

                      if (value == null || value.isEmpty) {

                        return 'Please enter your password';

                      } else if (value.length < 6) {

                        return 'Password must have at least 6 characters';

                      } else {

                        return null;

                      }
                    },
                  ),

                  const SizedBox(height: 18),

                  // Confirm password field
                  TextFormField(

                    controller: confirmPasswordController,
                    obscureText: hideConfirmPassword,

                    decoration: InputDecoration(
                      labelText: 'Confirm Password',
                      hintText: 'Enter your password again',
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                      ),
                      filled: true,
                      fillColor: cardColor,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),

                      // Show or hide confirm password
                      suffixIcon: IconButton(

                        onPressed: () {
                          setState(() {
                            hideConfirmPassword =
                            !hideConfirmPassword;
                          });
                        },

                        icon: Icon(
                          hideConfirmPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),

                    // Confirm password validation
                    validator: (value) {

                      if (value == null || value.isEmpty) {

                        return 'Please confirm your password';

                      } else if (value != passwordController.text) {

                        return 'Passwords do not match';

                      } else {

                        return null;

                      }
                    },
                  ),

                  const SizedBox(height: 28),

                  // Create account button
                  SizedBox(

                    height: 55,

                    child: FilledButton(

                      onPressed: isLoading ? null : register,

                      child: isLoading

                          ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                        ),
                      )

                          : const Text(
                        'Create Account',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Login section
                  Row(

                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [

                      const Text('Already have an account?'),

                      TextButton(

                        onPressed: isLoading
                            ? null
                            : () {
                          Navigator.pop(context);
                        },

                        child: const Text('Sign In'),
                      ),
                    ],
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