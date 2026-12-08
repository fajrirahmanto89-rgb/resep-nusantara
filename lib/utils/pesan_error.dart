import 'dart:async';

import 'package:firebase_core/firebase_core.dart' show FirebaseException;

/// Menerjemahkan galat Firebase menjadi kalimat yang bisa ditindaklanjuti.
String pesanError(Object galat) {
  if (galat is TimeoutException) {
    return 'Server terlalu lama merespons. Periksa koneksi internet.';
  }
  if (galat is! FirebaseException) return 'Terjadi kesalahan. Coba lagi.';
  return switch (galat.code) {
    'email-already-in-use' => 'Email ini sudah terdaftar. Silakan masuk.',
    'invalid-email' => 'Format email belum benar.',
    'weak-password' => 'Kata sandi terlalu lemah.',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'Email atau kata sandi salah.',
    'user-disabled' => 'Akun ini dinonaktifkan.',
    'too-many-requests' =>
      'Terlalu banyak percobaan. Tunggu beberapa menit lalu coba lagi.',
    'network-request-failed' || 'unavailable' => 'Tidak ada koneksi internet.',
    'permission-denied' => 'Akses ditolak. Coba keluar lalu masuk lagi.',
    _ => 'Permintaan gagal (${galat.code}).',
  };
}
