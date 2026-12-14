# Take a Break

Take a Break is a Flutter app for short breaks while working or studying. It includes a break timer, guided stretches, eye rest, custom routines, history, daily goals, weekly analytics, streaks and badges.

## Run the app

1. Install Flutter and Android Studio. Use an Android device or a compatible 64-bit emulator.
2. Configure Firebase for the Android app. Enable Email/Password Authentication and create the default Cloud Firestore database.
3. Publish the repository's `firestore.rules` in Firebase Console.
4. Run `flutter pub get`, then `flutter run -t lib/main.dart`.

## How data is stored

SQLite keeps settings, break history, routines and badges on the device. Firebase Authentication identifies the user. Firestore stores a copy under the user's UID so another device can restore those records. Analytics and streaks are calculated from history. An online connection is required to finish deleting an account. Firestore retains a deletion marker to prevent stale clients from uploading data for that account.

## Verify before submission

- Run `flutter analyze` and `flutter test`.
- Sign in on two devices. Save settings and create, edit and delete a break and routine. Verify the records and badges on the second device.
- Repeat a change offline, restore the connection and verify the cloud record.
- Use a disposable account to test password confirmation and account deletion.
- Run `flutter build apk --release` and install the result on a test device. The current Gradle configuration signs release builds with the debug key. Configure a private release key before public distribution.

### Emulator test sequence

Use the updated app and a verified test account for the first seven checks. Use a separate disposable account for deletion.

| Check | Action | Expected result |
| --- | --- | --- |
| Authentication | Register, verify the email, then sign in | The dashboard opens for the verified account |
| Settings | Save a daily goal and change the theme | SQLite keeps both values and Firestore receives the change when online |
| Restore | Sign in on a second emulator or Android phone | The saved settings and existing records appear |
| Timer and quick breaks | Start, pause, resume and reset the timer. Complete Eye Rest and Stretch | The timer reacts correctly and completed breaks appear in History |
| History | Create, edit and remove a break, then reopen History on the second device | Both devices show the same visible records |
| Routines and badges | Create a routine with two steps, edit it, then delete it. Verify an unlocked badge | Routine steps stay in order and the badge appears once on both devices |
| Offline recovery | Disable emulator internet, change a setting and complete a break, then reconnect | The changes remain on the device and upload after sync runs |
| Account deletion | Verify the password and delete a disposable account | Sign-in returns to Login and that account's local records and cloud documents are removed |
| Release APK | Install the generated APK on a test device | The APK opens and the core flows work |

For submission, capture the Home dashboard, Settings, History, Routines and one successful cloud sync check. Record actual results after each test.
