import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

// User profile screen
class ProfileScreen extends StatelessWidget {

  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {

    // Get current Firebase user
    User? user = FirebaseAuth.instance.currentUser;

    // Default user details
    String name = 'User';
    String email = 'Not available';

    // Get user name
    if (user?.displayName != null &&
        user!.displayName!.trim().isNotEmpty) {

      name = user.displayName!;

    }

    // Get user email
    if (user?.email != null) {

      email = user!.email!;

    }

    // Get theme colors
    Color mainColor = Theme.of(context).colorScheme.primary;
    Color cardColor = Theme.of(context).cardColor;

    return Scaffold(

      // Profile screen title
      appBar: AppBar(
        title: const Text('My Profile'),
      ),

      body: SafeArea(

        child: SingleChildScrollView(

          padding: const EdgeInsets.all(20),

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [

              const SizedBox(height: 20),

              // Profile icon
              Center(

                child: CircleAvatar(

                  radius: 50,

                  backgroundColor: cardColor,

                  child: Icon(
                    Icons.person_outline,
                    size: 55,
                    color: mainColor,
                  ),

                ),
              ),

              const SizedBox(height: 16),

              // User full name
              Text(
                name,
                textAlign: TextAlign.center,

                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              // User email address
              Text(
                email,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),

              const SizedBox(height: 35),

              // Account information title
              const Text(
                'Account Information',

                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              // Account information card
              Container(

                padding: const EdgeInsets.all(8),

                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                ),

                child: Column(

                  children: [

                    // Full name information
                    ListTile(

                      leading: Icon(
                        Icons.person_outline,
                        color: mainColor,
                      ),

                      title: const Text('Full Name'),

                      subtitle: Text(name),

                    ),

                    const Divider(),

                    // Email information
                    ListTile(

                      leading: Icon(
                        Icons.email_outlined,
                        color: mainColor,
                      ),

                      title: const Text('Email Address'),

                      subtitle: Text(email),

                    ),

                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Wellness message
              const Text(
                'Small breaks, healthier days.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
