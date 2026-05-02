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
        throw UnsupportedError('iOS no configurado');
      default:
        throw UnsupportedError('Plataforma no soportada');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyADiNhuDe34IeWqw67ceH0DfLc5dbCkCCc',
    appId: '1:9209614990:android:4f7904e0f12190c90a6fdf',
    messagingSenderId: '9209614990',
    projectId: 'rame-app-a5785',
    storageBucket: 'rame-app-a5785.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyADiNhuDe34IeWqw67ceH0DfLc5dbCkCCc',
    appId: '1:9209614990:android:4f7904e0f12190c90a6fdf',
    messagingSenderId: '9209614990',
    projectId: 'rame-app-a5785',
    storageBucket: 'rame-app-a5785.firebasestorage.app',
  );
}