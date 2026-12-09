import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/resep.dart';
import '../models/simpanan.dart';
import '../services/resep_bawaan_service.dart';
import '../services/resep_repository.dart';

enum StatusSinkron { diam, berjalan, gagal }

/// Sumber data resep untuk semua halaman: daftar, favorit, dan catatan.
class ResepProvider extends ChangeNotifier {
  ResepProvider(this._repository, this._bawaanService);

  final ResepRepository _repository;
  final ResepBawaanService _bawaanService;

  String? _uid;
  List<Resep> _bawaan = [];
  List<Resep> _milikSaya = [];
  Map<String, Simpanan> _simpanan = {};
  bool _sedangMemuat = true;
  StatusSinkron _statusSinkron = StatusSinkron.diam;

  Future<void>? _prosesSinkron;
  bool _perluSinkron = false;
  bool _dibuang = false;

  bool get sedangMemuat => _sedangMemuat;
  StatusSinkron get statusSinkron => _statusSinkron;
  List<Resep> get milikSaya => List.unmodifiable(_milikSaya);
  List<Resep> get semua => [..._milikSaya, ..._bawaan];
  List<Resep> get favorit => [
    for (final r in semua)
      if (adalahFavorit(r.id)) r,
  ];
  int get jumlahCatatan =>
      semua.where((r) => catatanUntuk(r.id).isNotEmpty).length;

  bool adalahFavorit(String id) => _simpanan[id]?.favorit ?? false;
  String catatanUntuk(String id) => _simpanan[id]?.catatan ?? '';

  Resep? cariId(String id) {
    for (final resep in semua) {
      if (resep.id == id) return resep;
    }
    return null;
  }

  /// Enam resep di beranda yang berganti setiap hari.
  List<Resep> pilihanHariIni(DateTime tanggal) {
    final hari = DateTime.utc(
      tanggal.year,
      tanggal.month,
      tanggal.day,
    ).difference(DateTime.utc(2024)).inDays;
    // Melompat 7 supaya kategorinya beragam; 7 tidak membagi 36 resep bawaan,
    // jadi tidak ada resep yang terpilih dua kali.
    return [
      for (var i = 0; i < min(6, _bawaan.length); i++)
        _bawaan[(hari + i * 7) % _bawaan.length],
    ];
  }

  /// Dipanggil setiap kali sesi berubah (lihat ChangeNotifierProxyProvider di
  /// app.dart). Data pengguna sebelumnya langsung dikosongkan.
  void gantiPengguna(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _milikSaya = [];
    _simpanan = {};
    _statusSinkron = StatusSinkron.diam;
    _sedangMemuat = true;
    if (uid != null) unawaited(_mulai());
  }

  Future<void> _mulai() async {
    // Cache lokal tampil dulu, baru disusul data terbaru dari cloud.
    if (_bawaan.isEmpty) _bawaan = await _bawaanService.muat();
    await _muatLokal();
    await sinkronkan();
  }

  Future<void> _muatLokal() async {
    final uid = _uid;
    if (uid == null) return;
    final resep = await _repository.ambilResep(uid);
    final simpanan = await _repository.ambilSimpanan(uid);
    if (uid != _uid) return; // pengguna sudah berganti selama menunggu
    _milikSaya = resep;
    _simpanan = simpanan;
    _sedangMemuat = false;
    _beriTahu();
  }

  Future<void> simpanResep(Resep resep) =>
      _ubah((uid) => _repository.simpanResep(uid, resep));

  Future<void> hapusResep(String id) =>
      _ubah((uid) => _repository.hapusResep(uid, id));

  Future<void> balikFavorit(String id) {
    final baru = _simpananUntuk(id).salin(favorit: !adalahFavorit(id));
    return _ubah((uid) => _repository.simpanSimpanan(uid, baru));
  }

  Future<void> simpanCatatan(String id, String catatan) {
    final baru = _simpananUntuk(id).salin(catatan: catatan.trim());
    return _ubah((uid) => _repository.simpanSimpanan(uid, baru));
  }

  Simpanan _simpananUntuk(String id) =>
      _simpanan[id] ?? Simpanan(resepId: id, diperbarui: DateTime.now());

  /// Pola yang sama untuk semua perubahan: tulis ke SQLite, perbarui layar,
  /// lalu kirim ke Firestore di latar belakang.
  Future<void> _ubah(Future<void> Function(String uid) tulisLokal) async {
    final uid = _uid;
    if (uid == null) return;
    await tulisLokal(uid);
    await _muatLokal();
    unawaited(sinkronkan());
  }

  /// Hanya satu sinkronisasi yang berjalan. Permintaan yang datang di
  /// tengahnya membuat proses diulang sekali lagi setelah selesai.
  Future<void> sinkronkan() {
    _perluSinkron = true;
    return _prosesSinkron ??= _jalankanSinkron().whenComplete(
      () => _prosesSinkron = null,
    );
  }

  Future<void> _jalankanSinkron() async {
    while (_perluSinkron) {
      _perluSinkron = false;
      final uid = _uid;
      if (uid == null) return;

      _statusSinkron = StatusSinkron.berjalan;
      _beriTahu();
      var hasil = StatusSinkron.diam;
      try {
        await _repository.sinkronkan(uid);
      } catch (galat) {
        debugPrint('Sinkronisasi gagal: $galat');
        hasil = StatusSinkron.gagal;
      }
      if (uid != _uid) continue;
      _statusSinkron = hasil;
      await _muatLokal();
    }
  }

  void _beriTahu() {
    if (!_dibuang) notifyListeners();
  }

  @override
  void dispose() {
    _dibuang = true;
    super.dispose();
  }
}
