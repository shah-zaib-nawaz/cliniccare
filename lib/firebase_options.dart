// Placeholder Firebase configuration.
// Replace with `flutterfire configure` output before connecting to your live Firebase project.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static bool get isConfigured =>
      android.apiKey != 'YOUR_ANDROID_API_KEY' &&
      android.projectId != 'YOUR_PROJECT_ID';

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - ClinicCare targets Android.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are only configured for Android.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC9jaMczVtjlKI2d7q9OgvcrQLcUUrCYOg',
    appId: '1:303526386933:android:47e928dce8d7de25cd39bc',
    messagingSenderId: '303526386933',
    projectId: 'cliniccare-f73a2',
    storageBucket: 'cliniccare-f73a2.firebasestorage.app',
  );
}
