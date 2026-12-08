import 'package:flutter/material.dart';

import '../services/pengaturan_service.dart';

/// Pengaturan tampilan yang dipakai di seluruh aplikasi.
class PengaturanProvider extends ChangeNotifier {
  PengaturanProvider(this._service)
    : _modeTema = _service.modeTema,
      _tampilanGrid = _service.tampilanGrid,
      _skalaTeks = _service.skalaTeks;

  final PengaturanService _service;

  ThemeMode _modeTema;
  bool _tampilanGrid;
  double _skalaTeks;

  ThemeMode get modeTema => _modeTema;
  bool get tampilanGrid => _tampilanGrid;

  /// Pengali ukuran huruf bahan dan langkah, agar terbaca sambil memasak.
  double get skalaTeks => _skalaTeks;

  Future<void> ubahModeTema(ThemeMode nilai) {
    _modeTema = nilai;
    notifyListeners();
    return _service.simpanModeTema(nilai);
  }

  Future<void> ubahTampilanGrid(bool nilai) {
    _tampilanGrid = nilai;
    notifyListeners();
    return _service.simpanTampilanGrid(nilai);
  }

  Future<void> ubahSkalaTeks(double nilai) {
    _skalaTeks = nilai;
    notifyListeners();
    return _service.simpanSkalaTeks(nilai);
  }
}
