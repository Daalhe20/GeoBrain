import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC5xZkPOE-6N-VOm6rO0a3TKMTsmLU7-lM',
    appId: '1:918779408307:web:f6580cffeb01dcdba125c6',
    messagingSenderId: '918779408307',
    projectId: 'puzzletopia-f6bd7',
    authDomain: 'puzzletopia-f6bd7.firebaseapp.com',
    storageBucket: 'puzzletopia-f6bd7.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC5xZkPOE-6N-VOm6rO0a3TKMTsmLU7-lM',
    appId: '1:918779408307:android:f6580cffeb01dcdba125c6',
    messagingSenderId: '918779408307',
    projectId: 'puzzletopia-f6bd7',
    storageBucket: 'puzzletopia-f6bd7.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC5xZkPOE-6N-VOm6rO0a3TKMTsmLU7-lM',
    appId: '1:918779408307:ios:f6580cffeb01dcdba125c6',
    messagingSenderId: '918779408307',
    projectId: 'puzzletopia-f6bd7',
    storageBucket: 'puzzletopia-f6bd7.firebasestorage.app',
    iosBundleId: 'com.example.lifezle',
  );
}