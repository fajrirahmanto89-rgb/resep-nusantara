import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:resep_nusantara/models/profil_pengguna.dart';
import 'package:resep_nusantara/models/resep.dart';
import 'package:resep_nusantara/models/simpanan.dart';
import 'package:resep_nusantara/services/auth_service.dart';
import 'package:resep_nusantara/services/resep_cloud_service.dart';

/// Firestore tiruan di memori. Isi [luring] dengan true untuk meniru putusnya
/// internet.
class CloudTiruan implements ResepCloudService {
  final Map<String, Resep> resep = {};
  final Map<String, Simpanan> simpanan = {};
  bool luring = false;

  void _periksa() {
    if (luring) throw TimeoutException('luring');
  }

  @override
  Future<List<Resep>> ambilResep(String uid) async {
    _periksa();
    return resep.values.toList();
  }

  @override
  Future<List<Simpanan>> ambilSimpanan(String uid) async {
    _periksa();
    return simpanan.values.toList();
  }

  @override
  Future<void> simpanResep(String uid, Resep r) async {
    _periksa();
    resep[r.id] = r;
  }

  @override
  Future<void> hapusResep(String uid, String id) async {
    _periksa();
    resep.remove(id);
  }

  @override
  Future<void> simpanSimpanan(String uid, Simpanan s) async {
    _periksa();
    s.kosong ? simpanan.remove(s.resepId) : simpanan[s.resepId] = s;
  }
}

class AuthTiruan implements AuthService {
  AuthTiruan({this.awal});

  final ProfilPengguna? awal;
  final _sesi = StreamController<ProfilPengguna?>();

  static const penguji = ProfilPengguna(
    uid: 'u1',
    nama: 'Penguji Dengan Nama Yang Cukup Panjang',
    email: 'penguji@contoh.test',
    asal: 'Yogyakarta',
  );

  @override
  Stream<ProfilPengguna?> get perubahanSesi async* {
    yield awal;
    yield* _sesi.stream;
  }

  @override
  Future<void> login(String email, String sandi) async => _sesi.add(penguji);

  @override
  Future<void> logout() async => _sesi.add(null);

  @override
  Future<ProfilPengguna?> ambilProfil(String uid) async => penguji;

  @override
  Future<void> simpanProfil(ProfilPengguna profil) async {}

  @override
  Future<void> kirimResetSandi(String email) async {}

  @override
  Future<ProfilPengguna> registrasi({
    required String nama,
    required String email,
    required String sandi,
    required String asal,
  }) async {
    _sesi.add(penguji);
    return penguji;
  }
}

Resep contohResep(String id, {String judul = 'Sayur Lodeh', int waktu = 1}) =>
    Resep(
      id: id,
      judul: judul,
      kategori: 'Sayuran',
      waktuMenit: 30,
      porsi: 4,
      bahan: const ['Bumbu halus:', '3 siung bawang putih', '1 buah labu siam'],
      langkah: const ['Didihkan santan.', 'Masukkan sayuran.'],
      diperbarui: DateTime.fromMillisecondsSinceEpoch(waktu),
    );

/// Satu halaman Wikibuku dalam bentuk JSON seperti jawaban API yang asli.
Map<String, dynamic> halamanWiki(int id, String judul, String wikitext) => {
  'pageid': id,
  'title': 'Resep:$judul',
  'revisions': [
    {
      'slots': {
        'main': {'content': wikitext},
      },
    },
  ],
};

http.Client clientTiruan(Future<http.Response> Function(http.Request) aksi) =>
    MockClient(aksi);
