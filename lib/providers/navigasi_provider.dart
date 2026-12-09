import 'package:flutter/foundation.dart';

enum TabUtama { jelajah, cariBahan, tersimpan, belanja }

/// Tab yang sedang terbuka. Disimpan di provider karena bilah navigasi juga
/// tampil di halaman detail.
class NavigasiProvider extends ChangeNotifier {
  TabUtama _tab = TabUtama.jelajah;
  String? _uid;

  TabUtama get tab => _tab;

  void pilih(TabUtama tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
  }

  void gantiPengguna(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _tab = TabUtama.jelajah;
  }
}
