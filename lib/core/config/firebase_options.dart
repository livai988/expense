import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Firebase is not configured for web in this project.',
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Firebase is not configured for ${defaultTargetPlatform.name}.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC5Lg8SrfN0LcrJmR8XNuAKbQUQsa6G9uM',
    appId: '1:300969018697:android:f5975a5faae16cd7a8c698',
    messagingSenderId: '300969018697',
    projectId: 'expense-tracker-app-20261216',
    storageBucket: 'expense-tracker-app-20261216.firebasestorage.app',
  );
}
