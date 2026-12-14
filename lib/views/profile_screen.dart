import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/account_cloud_cleanup.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isDeleting = false;
  String? cleanupUserId;

  // Show a message at the bottom of the screen.
  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Ask the user to confirm deletion with their password.
  Future<String?> showDeleteDialog() async {
    String password = '';

    return showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete account?'),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Your account will be permanently deleted. Your break '
                  'history, routines, badges and settings on this device '
                  'will also be removed.',
                ),

                const SizedBox(height: 16),

                TextField(
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: const InputDecoration(
                    labelText: 'Current password',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    password = value;
                  },
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, password);
              },
              child: const Text('Delete account'),
            ),
          ],
        );
      },
    );
  }

  // Delete the Firebase account after checking the password.
  Future<void> deleteAccount() async {
    if (isDeleting) return;

    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email;

    if (user == null || email == null) {
      showMessage('Please sign in with your email and password.');
      return;
    }

    final password = await showDeleteDialog();

    if (!mounted || password == null) return;

    if (password.isEmpty) {
      showMessage('Enter your current password.');
      return;
    }

    if (FirebaseAuth.instance.currentUser?.uid != user.uid) {
      showMessage('Your session changed. Please sign in again.');
      return;
    }

    setState(() {
      isDeleting = true;
    });

    try {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );

      await user.reauthenticateWithCredential(credential);
      await AccountCloudCleanup.deleteUserData(user.uid);
      await user.delete();

      if (!mounted) return;

      // Keep the ID so device cleanup can be retried if needed.
      setState(() {
        cleanupUserId = user.uid;
      });

      await finishDeviceCleanup();
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;

      if (error.code == 'wrong-password' ||
          error.code == 'invalid-credential') {
        showMessage('The password could not be verified.');
      } else if (error.code == 'network-request-failed') {
        showMessage('Check your internet connection and try again.');
      } else {
        showMessage('Deletion could not finish. Reconnect and try again.');
      }
    } catch (error) {
      debugPrint('Account deletion failed: $error');

      if (mounted) {
        showMessage('Deletion could not finish. Reconnect and try again.');
      }
    } finally {
      if (mounted && isDeleting) {
        setState(() {
          isDeleting = false;
        });
      }
    }
  }

  // Remove only the deleted user's records from SQLite.
  Future<void> deleteLocalData(String userId) async {
    final database = await DatabaseService.instance.database;

    await database.transaction((transaction) async {
      // Remove routine steps before removing their routines.
      await transaction.delete(
        'routine_steps',
        where: 'routine_id IN (SELECT id FROM routines WHERE user_id = ?)',
        whereArgs: [userId],
      );

      final tables = ['routines', 'break_logs', 'user_badges', 'user_settings'];

      for (final table in tables) {
        await transaction.delete(
          table,
          where: 'user_id = ?',
          whereArgs: [userId],
        );
      }
    });
  }

  // Cancel the reminder and remove the account's device data.
  Future<void> finishDeviceCleanup() async {
    final userId = cleanupUserId;

    if (userId == null) return;

    setState(() {
      isDeleting = true;
    });

    try {
      await NotificationService.instance.cancelBreakReminder();
      await deleteLocalData(userId);

      if (!mounted) return;

      setState(() {
        cleanupUserId = null;
        isDeleting = false;
      });

      // The authentication listener shows the Login screen.
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      debugPrint('Device cleanup failed: $error');

      if (mounted) {
        setState(() {
          isDeleting = false;
        });

        showMessage('Account deleted. Tap Retry to remove device data.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName?.trim();
    final email = user?.email ?? 'Not available';
    final theme = Theme.of(context);

    String name = 'User';

    if (displayName != null && displayName.isNotEmpty) {
      name = displayName;
    }

    return PopScope(
      canPop: !isDeleting && cleanupUserId == null,

      child: Scaffold(
        appBar: AppBar(title: const Text('My Profile')),

        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),

            children: [
              const SizedBox(height: 20),

              Center(
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: theme.cardColor,
                  child: Icon(
                    Icons.person_outline,
                    size: 55,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(email, textAlign: TextAlign.center),

              const SizedBox(height: 35),

              const Text(
                'Account Information',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 15),

              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: const Text('Full Name'),
                      subtitle: Text(name),
                    ),

                    const Divider(height: 1),

                    ListTile(
                      leading: const Icon(Icons.email_outlined),
                      title: const Text('Email Address'),
                      subtitle: Text(email),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              if (cleanupUserId != null)
                FilledButton(
                  onPressed: isDeleting ? null : finishDeviceCleanup,
                  child: Text(
                    isDeleting ? 'Cleaning up...' : 'Retry device cleanup',
                  ),
                )
              else
                OutlinedButton.icon(
                  onPressed: isDeleting || user == null ? null : deleteAccount,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(isDeleting ? 'Deleting...' : 'Delete Account'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
