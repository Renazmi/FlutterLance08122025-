import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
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
    apiKey: 'AIzaSyBWs5KkkUH0iyM_qPgkxBt-2rJjPRTp11U',
    appId: '1:623736550113:web:2d6fcce65f56846c043da0',
    messagingSenderId: '623736550113',
    projectId: 'renazmi-a150a',
    authDomain: 'renazmi-a150a.firebaseapp.com',
    storageBucket: 'renazmi-a150a.firebasestorage.app',
    measurementId: 'G-TE20WZQL5G',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDcLc4PPAu1rDBqhup25gsrgoWYaVadCe4',
    appId: '1:623736550113:android:c140510d29823d20043da0',
    messagingSenderId: '623736550113',
    projectId: 'renazmi-a150a',
    storageBucket: 'renazmi-a150a.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBvLCGNFhrQ-f2lykm3bk_gYqy50WWdRSM',
    appId: '1:623736550113:ios:f2fc16c0d682b492043da0',
    messagingSenderId: '623736550113',
    projectId: 'renazmi-a150a',
    storageBucket: 'renazmi-a150a.firebasestorage.app',
    iosClientId: '623736550113-m2sep283hf8mqv5ei2utvedihii4oma9.apps.googleusercontent.com',
    iosBundleId: 'com.example.enri',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBvLCGNFhrQ-f2lykm3bk_gYqy50WWdRSM',
    appId: '1:623736550113:ios:f2fc16c0d682b492043da0',
    messagingSenderId: '623736550113',
    projectId: 'renazmi-a150a',
    storageBucket: 'renazmi-a150a.firebasestorage.app',
    iosClientId: '623736550113-m2sep283hf8mqv5ei2utvedihii4oma9.apps.googleusercontent.com',
    iosBundleId: 'com.example.enri',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBWs5KkkUH0iyM_qPgkxBt-2rJjPRTp11U',
    appId: '1:623736550113:web:2d6fcce65f56846c043da0',
    messagingSenderId: '623736550113',
    projectId: 'renazmi-a150a',
    authDomain: 'renazmi-a150a.firebaseapp.com',
    storageBucket: 'renazmi-a150a.firebasestorage.app',
    measurementId: 'G-TE20WZQL5G',
  );

} 