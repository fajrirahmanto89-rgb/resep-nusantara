import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kategori.dart';
import '../models/resep.dart';
import '../models/wilayah.dart';
import '../providers/resep_provider.dart';
import '../providers/sesi_provider.dart';
import '../routes/rute.dart';
import '../theme/tema.dart';
import '../widgets/daftar_resep_sliver.dart';
import '../widgets/gambar_resep.dart';
import '../widgets/info_singkat.dart';
import '../widgets/kerangka_detail.dart' show JudulBagian;
import '../widgets/kolom_cari.dart';
import '../widgets/laci_navigasi.dart' show AvatarInisial;
import '../widgets/pita_sinkron.dart';
import '../widgets/tampilan_status.dart';
import '../widgets/tombol_bulat.dart';

/// Tab Jelajah: pencarian, kategori, wilayah, dan semua resep.
class HalamanBeranda extends StatefulWidget {
  const HalamanBeranda({super.key, required this.onBukaMenu});

  final VoidCallback onBukaMenu;

  @override
  State<HalamanBeranda> createState() => _HalamanBerandaState();
}

class _HalamanBerandaState extends State<HalamanBeranda> {
  String _kataKunci = '';

  @override
  Widget build(BuildContext context) {
    final warnaUtama = Theme.of(context).colorScheme.primary;
    final provider = context.watch<ResepProvider>();
    final mencari = _kataKunci.trim().isNotEmpty;
    final hasil = provider.semua
        .where((r) => r.cocokDengan(_kataKunci))
        .toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: jarakTepi,
        title: Text('Resep Nusantara', style: TextStyle(color: warnaUtama)),
        actions: [
          IconButton(
            tooltip: 'Buka menu',
            icon: const Icon(Icons.menu),
            onPressed: widget.onBukaMenu,
          ),
          const SizedBox(width: 8),
        ],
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
                      16,
                      jarakTepi,
                      14,
                    ),
                    sliver: SliverList.list(
                      children: [
                        const _Sapaan(),
                        const SizedBox(height: 16),
                        KolomCari(
                          petunjuk: 'Cari resep Nusantara',
                          onBerubah: (n) => setState(() => _kataKunci = n),
                        ),
                      ],
                    ),
                  ),
                  const SliverToBoxAdapter(child: PitaSinkron()),
                  if (!mencari)
                    SliverList.list(
                      children: [
                        const _BarisKategori(),
                        const _KepalaBagian('Jelajah Kuliner Daerah'),
                        const _BarisWilayah(),
                        const _KepalaBagian('Pilihan hari ini'),
                        _BarisPilihan(
                          daftar: provider.pilihanHariIni(DateTime.now()),
                        ),
                      ],
                    ),
                  SliverToBoxAdapter(
                    child: mencari
                        ? _KepalaBagian('${hasil.length} resep ditemukan')
                        : _KepalaBagian(
                            'Semua resep',
                            labelAksi: 'Tulis resep',
                            onAksi: () => bukaFormResep(context),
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

class _Sapaan extends StatelessWidget {
  const _Sapaan();

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final nama = context.select<SesiProvider, String>(
      (s) => s.profil?.nama ?? '',
    );
    return InkWell(
      borderRadius: BorderRadius.circular(radiusKartu),
      onTap: () => Navigator.pushNamed(context, Rute.profil),
      child: Row(
        children: [
          AvatarInisial(nama: nama, radius: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, $nama',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: teks.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text('Mau masak apa hari ini?', style: teks.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Judul bagian dengan tombol teks di kanan bila [onAksi] diisi.
class _KepalaBagian extends StatelessWidget {
  const _KepalaBagian(this.judul, {this.labelAksi = '', this.onAksi});

  final String judul;
  final String labelAksi;
  final VoidCallback? onAksi;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 44),
    padding: const EdgeInsets.only(left: jarakTepi, right: 8),
    child: Row(
      children: [
        Expanded(child: JudulBagian(judul)),
        if (onAksi != null)
          TextButton(onPressed: onAksi, child: Text(labelAksi)),
      ],
    ),
  );
}

/// Deretan widget yang bisa digeser ke samping.
class _BarisGeser extends StatelessWidget {
  const _BarisGeser({required this.children, this.jarak = 12});

  final List<Widget> children;
  final double jarak;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(jarakTepi, 0, jarakTepi, 14),
    child: Row(spacing: jarak, children: children),
  );
}

class _BarisKategori extends StatelessWidget {
  const _BarisKategori();

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    return _BarisGeser(
      jarak: 8,
      children: [
        for (final kategori in daftarKategori)
          ActionChip(
            label: Text(kategori.nama),
            backgroundColor: skema.surfaceContainerLow,
            side: BorderSide(color: skema.outlineVariant),
            shape: const StadiumBorder(),
            onPressed: () => Navigator.pushNamed(
              context,
              Rute.kategori,
              arguments: kategori.nama,
            ),
          ),
      ],
    );
  }
}

class _BarisWilayah extends StatelessWidget {
  const _BarisWilayah();

  @override
  Widget build(BuildContext context) {
    // Ukuran kotak mengikuti ukuran huruf ponsel agar tiga baris tetap muat.
    final huruf = MediaQuery.textScalerOf(context).scale(13);
    return _BarisGeser(
      children: [
        for (final nama in daftarWilayah.keys)
          SizedBox(
            width: huruf * 5.4 + 22,
            height: huruf * 4.2 + 30,
            child: Card(
              child: InkWell(
                onTap: () =>
                    Navigator.pushNamed(context, Rute.wilayah, arguments: nama),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Text(
                      nama,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BarisPilihan extends StatelessWidget {
  const _BarisPilihan({required this.daftar});

  final List<Resep> daftar;

  @override
  Widget build(BuildContext context) {
    final lebar = min(MediaQuery.sizeOf(context).width * 0.78, 310.0);
    return _BarisGeser(
      children: [
        for (final resep in daftar)
          SizedBox(
            width: lebar,
            child: _KartuPilihan(resep: resep),
          ),
      ],
    );
  }
}

/// Kartu besar dengan label daerah dan tombol favorit di atas foto.
class _KartuPilihan extends StatelessWidget {
  const _KartuPilihan({required this.resep});

  final Resep resep;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        onTap: () =>
            Navigator.pushNamed(context, Rute.detail, arguments: resep.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 176,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  GambarResep(resep: resep),
                  Positioned(
                    left: 12,
                    top: 14,
                    right: 64,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _LabelDaerah(resep.daerah),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: TombolFavorit(resepId: resep.id),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    resep.judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: teks.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  InfoWaktu(resep: resep),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabelDaerah extends StatelessWidget {
  const _LabelDaerah(this.daerah);

  final String daerah;

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: skema.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        daerah,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: skema.onSecondaryContainer,
        ),
      ),
    );
  }
}
