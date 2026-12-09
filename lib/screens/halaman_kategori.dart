import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/resep.dart';
import '../models/wilayah.dart';
import '../providers/resep_provider.dart';
import '../widgets/daftar_resep_sliver.dart';
import '../widgets/tampilan_status.dart';

/// Daftar resep dalam satu kategori atau satu wilayah. Namanya dikirim dari
/// beranda.
class HalamanKategori extends StatelessWidget {
  HalamanKategori.kategori(this.judul, {super.key})
    : _termasuk = ((r) => r.kategori == judul);

  HalamanKategori.wilayah(this.judul, {super.key})
    : _termasuk = ((r) => wilayahDari(r.daerah) == judul);

  final String judul;
  final bool Function(Resep) _termasuk;

  @override
  Widget build(BuildContext context) {
    final daftar = context
        .watch<ResepProvider>()
        .semua
        .where(_termasuk)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      body: daftar.isEmpty
          ? const TampilanStatus(
              ikon: Icons.no_meals_outlined,
              judul: 'Belum ada resep di sini',
              pesan: 'Tulis resep baru dari beranda untuk mengisinya.',
            )
          : CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                DaftarResepSliver(daftar: daftar),
              ],
            ),
    );
  }
}
