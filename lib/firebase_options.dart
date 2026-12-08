import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;

/// Konfigurasi klien Firebase untuk project `resep-nusantara-tin6145`.
///
/// Nilai di sini adalah pengenal aplikasi, bukan kata sandi: yang melindungi
/// data adalah Firebase Authentication dan aturan di `firestore.rules`.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android) return android;
    throw UnsupportedError('Aplikasi ini hanya dikonfigurasi untuk Android.');
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD0RNtw1FLTtkjpduED0XlZQVhbes-ROtA',
    appId: '1:412447100354:android:ac0fd0fddeeb61dd2e1a5b',
    messagingSenderId: '412447100354',
    projectId: 'resep-nusantara-tin6145',
    storageBucket: 'resep-nusantara-tin6145.firebasestorage.app',
  );
}
