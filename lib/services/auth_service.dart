import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/profil_pengguna.dart';

/// Registrasi, login, logout, dan profil pengguna.
class AuthService {
  AuthService(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const _batasWaktu = Duration(seconds: 12);

  DocumentReference<Map<String, dynamic>> _dokumen(String uid) =>
      _firestore.collection('pengguna').doc(uid);

  /// Mengirim profil dasar saat pengguna masuk dan null saat keluar. Firebase
  /// mengingat sesi, jadi pengguna tetap masuk setelah aplikasi ditutup.
  Stream<ProfilPengguna?> get perubahanSesi => _auth.authStateChanges().map(
    (user) => user == null ? null : _profilDasar(user),
  );

  ProfilPengguna _profilDasar(User user) => ProfilPengguna(
    uid: user.uid,
    nama: user.displayName ?? user.email?.split('@').first ?? 'Pengguna',
    email: user.email ?? '',
  );

  Future<ProfilPengguna> registrasi({
    required String nama,
    required String email,
    required String sandi,
    required String asal,
  }) async {
    final hasil = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: sandi,
    );
    await hasil.user!.updateDisplayName(nama);
    return ProfilPengguna(
      uid: hasil.user!.uid,
      nama: nama,
      email: email,
      asal: asal,
    );
  }

  Future<void> login(String email, String sandi) =>
      _auth.signInWithEmailAndPassword(email: email, password: sandi);

  Future<void> logout() => _auth.signOut();

  Future<void> kirimResetSandi(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  /// Null bila dokumen profil belum ada.
  Future<ProfilPengguna?> ambilProfil(String uid) async {
    final dok = await _dokumen(uid)
        .get(const GetOptions(source: Source.server))
        .timeout(_batasWaktu);
    final data = dok.data();
    return data == null ? null : ProfilPengguna.fromJson(uid, data);
  }

  Future<void> simpanProfil(ProfilPengguna profil) async {
    await _dokumen(profil.uid).set(profil.toMap()).timeout(_batasWaktu);
    // Nama di akun dipakai sebagai cadangan saat Firestore tidak terjangkau.
    final user = _auth.currentUser;
    if (user != null && user.displayName != profil.nama) {
      await user.updateDisplayName(profil.nama);
    }
  }
}
