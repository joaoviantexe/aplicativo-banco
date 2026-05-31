import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD8x82oTKRZsm9AzH514o8lZdEDxElf7_8',
    appId: '1:580253361136:web:4c1be6961528d82fcf3335',
    messagingSenderId: '580253361136',
    projectId: 'aerowallet-db',
    authDomain: 'aerowallet-db.firebaseapp.com',
    storageBucket: 'aerowallet-db.firebasestorage.app',
    measurementId: 'G-5L1JE1YC88',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDKolvk8FbTd4k2JVcZKwmugrOIuDc-kZY',
    appId: '1:580253361136:android:fc3102d7b38c883acf3335',
    messagingSenderId: '580253361136',
    projectId: 'aerowallet-db',
    storageBucket: 'aerowallet-db.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDchWFzTIGRwQRbm8n4evDNeGDZs7q_4WM',
    appId: '1:580253361136:ios:732a0476b0f1aea8cf3335',
    messagingSenderId: '580253361136',
    projectId: 'aerowallet-db',
    storageBucket: 'aerowallet-db.firebasestorage.app',
    iosBundleId: 'com.example.aerowallet',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDchWFzTIGRwQRbm8n4evDNeGDZs7q_4WM',
    appId: '1:580253361136:ios:732a0476b0f1aea8cf3335',
    messagingSenderId: '580253361136',
    projectId: 'aerowallet-db',
    storageBucket: 'aerowallet-db.firebasestorage.app',
    iosBundleId: 'com.example.aerowallet',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyD8x82oTKRZsm9AzH514o8lZdEDxElf7_8',
    appId: '1:580253361136:web:06b66e092889c3c4cf3335',
    messagingSenderId: '580253361136',
    projectId: 'aerowallet-db',
    authDomain: 'aerowallet-db.firebaseapp.com',
    storageBucket: 'aerowallet-db.firebasestorage.app',
    measurementId: 'G-KDB160SZEP',
  );
}
