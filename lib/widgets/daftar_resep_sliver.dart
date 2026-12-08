import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/resep.dart';
import '../providers/pengaturan_provider.dart';
import '../providers/resep_provider.dart';
import '../routes/rute.dart';
import '../theme/tema.dart';
import 'kartu_resep.dart';

/// Daftar resep berbentuk grid atau baris, sesuai Pengaturan. Dipakai di
/// beranda, kategori, Resep Saya, Favorit, dan Jelajah.
class DaftarResepSliver extends StatelessWidget {
  const DaftarResepSliver({super.key, required this.daftar, this.onPilih});

  final List<Resep> daftar;

  /// Bila null, resep dibuka di halaman detail biasa.
  final ValueChanged<Resep>? onPilih;

  @override
  Widget build(BuildContext context) {
    final grid = context.select<PengaturanProvider, bool>(
      (p) => p.tampilanGrid,
    );
    final resepProvider = context.watch<ResepProvider>();

    void buka(Resep resep) => onPilih != null
        ? onPilih!(resep)
        : Navigator.pushNamed(context, Rute.detail, arguments: resep.id);

    // Ruang di bawah supaya kartu terakhir tidak tertutup tombol mengambang
    // atau bilah navigasi ponsel.
    final tepi = EdgeInsets.fromLTRB(
      jarakTepi,
      0,
      jarakTepi,
      96 + MediaQuery.paddingOf(context).bottom,
    );

    if (!grid) {
      return SliverPadding(
        padding: tepi,
        sliver: SliverList.separated(
          itemCount: daftar.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) => BarisResep(
            resep: daftar[i],
            favorit: resepProvider.adalahFavorit(daftar[i].id),
            onTap: () => buka(daftar[i]),
          ),
        ),
      );
    }

    // Jumlah kolom mengikuti lebar layar; tinggi kartu mengikuti ukuran huruf
    // ponsel supaya teks tidak terpotong.
    final tinggiTeks = MediaQuery.textScalerOf(context).scale(44) + 28;
    return SliverPadding(
      padding: tepi,
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 240,
          mainAxisExtent: 124 + tinggiTeks,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: daftar.length,
        itemBuilder: (_, i) => KartuResep(
          resep: daftar[i],
          favorit: resepProvider.adalahFavorit(daftar[i].id),
          onTap: () => buka(daftar[i]),
        ),
      ),
    );
  }
}
