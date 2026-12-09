import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/item_belanja.dart';
import '../services/belanja_service.dart';

/// Daftar belanja yang diisi dari halaman detail dan tab Belanja.
class BelanjaProvider extends ChangeNotifier {
  BelanjaProvider(this._service);

  final BelanjaService _service;

  String? _uid;
  List<ItemBelanja> _daftar = [];
  bool _dibuang = false;

  List<ItemBelanja> get daftar => List.unmodifiable(_daftar);
  int get jumlahBelum => _daftar.where((i) => !i.selesai).length;

  /// Isi daftar dikelompokkan menurut resep asalnya.
  Map<String, List<ItemBelanja>> get perAsal {
    final hasil = <String, List<ItemBelanja>>{};
    for (final item in _daftar) {
      hasil.putIfAbsent(item.asal, () => []).add(item);
    }
    return hasil;
  }

  void gantiPengguna(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _daftar = [];
    if (uid != null) unawaited(_muat());
  }

  Future<void> tambah(String nama) =>
      _ubah((uid) => _service.tambah(uid, nama.trim()));

  Future<void> tambahDariResep(String judul, List<String> bahan) =>
      _ubah((uid) => _service.gantiDariResep(uid, judul, bahan));

  Future<void> tandai(ItemBelanja item, {required bool selesai}) =>
      _ubah((_) => _service.tandai(item.id, selesai: selesai));

  Future<void> hapus(ItemBelanja item) => _ubah((_) => _service.hapus(item.id));

  Future<void> hapusSelesai() => _ubah(_service.hapusSelesai);

  Future<void> _ubah(Future<void> Function(String uid) tulis) async {
    final uid = _uid;
    if (uid == null) return;
    await tulis(uid);
    await _muat();
  }

  Future<void> _muat() async {
    final uid = _uid;
    if (uid == null) return;
    final daftar = await _service.ambil(uid);
    if (uid != _uid || _dibuang) return;
    _daftar = daftar;
    notifyListeners();
  }

  @override
  void dispose() {
    _dibuang = true;
    super.dispose();
  }
}
