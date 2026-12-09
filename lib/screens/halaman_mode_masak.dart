import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../models/resep.dart';
import '../providers/pengaturan_provider.dart';
import '../theme/tema.dart';
import '../utils/format.dart';
import '../utils/takaran.dart';
import '../widgets/gambar_resep.dart';
import '../widgets/kerangka_detail.dart' show JudulBagian;

class ArgumenMasak {
  const ArgumenMasak({required this.resep, this.faktor = 1});

  final Resep resep;

  /// Pengali takaran dari porsi yang dipilih di halaman detail.
  final double faktor;
}

/// Menampilkan satu langkah per layar dengan huruf besar dan timer. Layar
/// ponsel dijaga tetap menyala selama halaman ini terbuka.
class HalamanModeMasak extends StatefulWidget {
  const HalamanModeMasak({super.key, required this.argumen});

  final ArgumenMasak argumen;

  @override
  State<HalamanModeMasak> createState() => _HalamanModeMasakState();
}

class _HalamanModeMasakState extends State<HalamanModeMasak> {
  static const _timerBawaan = Duration(minutes: 5);

  late final List<String> _langkah = [
    for (final teks in widget.argumen.resep.langkah)
      if (!adalahSubjudul(teks)) teks,
  ];
  int _indeks = 0;

  late Duration _sisa = _durasiAwal;
  DateTime? _berakhir; // null berarti timer sedang berhenti
  Timer? _detak;

  /// Langkah tempat timer dimulai. Selama terisi, timer tidak diganti saat
  /// berpindah langkah.
  int? _langkahTimer;

  Duration get _durasiAwal => durasiLangkah(_langkah[_indeks]) ?? _timerBawaan;
  bool get _berjalan => _berakhir != null;
  bool get _terakhir => _indeks == _langkah.length - 1;

  @override
  void initState() {
    super.initState();
    unawaited(_jagaLayar(true));
  }

  @override
  void dispose() {
    _detak?.cancel();
    unawaited(_jagaLayar(false));
    super.dispose();
  }

  Future<void> _jagaLayar(bool menyala) async {
    try {
      await WakelockPlus.toggle(enable: menyala);
    } catch (galat) {
      // Mode masak tetap bisa dipakai walau layar meredup seperti biasa.
      debugPrint('Layar tidak bisa dijaga menyala: $galat');
    }
  }

  void _pindah(int indeks) => setState(() {
    _indeks = indeks;
    if (_langkahTimer == null) _sisa = _durasiAwal;
  });

  void _mulai() {
    // Sisa waktu dihitung dari jam selesai, jadi tetap tepat walau aplikasi
    // sempat berada di latar belakang.
    _berakhir = DateTime.now().add(_sisa);
    _langkahTimer ??= _indeks;
    _detak = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final sisa = _berakhir!.difference(DateTime.now());
      if (sisa > Duration.zero) {
        setState(() => _sisa = sisa);
      } else {
        _waktuHabis();
      }
    });
    setState(() {});
  }

  void _jeda() {
    _detak?.cancel();
    setState(() => _berakhir = null);
  }

  void _ulang() {
    _detak?.cancel();
    setState(() {
      _berakhir = null;
      _langkahTimer = null;
      _sisa = _durasiAwal;
    });
  }

  void _ubahMenit(int menit) {
    const minimal = Duration(minutes: 1);
    final baru = _sisa + Duration(minutes: menit);
    setState(() => _sisa = baru < minimal ? minimal : baru);
  }

  void _waktuHabis() {
    final nomor = _langkahTimer! + 1;
    _ulang();
    HapticFeedback.vibrate();
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        icon: const Icon(Icons.timer_outlined),
        title: const Text('Waktu habis'),
        content: Text('Periksa masakan Anda di langkah $nomor.'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Baik'),
          ),
        ],
      ),
    );
  }

  void _selesai() {
    final messenger = ScaffoldMessenger.of(context);
    final judul = widget.argumen.resep.judul;
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(content: Text('$judul selesai. Selamat menikmati!')),
    );
  }

  void _lihatBahan() {
    final ArgumenMasak(:resep, :faktor) = widget.argumen;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (lembar) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(lembar).height * 0.75,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(
            jarakTepi,
            0,
            jarakTepi,
            24 + MediaQuery.paddingOf(lembar).bottom,
          ),
          children: [
            const JudulBagian('Bahan'),
            for (final bahan in resep.bahan)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  skalakanTakaran(bahan, faktor),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: adalahSubjudul(bahan) ? FontWeight.w700 : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final skema = tema.colorScheme;
    final resep = widget.argumen.resep;
    final tinggiLayar = MediaQuery.sizeOf(context).height;
    final skala = context.select<PengaturanProvider, double>(
      (p) => p.skalaTeks,
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Mode Masak'),
            Text(
              resep.judul,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tema.textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Lihat bahan',
            icon: const Icon(Icons.info_outline),
            onPressed: _lihatBahan,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(jarakTepi),
        children: [
          JudulBagian('Langkah ${_indeks + 1} dari ${_langkah.length}'),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (_indeks + 1) / _langkah.length,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: skema.surfaceContainerHighest,
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(radiusKartu),
            child: SizedBox(
              height: (tinggiLayar * 0.27).clamp(120.0, 300.0),
              child: GambarResep(resep: resep),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _langkah[_indeks],
            style: TextStyle(fontSize: 20 * skala, height: 1.45),
          ),
          const SizedBox(height: 20),
          _kartuTimer(tema),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: skema.outlineVariant)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: jarakTepi,
              vertical: 12,
            ),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _indeks == 0 ? null : () => _pindah(_indeks - 1),
                    child: const Text('Mundur'),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: _terakhir
                        ? _selesai
                        : () => _pindah(_indeks + 1),
                    child: Text(_terakhir ? 'Selesai' : 'Lanjut'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _kartuTimer(ThemeData tema) {
    // Dibulatkan ke atas supaya 00:00 hanya muncul saat waktunya habis.
    final tampil = Duration(seconds: (_sisa.inMilliseconds / 1000).ceil());
    final langkahTimer = _langkahTimer;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  Icons.timer_outlined,
                  size: 30,
                  color: tema.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      formatTimer(tampil),
                      style: tema.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton.icon(
                  onPressed: _berjalan ? _jeda : _mulai,
                  icon: Icon(_berjalan ? Icons.pause : Icons.play_arrow),
                  label: Text(_berjalan ? 'Jeda' : 'Mulai'),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    langkahTimer == null
                        ? 'Atur waktu'
                        : 'Timer langkah ${langkahTimer + 1}',
                    style: tema.textTheme.bodySmall,
                  ),
                ),
                if (langkahTimer == null) ...[
                  IconButton(
                    tooltip: 'Kurangi 1 menit',
                    icon: const Icon(Icons.remove),
                    onPressed: () => _ubahMenit(-1),
                  ),
                  IconButton(
                    tooltip: 'Tambah 1 menit',
                    icon: const Icon(Icons.add),
                    onPressed: () => _ubahMenit(1),
                  ),
                ] else
                  TextButton(
                    onPressed: _ulang,
                    child: const Text('Atur ulang'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
