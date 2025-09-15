// GENERATED FILE — DO NOT EDIT MANUALLY
// Your Firebase project: doctorxx-91912

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyChe9lHSw0A2__QMhxua4TxZtEw6xQaexQ",
    authDomain: "doctorxx-91912.firebaseapp.com",
    projectId: "doctorxx-91912",
    storageBucket: "doctorxx-91912.firebasestorage.app",
    messagingSenderId: "487044432882",
    appId: "1:487044432882:web:f0153d50f597223ae9616b",
    measurementId: "G-EMB95DJ06N",
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyChe9lHSw0A2__QMhxua4TxZtEw6xQaexQ",
    appId: "1:487044432882:web:f0153d50f597223ae9616b", // replace from Firebase Console
    messagingSenderId: "487044432882",
    projectId: "doctorxx-91912",
    storageBucket: "doctorxx-91912.firebasestorage.app",
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzaSyChe9lHSw0A2__QMhxua4TxZtEw6xQaexQ",
    appId: "1:487044432882:web:f0153d50f597223ae9616b", // replace from Firebase Console
    messagingSenderId: "487044432882",
    projectId: "doctorxx-91912",
    storageBucket: "doctorxx-91912.firebasestorage.app",
    iosBundleId: "com.doctor.doctorx",
  );

  static const FirebaseOptions macos = ios;
}
