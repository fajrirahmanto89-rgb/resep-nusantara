import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/resep.dart';
import '../models/simpanan.dart';

/// Baca-tulis resep dan simpanan di Cloud Firestore.
///
/// Struktur: `pengguna/{uid}/resep/{resepId}` dan
/// `pengguna/{uid}/simpanan/{resepId}`.
class ResepCloudService {
  ResepCloudService(this._firestore);

  final FirebaseFirestore _firestore;

  // Tanpa batas waktu, operasi Firestore menunggu selamanya saat luring.
  static const _batasWaktu = Duration(seconds: 12);

  CollectionReference<Map<String, dynamic>> _koleksi(String uid, String nama) =>
      _firestore.collection('pengguna').doc(uid).collection(nama);

  Future<List<Resep>> ambilResep(String uid) async {
    final hasil = await _koleksi(
      uid,
      'resep',
    ).get(const GetOptions(source: Source.server)).timeout(_batasWaktu);
    return [
      for (final dok in hasil.docs)
        Resep.fromJson({...dok.data(), 'id': dok.id}),
    ];
  }

  Future<void> simpanResep(String uid, Resep resep) => _koleksi(
    uid,
    'resep',
  ).doc(resep.id).set(resep.toMap()).timeout(_batasWaktu);

  Future<void> hapusResep(String uid, String id) =>
      _koleksi(uid, 'resep').doc(id).delete().timeout(_batasWaktu);

  Future<List<Simpanan>> ambilSimpanan(String uid) async {
    final hasil = await _koleksi(
      uid,
      'simpanan',
    ).get(const GetOptions(source: Source.server)).timeout(_batasWaktu);
    return [
      for (final dok in hasil.docs)
        Simpanan.fromJson({...dok.data(), 'resepId': dok.id}),
    ];
  }

  Future<void> simpanSimpanan(String uid, Simpanan simpanan) {
    final dok = _koleksi(uid, 'simpanan').doc(simpanan.resepId);
    final aksi = simpanan.kosong ? dok.delete() : dok.set(simpanan.toMap());
    return aksi.timeout(_batasWaktu);
  }
}
