// Generated for Firebase project: shortify-url-shortener
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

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
        return ios;
      case TargetPlatform.windows:
        return web;
      case TargetPlatform.linux:
        return web;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCK7uvVwGAIEUyupqUsHka2VwzBCfkOS00',
    appId: '1:819844806577:web:8c027d540e21da3f67ef90',
    messagingSenderId: '819844806577',
    projectId: 'shortify-url-shortener',
    authDomain: 'shortify-url-shortener.firebaseapp.com',
    storageBucket: 'shortify-url-shortener.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCAFRVqOeEH-Omeq39dqvcdOconExIUoUY',
    appId: '1:819844806577:android:d9d3d03f9b52d07a67ef90',
    messagingSenderId: '819844806577',
    projectId: 'shortify-url-shortener',
    storageBucket: 'shortify-url-shortener.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCNQTXD-9fW08t7ZnXUZmUqyWsMju9Bnzc',
    appId: '1:819844806577:ios:6246e99b844c4c2567ef90',
    messagingSenderId: '819844806577',
    projectId: 'shortify-url-shortener',
    storageBucket: 'shortify-url-shortener.firebasestorage.app',
    iosBundleId: 'com.example.urlShortener',
  );
}
