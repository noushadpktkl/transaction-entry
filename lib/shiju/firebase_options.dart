// File generated manually for rashik-charity-app
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyAdPVGBolTgsjtS7JqnaeR42oDE9OpXwXc",
    authDomain: "rashik-charity-app.firebaseapp.com",
    projectId: "rashik-charity-app",
    storageBucket: "rashik-charity-app.firebasestorage.app",
    messagingSenderId: "427065238993",
    appId: "1:427065238993:web:44da6d3d5a8ff22a1b6cf0",
    measurementId: "G-BEP9K9R363",
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyAdPVGBolTgsjtS7JqnaeR42oDE9OpXwXc",
    appId: "1:427065238993:android:44da6d3d5a8ff22a1b6cf0",
    messagingSenderId: "427065238993",
    projectId: "rashik-charity-app",
    storageBucket: "rashik-charity-app.firebasestorage.app",
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzaSyAdPVGBolTgsjtS7JqnaeR42oDE9OpXwXc",
    appId: "1:427065238993:ios:44da6d3d5a8ff22a1b6cf0",
    messagingSenderId: "427065238993",
    projectId: "rashik-charity-app",
    storageBucket: "rashik-charity-app.firebasestorage.app",
    iosBundleId:
        "com.spine.rashikCharityApp", // update this to match your Xcode bundle id
  );
}
