import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/navigasi_provider.dart';
import '../widgets/bilah_navigasi.dart';
import '../widgets/laci_navigasi.dart';
import 'halaman_belanja.dart';
import 'halaman_beranda.dart';
import 'halaman_cari_bahan.dart';
import 'halaman_favorit.dart';

/// Kerangka setelah login: empat tab dan menu samping. IndexedStack menjaga
/// isi setiap tab, misalnya bahan yang sudah dipilih, saat berpindah tab.
class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final navigasi = context.watch<NavigasiProvider>();
    final diJelajah = navigasi.tab == TabUtama.jelajah;

    // Tombol kembali dari tab lain menuju tab pertama, bukan keluar aplikasi.
    return PopScope(
      canPop: diJelajah,
      onPopInvokedWithResult: (sudahKeluar, _) {
        if (!sudahKeluar) navigasi.pilih(TabUtama.jelajah);
      },
      child: Scaffold(
        key: _scaffoldKey,
        endDrawer: const LaciNavigasi(),
        endDrawerEnableOpenDragGesture: diJelajah,
        bottomNavigationBar: const BilahNavigasi(),
        body: IndexedStack(
          index: navigasi.tab.index,
          children: [
            HalamanBeranda(
              onBukaMenu: () => _scaffoldKey.currentState!.openEndDrawer(),
            ),
            const HalamanCariBahan(),
            const HalamanFavorit(),
            const HalamanBelanja(),
          ],
        ),
      ),
    );
  }
}
