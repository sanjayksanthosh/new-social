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
        return linux;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyA1I6zZmye7Op_ogLcAA7oxiqZTFzVqi5Y',
    appId: '1:159219441707:web:965d81d34669d712380a6e',
    messagingSenderId: '159219441707',
    projectId: 'hidden-b297f',
    authDomain: 'hidden-b297f.firebaseapp.com',
    storageBucket: 'hidden-b297f.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA1I6zZmye7Op_ogLcAA7oxiqZTFzVqi5Y',
    appId: '1:159219441707:android:965d81d34669d712380a6e',
    messagingSenderId: '159219441707',
    projectId: 'hidden-b297f',
    storageBucket: 'hidden-b297f.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA1I6zZmye7Op_ogLcAA7oxiqZTFzVqi5Y',
    appId: '1:159219441707:ios:965d81d34669d712380a6e',
    messagingSenderId: '159219441707',
    projectId: 'hidden-b297f',
    storageBucket: 'hidden-b297f.firebasestorage.app',
    iosClientId: '159219441707',
    iosBundleId: 'com.example.socialApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyA1I6zZmye7Op_ogLcAA7oxiqZTFzVqi5Y',
    appId: '1:159219441707:ios:965d81d34669d712380a6e',
    messagingSenderId: '159219441707',
    projectId: 'hidden-b297f',
    storageBucket: 'hidden-b297f.firebasestorage.app',
    iosClientId: '159219441707',
    iosBundleId: 'com.example.socialApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyA1I6zZmye7Op_ogLcAA7oxiqZTFzVqi5Y',
    appId: '1:159219441707:web:965d81d34669d712380a6e',
    messagingSenderId: '159219441707',
    projectId: 'hidden-b297f',
    authDomain: 'hidden-b297f.firebaseapp.com',
    storageBucket: 'hidden-b297f.firebasestorage.app',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'AIzaSyA1I6zZmye7Op_ogLcAA7oxiqZTFzVqi5Y',
    appId: '1:159219441707:web:965d81d34669d712380a6e',
    messagingSenderId: '159219441707',
    projectId: 'hidden-b297f',
    authDomain: 'hidden-b297f.firebaseapp.com',
    storageBucket: 'hidden-b297f.firebasestorage.app',
  );
}
