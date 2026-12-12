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
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        return linux;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCWL4j_AiYbJZpFru0ovG-LZDFsM0NYOUs',
    appId: '1:321718670144:web:f85b35859d165c6f79e0a5',
    messagingSenderId: '321718670144',
    projectId: 'online-donation-system-83a8c',
    authDomain: 'online-donation-system-83a8c.firebaseapp.com',
    storageBucket: 'online-donation-system-83a8c.firebasestorage.app',
    measurementId: 'G-ZP25C7KJE8',
  );

  static const FirebaseOptions android = FirebaseOptions(
    // TODO: Replace with the Android-restricted API key from the Firebase
    // console (Project settings > General > Your apps > Android app).
    apiKey: 'AIzaSyCWL4j_AiYbJZpFru0ovG-LZDFsM0NYOUs',
    appId: '1:321718670144:android:c12b5f43fc7fb7d879e0a5',
    messagingSenderId: '321718670144',
    projectId: 'online-donation-system-83a8c',
    storageBucket: 'online-donation-system-83a8c.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_WITH_IOS_API_KEY',
    appId: 'REPLACE_WITH_IOS_APP_ID',
    messagingSenderId: '321718670144',
    projectId: 'online-donation-system-83a8c',
    storageBucket: 'online-donation-system-83a8c.firebasestorage.app',
    iosBundleId: 'com.example.onlineDonationSystem',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'REPLACE_WITH_MACOS_API_KEY',
    appId: 'REPLACE_WITH_MACOS_APP_ID',
    messagingSenderId: '321718670144',
    projectId: 'online-donation-system-83a8c',
    storageBucket: 'online-donation-system-83a8c.firebasestorage.app',
    iosBundleId: 'com.example.onlineDonationSystem',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'REPLACE_WITH_WINDOWS_API_KEY',
    appId: 'REPLACE_WITH_WINDOWS_APP_ID',
    messagingSenderId: '321718670144',
    projectId: 'online-donation-system-83a8c',
    storageBucket: 'online-donation-system-83a8c.firebasestorage.app',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'REPLACE_WITH_LINUX_API_KEY',
    appId: 'REPLACE_WITH_LINUX_APP_ID',
    messagingSenderId: '321718670144',
    projectId: 'online-donation-system-83a8c',
    storageBucket: 'online-donation-system-83a8c.firebasestorage.app',
  );
}
