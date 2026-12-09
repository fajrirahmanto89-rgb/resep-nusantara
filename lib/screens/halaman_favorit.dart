import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/resep_provider.dart';
import '../widgets/daftar_resep_sliver.dart';
import '../widgets/tampilan_status.dart';

/// Isi tab Tersimpan.
class HalamanFavorit extends StatelessWidget {
  const HalamanFavorit({super.key});

  @override
  Widget build(BuildContext context) {
    final daftar = context.watch<ResepProvider>().favorit;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Resep favorit'),
      ),
      body: daftar.isEmpty
          ? const TampilanStatus(
              ikon: Icons.favorite_outline,
              judul: 'Belum ada resep favorit',
              pesan: 'Tekan ikon hati pada sebuah resep untuk menyimpannya.',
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
