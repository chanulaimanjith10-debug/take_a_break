import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AccountCloudCleanup {
  AccountCloudCleanup._();

  // Stop other devices from uploading records while deletion runs.
  static Future<void> deleteUserData(String userId) async {
    if (FirebaseAuth.instance.currentUser?.uid != userId) {
      throw StateError('The signed-in account changed.');
    }

    final firestore = FirebaseFirestore.instance;
    final user = firestore.collection('users').doc(userId);
    await user.collection('account_state').doc('deletion').set({
      'started': true,
    });

    await user.collection('preferences').doc('settings').delete();

    for (final name in ['break_logs', 'routines', 'badges']) {
      final collection = user.collection(name);

      while (true) {
        final page = await collection
            .limit(200)
            .get(const GetOptions(source: Source.server));

        if (page.docs.isEmpty) break;

        final batch = firestore.batch();
        for (final document in page.docs) {
          batch.delete(document.reference);
        }
        await batch.commit();
      }
    }
  }
}
