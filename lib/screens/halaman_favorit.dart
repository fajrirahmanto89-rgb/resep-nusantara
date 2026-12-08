import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/resep_provider.dart';
import '../widgets/daftar_resep_sliver.dart';
import '../widgets/tampilan_status.dart';

class HalamanFavorit extends StatelessWidget {
  const HalamanFavorit({super.key});

  @override
  Widget build(BuildContext context) {
    final daftar = context.watch<ResepProvider>().favorit;

    return Scaffold(
      appBar: AppBar(title: const Text('Favorit')),
      body: daftar.isEmpty
          ? const TampilanStatus(
              ikon: Icons.favorite_outline,
              judul: 'Belum ada resep favorit',
              pesan: 'Buka sebuah resep lalu tekan ikon hati di kanan atas.',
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
