import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/resep.dart';
import '../routes/rute.dart';
import '../services/wikibuku_service.dart';
import '../theme/tema.dart';
import '../widgets/daftar_resep_sliver.dart';
import '../widgets/kolom_cari.dart';
import '../widgets/tampilan_status.dart';

/// Resep publik dari REST API Wikibuku, ditampilkan dengan FutureBuilder.
class HalamanJelajah extends StatefulWidget {
  const HalamanJelajah({super.key});

  @override
  State<HalamanJelajah> createState() => _HalamanJelajahState();
}

class _HalamanJelajahState extends State<HalamanJelajah> {
  // Future dibuat sekali di sini, bukan di build(), agar mengetik di kolom
  // pencarian tidak memicu permintaan baru.
  late Future<List<Resep>> _permintaan = context
      .read<WikibukuService>()
      .ambilResep();
  String _kataKunci = '';

  void _muatUlang() {
    setState(() {
      _permintaan = context.read<WikibukuService>().ambilResep(paksa: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jelajah Wikibuku'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: _muatUlang,
          ),
        ],
      ),
      body: FutureBuilder<List<Resep>>(
        future: _permintaan,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Mengambil resep dari Wikibuku'),
                ],
              ),
            );
          }
          if (snapshot.hasError) {
            return TampilanStatus(
              ikon: Icons.cloud_off_outlined,
              judul: 'Resep belum bisa dimuat',
              pesan: '${snapshot.error}',
              labelAksi: 'Coba lagi',
              onAksi: _muatUlang,
            );
          }
          return _daftar(snapshot.data ?? const []);
        },
      ),
    );
  }

  Widget _daftar(List<Resep> semua) {
    final hasil = semua.where((r) => r.cocokDengan(_kataKunci)).toList();
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(jarakTepi, 16, jarakTepi, 16),
          sliver: SliverList.list(
            children: [
              KolomCari(
                petunjuk: 'Cari di ${semua.length} resep Wikibuku',
                onBerubah: (n) => setState(() => _kataKunci = n),
              ),
              const SizedBox(height: 10),
              Text(
                'Ditulis oleh kontributor Wikibuku. Simpan resep untuk '
                'mengubahnya sesuai selera.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        if (hasil.isEmpty)
          const SliverToBoxAdapter(
            child: TampilanStatus(
              ikon: Icons.search_off,
              judul: 'Tidak ada yang cocok',
              pesan: 'Coba nama masakan atau bahan lain.',
            ),
          )
        else
          DaftarResepSliver(
            daftar: hasil,
            onPilih: (resep) => Navigator.pushNamed(
              context,
              Rute.detailWikibuku,
              arguments: resep,
            ),
          ),
      ],
    );
  }
}
