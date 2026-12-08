import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/resep.dart';
import '../providers/pengaturan_provider.dart';
import '../theme/tema.dart';
import '../utils/format.dart';
import 'gambar_resep.dart';
import 'info_singkat.dart';

/// Susunan halaman detail yang dipakai resep biasa maupun resep Wikibuku.
/// Perbedaannya hanya tombol di [aksi] dan isi [bagianTambahan].
class KerangkaDetail extends StatelessWidget {
  const KerangkaDetail({
    super.key,
    required this.resep,
    this.aksi = const [],
    this.bagianTambahan,
  });

  final Resep resep;
  final List<Widget> aksi;
  final Widget? bagianTambahan;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final ukuranLayar = MediaQuery.sizeOf(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: warnaPandan,
            foregroundColor: Colors.white,
            actionsIconTheme: const IconThemeData(color: Colors.white),
            expandedHeight: (ukuranLayar.height * 0.36).clamp(180.0, 360.0),
            actions: aksi,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  GambarResep(resep: resep),
                  // Bayangan atas supaya tombol putih terbaca di foto terang.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.center,
                        colors: [Color(0xB3000000), Color(0x00000000)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverSafeArea(
            top: false,
            sliver: SliverPadding(
              padding: const EdgeInsets.fromLTRB(jarakTepi, 20, jarakTepi, 32),
              sliver: SliverList.list(
                children: [
                  Text(
                    resep.judul,
                    style: tema.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (resep.deskripsi.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(resep.deskripsi, style: tema.textTheme.bodyMedium),
                  ],
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 18,
                    runSpacing: 8,
                    children: [
                      InfoSingkat(
                        ikon: Icons.sell_outlined,
                        teks: resep.kategori,
                      ),
                      if (resep.daerah.isNotEmpty)
                        InfoSingkat(
                          ikon: Icons.place_outlined,
                          teks: resep.daerah,
                        ),
                      if (resep.waktuMenit > 0) ...[
                        InfoSingkat(
                          ikon: Icons.schedule,
                          teks: formatDurasi(resep.waktuMenit),
                        ),
                        InfoSingkat(
                          ikon: Icons.signal_cellular_alt,
                          teks: resep.kesulitan,
                        ),
                      ],
                      if (resep.porsi > 0)
                        InfoSingkat(
                          ikon: Icons.people_outline,
                          teks: '${resep.porsi} porsi',
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (bagianTambahan != null) ...[
                    bagianTambahan!,
                    const SizedBox(height: 24),
                  ],
                  const JudulBagian('Bahan'),
                  DaftarBahan(bahan: resep.bahan),
                  const SizedBox(height: 24),
                  const JudulBagian('Cara membuat'),
                  const SizedBox(height: 8),
                  DaftarLangkah(langkah: resep.langkah),
                  if (resep.tautanSumber != null) ...[
                    const SizedBox(height: 24),
                    Text('Sumber', style: tema.textTheme.labelLarge),
                    const SizedBox(height: 4),
                    SelectableText(
                      'Wikibuku bahasa Indonesia (CC BY-SA 4.0)\n'
                      '${resep.tautanSumber}',
                      style: tema.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class JudulBagian extends StatelessWidget {
  const JudulBagian(this.teks, {super.key});

  final String teks;

  @override
  Widget build(BuildContext context) => Text(
    teks,
    style: Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.w700),
  );
}

/// Bahan yang bisa dicentang saat disiapkan. Centang hanya berlaku selama
/// halaman terbuka, jadi cukup memakai setState.
class DaftarBahan extends StatefulWidget {
  const DaftarBahan({super.key, required this.bahan});

  final List<String> bahan;

  @override
  State<DaftarBahan> createState() => _DaftarBahanState();
}

class _DaftarBahanState extends State<DaftarBahan> {
  final Set<String> _siap = {};

  @override
  Widget build(BuildContext context) {
    final skala = context.select<PengaturanProvider, double>(
      (p) => p.skalaTeks,
    );
    final skema = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, bahan) in widget.bahan.indexed)
          if (adalahSubjudul(bahan))
            _Subjudul(bahan, skala: skala)
          else
            CheckboxListTile(
              value: _siap.contains('$i$bahan'),
              onChanged: (nilai) => setState(() {
                nilai! ? _siap.add('$i$bahan') : _siap.remove('$i$bahan');
              }),
              dense: true,
              contentPadding: EdgeInsets.zero,
              visualDensity: const VisualDensity(horizontal: -4, vertical: -2),
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                bahan,
                style: TextStyle(
                  fontSize: 15 * skala,
                  color: _siap.contains('$i$bahan')
                      ? skema.onSurfaceVariant
                      : skema.onSurface,
                  decoration: _siap.contains('$i$bahan')
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
            ),
      ],
    );
  }
}

class DaftarLangkah extends StatelessWidget {
  const DaftarLangkah({super.key, required this.langkah});

  final List<String> langkah;

  @override
  Widget build(BuildContext context) {
    final skala = context.select<PengaturanProvider, double>(
      (p) => p.skalaTeks,
    );
    final skema = Theme.of(context).colorScheme;
    var nomor = 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final teks in langkah)
          if (adalahSubjudul(teks))
            _Subjudul(teks, skala: skala)
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 30 * skala,
                    child: Text(
                      '${++nomor}',
                      style: TextStyle(
                        fontSize: 18 * skala,
                        height: 1.3,
                        fontWeight: FontWeight.w800,
                        color: skema.primary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      teks,
                      style: TextStyle(fontSize: 15 * skala, height: 1.55),
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

class _Subjudul extends StatelessWidget {
  const _Subjudul(this.teks, {required this.skala});

  final String teks;
  final double skala;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6),
    child: Text(
      teks.substring(0, teks.length - 1),
      style: TextStyle(
        fontSize: 14 * skala,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}
