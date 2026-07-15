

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
    apiKey: 'AIzaSyB6NPE94Wmg8j5WW2d6LmOHMJvOQ_MOwvQ',
    appId: '1:341871686126:web:fac2552fd279ec32c81eff',
    messagingSenderId: '341871686126',
    projectId: 'jvictor-ee',
    authDomain: 'jvictor-ee.firebaseapp.com',
    storageBucket: 'jvictor-ee.firebasestorage.app',
    measurementId: 'G-EWLB0SNV0S',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDi984Zbd3EPdauRM0q155wypnxivV55z0',
    appId: '1:341871686126:android:f22a7b02048b0473c81eff',
    messagingSenderId: '341871686126',
    projectId: 'jvictor-ee',
    storageBucket: 'jvictor-ee.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA6OAnDzzqvGMSSAaxBbAyBU3uVgdxUze8',
    appId: '1:341871686126:ios:b37bd9eea0d6c8cdc81eff',
    messagingSenderId: '341871686126',
    projectId: 'jvictor-ee',
    storageBucket: 'jvictor-ee.firebasestorage.app',
    iosBundleId: 'com.example.jvictor',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyA6OAnDzzqvGMSSAaxBbAyBU3uVgdxUze8',
    appId: '1:341871686126:ios:b37bd9eea0d6c8cdc81eff',
    messagingSenderId: '341871686126',
    projectId: 'jvictor-ee',
    storageBucket: 'jvictor-ee.firebasestorage.app',
    iosBundleId: 'com.example.jvictor',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyB6NPE94Wmg8j5WW2d6LmOHMJvOQ_MOwvQ',
    appId: '1:341871686126:web:3be510971b75b95cc81eff',
    messagingSenderId: '341871686126',
    projectId: 'jvictor-ee',
    authDomain: 'jvictor-ee.firebaseapp.com',
    storageBucket: 'jvictor-ee.firebasestorage.app',
    measurementId: 'G-85Q323TYHY',
  );
}
