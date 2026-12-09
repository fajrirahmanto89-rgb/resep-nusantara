import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/resep_provider.dart';
import '../routes/rute.dart';
import '../theme/tema.dart';
import '../utils/pencocok_bahan.dart';
import '../widgets/gambar_resep.dart';
import '../widgets/info_singkat.dart';
import '../widgets/kerangka_detail.dart' show JudulBagian;
import '../widgets/tampilan_status.dart';
import 'halaman_mode_masak.dart' show ArgumenMasak;

/// Mencari resep dari bahan yang tersedia di dapur.
class HalamanCariBahan extends StatefulWidget {
  const HalamanCariBahan({super.key});

  @override
  State<HalamanCariBahan> createState() => _HalamanCariBahanState();
}

class _HalamanCariBahanState extends State<HalamanCariBahan> {
  static const _saran = {
    'ayam': '🍗',
    'santan': '🥥',
    'serai': '🌿',
    'cabai rawit': '🌶️',
    'telur': '🥚',
    'daging sapi': '🥩',
    'ikan': '🐟',
    'kangkung': '🥬',
    'kacang tanah': '🥜',
    'taoge': '🌱',
  };

  final _controller = TextEditingController();
  final _fokus = FocusNode();
  final Set<String> _dipilih = {};

  @override
  void dispose() {
    _controller.dispose();
    _fokus.dispose();
    super.dispose();
  }

  /// Menambahkan isi kolom. Bila masih kosong, kolomnya yang dibuka.
  void _tambah() {
    final bahan = _controller.text.trim().toLowerCase();
    if (bahan.isEmpty) return _fokus.requestFocus();
    setState(() => _dipilih.add(bahan));
    _controller.clear();
  }

  void _balik(String bahan) => setState(
    () =>
        _dipilih.contains(bahan) ? _dipilih.remove(bahan) : _dipilih.add(bahan),
  );

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final skema = tema.colorScheme;
    final semua = context.watch<ResepProvider>().semua;
    final hasil = cocokkanBahan(semua, _dipilih);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(jarakTepi, 24, jarakTepi, 16),
              sliver: SliverList.list(
                children: [
                  Text(
                    'Punya Bahan Apa?',
                    style: tema.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Pilih bahan yang ada di dapur, lalu lihat resep yang '
                    'memakainya.',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('bahan_kolom'),
                    controller: _controller,
                    focusNode: _fokus,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _tambah(),
                    decoration: const InputDecoration(
                      hintText: 'Tulis bahan lain',
                      prefixIcon: Icon(Icons.search),
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final bahan in {..._saran.keys, ..._dipilih})
                        _chipBahan(bahan, skema),
                      ActionChip(
                        avatar: Icon(Icons.add, color: skema.primary),
                        label: const Text('Tambah Bahan'),
                        shape: const StadiumBorder(),
                        backgroundColor: skema.surface,
                        side: BorderSide(color: skema.primary),
                        onPressed: _tambah,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SliverToBoxAdapter(child: Divider(height: 1)),
            if (_dipilih.isEmpty)
              const SliverToBoxAdapter(
                child: TampilanStatus(
                  ikon: Icons.kitchen_outlined,
                  judul: 'Belum ada bahan dipilih',
                  pesan: 'Tekan satu atau beberapa bahan di atas.',
                ),
              )
            else if (hasil.isEmpty)
              const SliverToBoxAdapter(
                child: TampilanStatus(
                  ikon: Icons.search_off,
                  judul: 'Tidak ada yang cocok',
                  pesan: 'Coba tambahkan bahan lain.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  jarakTepi,
                  18,
                  jarakTepi,
                  24,
                ),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(
                      child: JudulBagian('Resep yang Cocok (${hasil.length})'),
                    ),
                    SliverList.builder(
                      itemCount: hasil.length,
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: _KartuCocok(hasil: hasil[i]),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _chipBahan(String bahan, ColorScheme skema) {
    final terpilih = _dipilih.contains(bahan);
    final nama = bahan[0].toUpperCase() + bahan.substring(1);
    return FilterChip(
      label: Text([?_saran[bahan], nama].join(' ')),
      selected: terpilih,
      showCheckmark: false,
      shape: const StadiumBorder(),
      backgroundColor: skema.surfaceContainerLow,
      selectedColor: skema.secondaryContainer,
      side: BorderSide(color: terpilih ? skema.primary : skema.outlineVariant),
      onSelected: (_) => _balik(bahan),
    );
  }
}

class _KartuCocok extends StatelessWidget {
  const _KartuCocok({required this.hasil});

  final HasilCocok hasil;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final resep = hasil.resep;

    return Card(
      child: InkWell(
        onTap: () =>
            Navigator.pushNamed(context, Rute.detail, arguments: resep.id),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 112,
                  height: 118,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      GambarResep(resep: resep),
                      Align(
                        alignment: Alignment.topLeft,
                        child: _LabelCocok(persen: hasil.persen),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resep.judul,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: teks.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Memakai ${hasil.terpakai.join(', ')}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: teks.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          InfoKartu(resep: resep),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 36),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              shape: const StadiumBorder(),
                              textStyle: const TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            onPressed: () => Navigator.pushNamed(
                              context,
                              Rute.modeMasak,
                              arguments: ArgumenMasak(resep: resep),
                            ),
                            child: const Text('Mulai Masak'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LabelCocok extends StatelessWidget {
  const _LabelCocok({required this.persen});

  final int persen;

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: skema.tertiary,
        borderRadius: const BorderRadius.only(bottomRight: Radius.circular(10)),
      ),
      child: Text(
        'Cocok $persen%',
        maxLines: 1,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: skema.onTertiary,
        ),
      ),
    );
  }
}
