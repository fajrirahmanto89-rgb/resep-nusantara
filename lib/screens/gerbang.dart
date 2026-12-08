import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/sesi_provider.dart';
import 'halaman_beranda.dart';
import 'halaman_login.dart';

/// Halaman pertama: menampilkan login atau beranda sesuai status sesi.
class Gerbang extends StatelessWidget {
  const Gerbang({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select<SesiProvider, StatusSesi>((s) => s.status);
    return switch (status) {
      StatusSesi.memuat => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      StatusSesi.keluar => const HalamanLogin(),
      StatusSesi.masuk => const HalamanBeranda(),
    };
  }
}
