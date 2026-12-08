import 'package:flutter/material.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan pengaturan tampilan di SharedPreferences.
class PengaturanService {
  PengaturanService(this._prefs);

  final SharedPreferences _prefs;

  static const _kunciTema = 'mode_tema';
  static const _kunciGrid = 'tampilan_grid';
  static const _kunciTeks = 'skala_teks';

  ThemeMode get modeTema =>
      ThemeMode.values.asNameMap()[_prefs.getString(_kunciTema)] ??
      ThemeMode.system;
  bool get tampilanGrid => _prefs.getBool(_kunciGrid) ?? true;
  double get skalaTeks => _prefs.getDouble(_kunciTeks) ?? 1.0;

  Future<void> simpanModeTema(ThemeMode nilai) =>
      _prefs.setString(_kunciTema, nilai.name);
  Future<void> simpanTampilanGrid(bool nilai) =>
      _prefs.setBool(_kunciGrid, nilai);
  Future<void> simpanSkalaTeks(double nilai) =>
      _prefs.setDouble(_kunciTeks, nilai);
}
