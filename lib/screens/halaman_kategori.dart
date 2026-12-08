import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/resep_provider.dart';
import '../widgets/daftar_resep_sliver.dart';
import '../widgets/tampilan_status.dart';

/// Daftar resep dalam satu kategori. Nama kategori dikirim dari beranda.
class HalamanKategori extends StatelessWidget {
  const HalamanKategori({super.key, required this.namaKategori});

  final String namaKategori;

  @override
  Widget build(BuildContext context) {
    final daftar = context
        .watch<ResepProvider>()
        .semua
        .where((r) => r.kategori == namaKategori)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(namaKategori)),
      body: daftar.isEmpty
          ? const TampilanStatus(
              ikon: Icons.no_meals_outlined,
              judul: 'Kategori ini masih kosong',
              pesan: 'Tulis resep baru dari beranda untuk mengisinya.',
            )
          : CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
                DaftarResepSliver(daftar: daftar),
              ],
            ),
    );
  }
}
