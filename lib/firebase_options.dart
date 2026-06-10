import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  const DefaultFirebaseOptions._();

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return web;
      default:
        throw UnsupportedError('Firebase is not configured for this platform.');
    }
  }

  // Replace these placeholders by running:
  // flutterfire configure --project=<your-firebase-project-id>
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'REPLACE_WITH_WEB_API_KEY',
    appId: '1:000000000000:web:techniciananywhere',
    messagingSenderId: '000000000000',
    projectId: 'technician-anywhere',
    authDomain: 'technician-anywhere.firebaseapp.com',
    storageBucket: 'technician-anywhere.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REPLACE_WITH_ANDROID_API_KEY',
    appId: '1:000000000000:android:techniciananywhere',
    messagingSenderId: '000000000000',
    projectId: 'technician-anywhere',
    storageBucket: 'technician-anywhere.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_WITH_IOS_API_KEY',
    appId: '1:000000000000:ios:techniciananywhere',
    messagingSenderId: '000000000000',
    projectId: 'technician-anywhere',
    storageBucket: 'technician-anywhere.appspot.com',
    iosBundleId: 'com.example.technicianApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'REPLACE_WITH_MACOS_API_KEY',
    appId: '1:000000000000:ios:techniciananywheremacos',
    messagingSenderId: '000000000000',
    projectId: 'technician-anywhere',
    storageBucket: 'technician-anywhere.appspot.com',
    iosBundleId: 'com.example.technicianApp',
  );
}
