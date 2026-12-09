import 'package:material_ui/material_ui.dart';
import '../services/auth_service.dart';


// Settings screen
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Logout function
  Future<void> logout(BuildContext context) async {

    // Display confirmation dialog
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'Are you sure you want to logout?',
          ),
          actions: [

            // Cancel logout
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            // Confirm logout
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    // Logout if confirmed
    if (confirm == true) {

      try {

        await AuthService().logoutUser();

        if (!context.mounted) {
          return;
        }

        // Close settings and return to authentication screen
        Navigator.popUntil(
          context,
              (route) => route.isFirst,
        );

      } catch (e) {

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Logout failed. Please try again.'),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    // Get theme colors
    Color mainColor = Theme.of(context).colorScheme.primary;
    Color cardColor = Theme.of(context).cardColor;

    return Scaffold(

      appBar: AppBar(
        title: const Text('Settings'),
      ),

      body: ListView(

        padding: const EdgeInsets.all(20),

        children: [

          // Preferences section
          const Text(
            'Preferences',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Card(
            color: cardColor,

            child: Column(
              children: [

                // Appearance settings
                ListTile(
                  leading: Icon(
                    Icons.dark_mode_outlined,
                    color: mainColor,
                  ),
                  title: const Text('Appearance'),
                  subtitle: const Text('System default'),
                  trailing: const Icon(Icons.chevron_right),
                ),

                const Divider(height: 1),

                // Break interval settings
                ListTile(
                  leading: Icon(
                    Icons.timer_outlined,
                    color: mainColor,
                  ),
                  title: const Text('Break Interval'),
                  subtitle: const Text('45 minutes'),
                  trailing: const Icon(Icons.chevron_right),
                ),

                const Divider(height: 1),

                // Daily goal settings
                ListTile(
                  leading: Icon(
                    Icons.flag_outlined,
                    color: mainColor,
                  ),
                  title: const Text('Daily Goal'),
                  subtitle: const Text('4 breaks per day'),
                  trailing: const Icon(Icons.chevron_right),
                ),

                const Divider(height: 1),

                // Notification settings
                ListTile(
                  leading: Icon(
                    Icons.notifications_outlined,
                    color: mainColor,
                  ),
                  title: const Text('Notifications'),
                  subtitle: const Text('Manage break reminders'),
                  trailing: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Account section
          const Text(
            'Account',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Card(
            color: cardColor,

            child: Column(
              children: [

                // Edit profile
                ListTile(
                  leading: Icon(
                    Icons.person_outline,
                    color: mainColor,
                  ),
                  title: const Text('Edit Profile'),
                  trailing: const Icon(Icons.chevron_right),
                ),

                const Divider(height: 1),

                // Change password
                ListTile(
                  leading: Icon(
                    Icons.lock_outline,
                    color: mainColor,
                  ),
                  title: const Text('Change Password'),
                  trailing: const Icon(Icons.chevron_right),
                ),

                const Divider(height: 1),


                // Logout
                ListTile(
                  leading: const Icon(
                    Icons.logout,
                    color: Colors.redAccent,
                  ),
                  title: const Text(
                    'Logout',
                    style: TextStyle(
                      color: Colors.redAccent,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),

                  // Call logout function
                  onTap: () {
                    logout(context);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // About section
          const Text(
            'About',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Card(
            color: cardColor,

            child: ListTile(
              leading: Icon(
                Icons.info_outline,
                color: mainColor,
              ),
              title: const Text('About App'),
              subtitle: const Text('Version 1.0.0'),
            ),
          ),

          const SizedBox(height: 30),

          // Application footer
          const Text(
            'Small breaks, healthier days.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}