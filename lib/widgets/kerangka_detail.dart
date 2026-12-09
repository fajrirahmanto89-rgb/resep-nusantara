import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/resep.dart';
import '../providers/belanja_provider.dart';
import '../providers/navigasi_provider.dart';
import '../providers/pengaturan_provider.dart';
import '../routes/rute.dart';
import '../screens/halaman_mode_masak.dart' show ArgumenMasak;
import '../theme/tema.dart';
import '../utils/format.dart';
import '../utils/takaran.dart';
import 'bilah_navigasi.dart';
import 'gambar_resep.dart';
import 'info_singkat.dart';
import 'tombol_bulat.dart';

/// Susunan halaman detail yang dipakai resep biasa maupun resep Wikibuku.
/// Perbedaannya hanya tombol di [aksi], [bagianTambahan], dan tab [catatan].
class KerangkaDetail extends StatefulWidget {
  const KerangkaDetail({
    super.key,
    required this.resep,
    this.aksi = const [],
    this.bagianTambahan,
    this.catatan,
  });

  final Resep resep;
  final List<Widget> aksi;
  final Widget? bagianTambahan;

  /// Isi tab Catatan. Bila null, tab itu tidak ditampilkan.
  final Widget? catatan;

  @override
  State<KerangkaDetail> createState() => _KerangkaDetailState();
}

class _KerangkaDetailState extends State<KerangkaDetail>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  late int _porsi = widget.resep.porsi;

  /// Nomor urut bahan yang dicentang. Hanya berlaku selama halaman terbuka,
  /// jadi cukup memakai setState.
  final Set<int> _siap = {};

  /// Porsi 0 berarti tidak diketahui, sehingga takaran tidak diubah.
  double get _faktor =>
      widget.resep.porsi > 0 ? _porsi / widget.resep.porsi : 1;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: widget.catatan == null ? 2 : 3, vsync: this)
      ..addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(KerangkaDetail lama) {
    super.didUpdateWidget(lama);
    // Resep baru saja diubah lewat formulir.
    if (lama.resep.diperbarui != widget.resep.diperbarui) {
      _porsi = widget.resep.porsi;
      _siap.clear();
    }
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  /// Memasukkan bahan yang belum dicentang ke daftar belanja.
  Future<void> _belanja() async {
    final messenger = ScaffoldMessenger.of(context);
    final bahan = [
      for (final (i, teks) in widget.resep.bahan.indexed)
        if (!adalahSubjudul(teks) && !_siap.contains(i))
          skalakanTakaran(teks, _faktor),
    ];
    if (bahan.isNotEmpty) {
      await context.read<BelanjaProvider>().tambahDariResep(
        widget.resep.judul,
        bahan,
      );
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        bahan.isEmpty
            ? const SnackBar(content: Text('Semua bahan sudah dicentang'))
            : SnackBar(
                persist: false,
                content: Text('${bahan.length} bahan masuk daftar belanja'),
                action: SnackBarAction(
                  label: 'Lihat',
                  onPressed: () {
                    if (mounted) BilahNavigasi.buka(context, TabUtama.belanja);
                  },
                ),
              ),
      );
  }

  void _centang(int i) =>
      setState(() => _siap.contains(i) ? _siap.remove(i) : _siap.add(i));

  @override
  Widget build(BuildContext context) {
    final resep = widget.resep;
    final teks = Theme.of(context).textTheme;

    return Scaffold(
      bottomNavigationBar: const BilahNavigasi(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(
          context,
          Rute.modeMasak,
          arguments: ArgumenMasak(resep: resep, faktor: _faktor),
        ),
        icon: const Icon(Icons.soup_kitchen),
        label: const Text('Mulai Masak'),
      ),
      body: CustomScrollView(
        slivers: [
          _bilahFoto(),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(jarakTepi, 20, jarakTepi, 96),
            sliver: SliverList.list(
              children: [
                Text(
                  resep.judul,
                  style: teks.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (resep.daerah.isNotEmpty) resep.daerah,
                    resep.kategori,
                  ].join(' • '),
                  style: teks.bodyMedium,
                ),
                if (resep.waktuMenit > 0) ...[
                  const SizedBox(height: 12),
                  InfoWaktu(resep: resep),
                ],
                if (resep.deskripsi.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(resep.deskripsi, style: teks.bodyMedium),
                ],
                const SizedBox(height: 16),
                if (widget.bagianTambahan != null) ...[
                  widget.bagianTambahan!,
                  const SizedBox(height: 16),
                ],
                if (resep.porsi > 0)
                  _PengaturPorsi(
                    porsi: _porsi,
                    onBerubah: (n) => setState(() => _porsi = n),
                  ),
                const SizedBox(height: 8),
                TabBar(
                  controller: _tab,
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelPadding: EdgeInsets.zero,
                  tabs: [
                    const Tab(text: 'Bahan'),
                    const Tab(text: 'Langkah'),
                    if (widget.catatan != null) const Tab(text: 'Catatan'),
                  ],
                ),
                const SizedBox(height: 12),
                switch (_tab.index) {
                  0 => DaftarBahan(
                    bahan: resep.bahan,
                    faktor: _faktor,
                    siap: _siap,
                    onCentang: _centang,
                  ),
                  1 => DaftarLangkah(langkah: resep.langkah),
                  _ => widget.catatan!,
                },
                if (resep.tautanSumber != null) ...[
                  const SizedBox(height: 24),
                  Text('Sumber', style: teks.labelLarge),
                  const SizedBox(height: 4),
                  SelectableText(
                    'Wikibuku bahasa Indonesia (CC BY-SA 4.0)\n'
                    '${resep.tautanSumber}',
                    style: teks.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bilahFoto() => SliverAppBar(
    pinned: true,
    shape: const Border(),
    backgroundColor: warnaBata,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    expandedHeight: (MediaQuery.sizeOf(context).height * 0.34).clamp(
      170.0,
      340.0,
    ),
    leadingWidth: 64,
    leading: Center(
      child: TombolBulat(
        ikon: Icons.arrow_back,
        tooltip: 'Kembali',
        onPressed: () => Navigator.maybePop(context),
      ),
    ),
    actions: [
      TombolBulat(
        ikon: Icons.add_shopping_cart,
        tooltip: 'Tambah ke daftar belanja',
        onPressed: _belanja,
      ),
      ...widget.aksi,
      const SizedBox(width: 8),
    ],
    flexibleSpace: FlexibleSpaceBar(
      background: Stack(
        fit: StackFit.expand,
        children: [
          GambarResep(resep: widget.resep),
          // Bayangan atas supaya jam dan ikon status tetap terbaca.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [Color(0x99000000), Color(0x00000000)],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _PengaturPorsi extends StatelessWidget {
  const _PengaturPorsi({required this.porsi, required this.onBerubah});

  final int porsi;
  final ValueChanged<int> onBerubah;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 12,
        children: [
          IconButton.filled(
            tooltip: 'Kurangi porsi',
            onPressed: porsi > 1 ? () => onBerubah(porsi - 1) : null,
            icon: const Icon(Icons.remove, size: 20),
          ),
          Text(
            '$porsi Porsi',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          IconButton.filled(
            tooltip: 'Tambah porsi',
            onPressed: porsi < 100 ? () => onBerubah(porsi + 1) : null,
            icon: const Icon(Icons.add, size: 20),
          ),
        ],
      ),
    ),
  );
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

/// Bahan yang bisa dicentang. Yang dicentang dianggap sudah ada di dapur.
class DaftarBahan extends StatelessWidget {
  const DaftarBahan({
    super.key,
    required this.bahan,
    required this.faktor,
    required this.siap,
    required this.onCentang,
  });

  final List<String> bahan;

  /// Pengali takaran sesuai porsi yang dipilih.
  final double faktor;
  final Set<int> siap;
  final ValueChanged<int> onCentang;

  @override
  Widget build(BuildContext context) {
    final skala = context.select<PengaturanProvider, double>(
      (p) => p.skalaTeks,
    );
    final skema = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, teks) in bahan.indexed)
          if (adalahSubjudul(teks))
            _Subjudul(teks, skala: skala)
          else
            CheckboxListTile(
              value: siap.contains(i),
              onChanged: (_) => onCentang(i),
              dense: true,
              contentPadding: EdgeInsets.zero,
              visualDensity: const VisualDensity(horizontal: -4, vertical: -2),
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                skalakanTakaran(teks, faktor),
                style: TextStyle(
                  fontSize: 15 * skala,
                  color: siap.contains(i)
                      ? skema.onSurfaceVariant
                      : skema.onSurface,
                  decoration: siap.contains(i)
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
