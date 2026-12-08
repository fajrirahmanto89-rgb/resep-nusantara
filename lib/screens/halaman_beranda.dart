import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kategori.dart';
import '../models/resep.dart';
import '../providers/resep_provider.dart';
import '../providers/sesi_provider.dart';
import '../routes/rute.dart';
import '../theme/tema.dart';
import '../utils/format.dart';
import '../widgets/daftar_resep_sliver.dart';
import '../widgets/gambar_resep.dart';
import '../widgets/kerangka_detail.dart' show JudulBagian;
import '../widgets/kolom_cari.dart';
import '../widgets/laci_navigasi.dart';
import '../widgets/pita_sinkron.dart';
import '../widgets/tampilan_status.dart';

class HalamanBeranda extends StatefulWidget {
  const HalamanBeranda({super.key});

  @override
  State<HalamanBeranda> createState() => _HalamanBerandaState();
}

class _HalamanBerandaState extends State<HalamanBeranda> {
  String _kataKunci = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResepProvider>();
    final nama = context.select<SesiProvider, String>(
      (s) => s.profil?.nama ?? '',
    );
    final mencari = _kataKunci.trim().isNotEmpty;
    final hasil = provider.semua
        .where((r) => r.cocokDengan(_kataKunci))
        .toList();
    final pilihan = provider.pilihanHariIni(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resep Nusantara'),
        actions: [
          IconButton(
            tooltip: 'Favorit',
            icon: const Icon(Icons.favorite_outline),
            onPressed: () => Navigator.pushNamed(context, Rute.favorit),
          ),
        ],
      ),
      drawer: const LaciNavigasi(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => bukaFormResep(context),
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Tulis resep'),
      ),
      body: provider.sedangMemuat
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: provider.sinkronkan,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      jarakTepi,
                      4,
                      jarakTepi,
                      16,
                    ),
                    sliver: SliverList.list(
                      children: [
                        Text(
                          '${salamWaktu(DateTime.now())}, $nama',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 12),
                        KolomCari(
                          petunjuk: 'Cari nama, daerah, atau bahan',
                          onBerubah: (n) => setState(() => _kataKunci = n),
                        ),
                      ],
                    ),
                  ),
                  const SliverToBoxAdapter(child: PitaSinkron()),
                  if (!mencari) ...[
                    if (pilihan != null)
                      SliverToBoxAdapter(child: _KartuPilihan(resep: pilihan)),
                    const SliverToBoxAdapter(child: _BarisKategori()),
                  ],
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      jarakTepi,
                      8,
                      jarakTepi,
                      12,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: JudulBagian(
                        mencari
                            ? '${hasil.length} resep ditemukan'
                            : 'Semua resep',
                      ),
                    ),
                  ),
                  if (hasil.isEmpty)
                    SliverToBoxAdapter(
                      child: TampilanStatus(
                        ikon: Icons.search_off,
                        judul: 'Belum ada resep "$_kataKunci"',
                        pesan: 'Coba kata lain, atau cari di koleksi Wikibuku.',
                        labelAksi: 'Jelajah Wikibuku',
                        onAksi: () =>
                            Navigator.pushNamed(context, Rute.jelajah),
                      ),
                    )
                  else
                    DaftarResepSliver(daftar: hasil),
                ],
              ),
            ),
    );
  }
}

/// Foto besar resep pilihan hari ini dengan judul di atasnya.
class _KartuPilihan extends StatelessWidget {
  const _KartuPilihan({required this.resep});

  final Resep resep;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: jarakTepi),
      child: Card(
        child: InkWell(
          onTap: () =>
              Navigator.pushNamed(context, Rute.detail, arguments: resep.id),
          child: SizedBox(
            height: 190,
            child: Stack(
              fit: StackFit.expand,
              children: [
                GambarResep(resep: resep),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.15, 0.85],
                      colors: [Color(0x00000000), Color(0xE6000000)],
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pilihan hari ini',
                        style: teks.labelLarge?.copyWith(color: warnaKunyit),
                      ),
                      Text(
                        resep.judul,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: teks.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${resep.daerah}, ${formatDurasi(resep.waktuMenit)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: teks.bodySmall?.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BarisKategori extends StatelessWidget {
  const _BarisKategori();

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(jarakTepi, 16, jarakTepi, 12),
      child: Row(
        spacing: 8,
        children: [
          for (final kategori in daftarKategori)
            ActionChip(
              avatar: Icon(kategori.ikon, color: kategori.warna),
              label: Text(kategori.nama),
              backgroundColor: skema.surfaceContainerLow,
              side: BorderSide(color: skema.outlineVariant),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              onPressed: () => Navigator.pushNamed(
                context,
                Rute.kategori,
                arguments: kategori.nama,
              ),
            ),
        ],
      ),
    );
  }
}
