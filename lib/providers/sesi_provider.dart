import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/profil_pengguna.dart';
import '../services/auth_service.dart';

enum StatusSesi { memuat, masuk, keluar }

/// Menyimpan siapa yang sedang masuk dan profilnya.
class SesiProvider extends ChangeNotifier {
  SesiProvider(this._auth) {
    _langganan = _auth.perubahanSesi.listen(_saatSesiBerubah);
  }

  final AuthService _auth;
  late final StreamSubscription<ProfilPengguna?> _langganan;

  StatusSesi _status = StatusSesi.memuat;
  ProfilPengguna? _profil;
  bool _sedangMendaftar = false;

  StatusSesi get status => _status;
  ProfilPengguna? get profil => _profil;
  String? get uid => _profil?.uid;

  void _saatSesiBerubah(ProfilPengguna? dasar) {
    _profil = dasar;
    _status = dasar == null ? StatusSesi.keluar : StatusSesi.masuk;
    notifyListeners();
    // Saat mendaftar, dokumen profil baru ditulis oleh daftar() di bawah.
    if (dasar != null && !_sedangMendaftar) unawaited(_lengkapiProfil(dasar));
  }

  /// Mengganti profil dasar dengan profil lengkap dari Firestore. Bila
  /// dokumennya belum ada (misalnya koneksi putus saat mendaftar), dibuatkan.
  Future<void> _lengkapiProfil(ProfilPengguna dasar) async {
    try {
      final lengkap = await _auth.ambilProfil(dasar.uid);
      if (lengkap == null) {
        await _auth.simpanProfil(dasar);
      } else if (uid == dasar.uid) {
        _profil = lengkap;
        notifyListeners();
      }
    } catch (galat) {
      // Luring: profil dasar dari akun sudah cukup untuk ditampilkan.
      debugPrint('Profil belum dapat dimuat: $galat');
    }
  }

  Future<void> masuk(String email, String sandi) => _auth.login(email, sandi);

  Future<void> daftar({
    required String nama,
    required String email,
    required String sandi,
    required String asal,
  }) async {
    _sedangMendaftar = true;
    try {
      final baru = await _auth.registrasi(
        nama: nama,
        email: email,
        sandi: sandi,
        asal: asal,
      );
      _profil = baru;
      notifyListeners();
      await _auth.simpanProfil(baru);
    } finally {
      _sedangMendaftar = false;
    }
  }

  Future<void> keluar() => _auth.logout();

  Future<void> kirimResetSandi(String email) => _auth.kirimResetSandi(email);

  Future<void> ubahProfil({
    required String nama,
    required String asal,
    required DateTime? tanggalLahir,
  }) async {
    final baru = _profil!.ubah(
      nama: nama,
      asal: asal,
      tanggalLahir: tanggalLahir,
    );
    await _auth.simpanProfil(baru);
    _profil = baru;
    notifyListeners();
  }

  @override
  void dispose() {
    _langganan.cancel();
    super.dispose();
  }
}
