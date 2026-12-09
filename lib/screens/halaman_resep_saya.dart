import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/resep_provider.dart';
import '../routes/rute.dart';
import '../widgets/daftar_resep_sliver.dart';
import '../widgets/pita_sinkron.dart';
import '../widgets/tampilan_status.dart';

/// Resep milik pengguna: yang ditulis sendiri dan yang disimpan dari Wikibuku.
class HalamanResepSaya extends StatelessWidget {
  const HalamanResepSaya({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResepProvider>();
    final daftar = provider.milikSaya;

    return Scaffold(
      appBar: AppBar(title: const Text('Resep saya')),
      floatingActionButton: daftar.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => bukaFormResep(context),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Tulis resep'),
            ),
      body: daftar.isEmpty
          ? TampilanStatus(
              ikon: Icons.menu_book_outlined,
              judul: 'Belum ada resep Anda',
              pesan:
                  'Tulis resep keluarga Anda, atau simpan resep dari halaman '
                  'Jelajah Wikibuku.',
              labelAksi: 'Tulis resep pertama',
              onAksi: () => bukaFormResep(context),
            )
          : RefreshIndicator(
              onRefresh: provider.sinkronkan,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  const SliverToBoxAdapter(child: PitaSinkron()),
                  DaftarResepSliver(daftar: daftar),
                ],
              ),
            ),
    );
  }
}
