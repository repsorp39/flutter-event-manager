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
    apiKey: 'AIzaSyCuvh2U-enY7qJ6WjgubULqk70vilSl-Tk',
    appId: '1:525871210968:web:bf2ee1f27fcd1fe67e12ad',
    messagingSenderId: '525871210968',
    projectId: 'flutter-event-manager-642ab',
    authDomain: 'flutter-event-manager-642ab.firebaseapp.com',
    storageBucket: 'flutter-event-manager-642ab.firebasestorage.app',
    measurementId: 'G-RP7WB4B8NB',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCocOJXHGlLkDdvZ94RdD_WAPkNlen_g40',
    appId: '1:525871210968:android:39914aa813960b487e12ad',
    messagingSenderId: '525871210968',
    projectId: 'flutter-event-manager-642ab',
    storageBucket: 'flutter-event-manager-642ab.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBYJADW2btPtOrZHnyOkC3mwZ8K1Bk80DM',
    appId: '1:525871210968:ios:c8a2ba0ff4cce3737e12ad',
    messagingSenderId: '525871210968',
    projectId: 'flutter-event-manager-642ab',
    storageBucket: 'flutter-event-manager-642ab.firebasestorage.app',
    iosBundleId: 'com.example.eventManager',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBYJADW2btPtOrZHnyOkC3mwZ8K1Bk80DM',
    appId: '1:525871210968:ios:c8a2ba0ff4cce3737e12ad',
    messagingSenderId: '525871210968',
    projectId: 'flutter-event-manager-642ab',
    storageBucket: 'flutter-event-manager-642ab.firebasestorage.app',
    iosBundleId: 'com.example.eventManager',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCuvh2U-enY7qJ6WjgubULqk70vilSl-Tk',
    appId: '1:525871210968:web:82ad2411b04297a17e12ad',
    messagingSenderId: '525871210968',
    projectId: 'flutter-event-manager-642ab',
    authDomain: 'flutter-event-manager-642ab.firebaseapp.com',
    storageBucket: 'flutter-event-manager-642ab.firebasestorage.app',
    measurementId: 'G-XLNM7T38F7',
  );
}
