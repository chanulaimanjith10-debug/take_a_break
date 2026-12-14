import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/settings_sync_service.dart';
import '../theme/app_theme.dart';
import 'profile_screen.dart';


class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}


class _SettingsScreenState extends State<SettingsScreen> {
  final database = DatabaseService.instance;
  final auth = AuthService();

  final breakIntervals = [20, 30, 45, 60];
  final dailyGoals = [2, 3, 4, 5, 6, 8, 10];

  int breakInterval = 45;
  int dailyGoal = 4;
  bool notificationsEnabled = true;
  String themeMode = 'system';

  bool isLoading = true;
  bool isBusy = false;
  bool hasError = false;


  @override
  void initState() {
    super.initState();
    loadSettings();
  }


  // Load the user's saved settings from SQLite.
  Future<void> loadSettings() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final settings = await database.getUserSettings();

      if (!mounted) return;

      setState(() {
        breakInterval = settings['break_interval'] as int;
        dailyGoal = settings['daily_goal'] as int;
        notificationsEnabled = settings['notifications_enabled'] == 1;

        final savedTheme = settings['theme_mode'];

        if (savedTheme == 'light' || savedTheme == 'dark') {
          themeMode = savedTheme as String;
        } else {
          themeMode = 'system';
        }

        // Keep older saved values available in the dropdowns.
        if (!breakIntervals.contains(breakInterval)) {
          breakIntervals.add(breakInterval);
          breakIntervals.sort();
        }

        if (!dailyGoals.contains(dailyGoal)) {
          dailyGoals.add(dailyGoal);
          dailyGoals.sort();
        }
      });
    } catch (error) {
      debugPrint('Unable to load settings: $error');

      if (mounted) {
        setState(() => hasError = true);
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }


  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }


  // Save on the device first, then start cloud sync.
  Future<void> saveSettings({bool reset = false}) async {
    if (isBusy) return;

    final userId = auth.getCurrentUser()?.uid;
    setState(() => isBusy = true);

    try {
      if (reset) {
        await database.resetUserSettings();
      } else {
        await database.saveUserSettings(
          breakInterval,
          dailyGoal,
          notificationsEnabled,
          themeMode,
        );
      }

      if (userId != auth.getCurrentUser()?.uid) return;

      AppTheme.applyMode(reset ? 'system' : themeMode);

      // Let the screen continue without waiting for the network.
      unawaited(SettingsSyncService.instance.syncSettings());

      if (!mounted) return;

      if (reset) {
        setState(() {
          breakInterval = 45;
          dailyGoal = 4;
          notificationsEnabled = true;
          themeMode = 'system';
        });

        showMessage('Default settings restored on this device.');
      } else {
        showMessage('Settings saved on this device.');
      }
    } catch (error) {
      debugPrint('Unable to save settings: $error');

      if (mounted) {
        showMessage('Unable to update settings. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() => isBusy = false);
      }
    }
  }


  // Ask the user to confirm an action.
  Future<bool> confirmAction(
      String title,
      String message,
      String buttonText,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(buttonText),
            ),
          ],
        );
      },
    );

    return confirmed == true;
  }


  Future<void> resetSettings() async {
    final confirmed = await confirmAction(
      'Reset settings?',
      'Restore your default break preferences, reminders and theme.',
      'Reset',
    );

    if (mounted && confirmed) {
      await saveSettings(reset: true);
    }
  }


  // Send a password reset link to the signed-in email.
  Future<void> sendPasswordReset() async {
    final email = auth.getCurrentUser()?.email;

    if (email == null || email.isEmpty) {
      showMessage('This account has no email address.');
      return;
    }

    final confirmed = await confirmAction(
      'Reset password?',
      'Send a password reset link to $email?',
      'Send email',
    );

    if (!mounted || !confirmed || isBusy) return;

    setState(() => isBusy = true);

    try {
      await auth.resetPassword(email);

      if (mounted) {
        showMessage('Password reset email sent.');
      }
    } catch (error) {
      if (mounted) {
        showMessage('Unable to send the reset email. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() => isBusy = false);
      }
    }
  }


  Future<void> logout() async {
    final confirmed = await confirmAction(
      'Log out?',
      'You will need to log in again to access your settings.',
      'Log out',
    );

    if (!mounted || !confirmed || isBusy) return;

    final navigator = Navigator.of(context);
    setState(() => isBusy = true);

    try {
      await auth.logoutUser();

      if (navigator.mounted) {
        navigator.popUntil((route) => route.isFirst);
      }
    } catch (error) {
      if (mounted) {
        showMessage('Logout failed. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() => isBusy = false);
      }
    }
  }


  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }


  Widget heading(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(child: buildBody()),
    );
  }


  Widget buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (hasError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Unable to load settings.'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: loadSettings,
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        heading('Break Preferences'),

        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: const Text('Break Interval'),
                trailing: DropdownButton<int>(
                  value: breakInterval,
                  items: breakIntervals.map((minutes) {
                    return DropdownMenuItem(
                      value: minutes,
                      child: Text('$minutes min'),
                    );
                  }).toList(),
                  onChanged: isBusy
                      ? null
                      : (value) {
                    if (value != null) {
                      setState(() => breakInterval = value);
                    }
                  },
                ),
              ),

              const Divider(height: 1),

              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const Text('Daily Goal'),
                trailing: DropdownButton<int>(
                  value: dailyGoal,
                  items: dailyGoals.map((goal) {
                    return DropdownMenuItem(
                      value: goal,
                      child: Text('$goal breaks'),
                    );
                  }).toList(),
                  onChanged: isBusy
                      ? null
                      : (value) {
                    if (value != null) {
                      setState(() => dailyGoal = value);
                    }
                  },
                ),
              ),
            ],
          ),
        ),

        heading('Notifications'),

        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Break Reminders'),
            value: notificationsEnabled,
            onChanged: isBusy
                ? null
                : (value) {
              setState(() => notificationsEnabled = value);
            },
          ),
        ),

        heading('Appearance'),

        Card(
          child: ListTile(
            leading: const Icon(Icons.dark_mode_outlined),
            title: const Text('App Theme'),
            trailing: DropdownButton<String>(
              value: themeMode,
              items: const [
                DropdownMenuItem(value: 'system', child: Text('System')),
                DropdownMenuItem(value: 'light', child: Text('Light')),
                DropdownMenuItem(value: 'dark', child: Text('Dark')),
              ],
              onChanged: isBusy
                  ? null
                  : (value) {
                if (value != null) {
                  setState(() => themeMode = value);
                }
              },
            ),
          ),
        ),

        const SizedBox(height: 16),

        FilledButton.icon(
          onPressed: isBusy ? null : () => saveSettings(),
          icon: const Icon(Icons.save_outlined),
          label: Text(isBusy ? 'Please wait...' : 'Save Settings'),
        ),

        OutlinedButton.icon(
          onPressed: isBusy ? null : resetSettings,
          icon: const Icon(Icons.restart_alt),
          label: const Text('Reset to Default'),
        ),

        heading('Account'),

        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('View Profile'),
                trailing: const Icon(Icons.chevron_right),
                onTap: isBusy ? null : openProfile,
              ),

              const Divider(height: 1),

              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text('Reset Password'),
                onTap: isBusy ? null : sendPasswordReset,
              ),

              const Divider(height: 1),

              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Log out'),
                onTap: isBusy ? null : logout,
              ),
            ],
          ),
        ),

        heading('About'),

        const Card(
          child: ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Take a Break'),
            subtitle: Text('Version 1.0.0'),
          ),
        ),
      ],
    );
  }
}