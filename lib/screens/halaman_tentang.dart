import 'dart:convert';

import 'package:flutter/material.dart';

import '../theme/tema.dart';
import '../widgets/kerangka_detail.dart' show JudulBagian;

/// Informasi aplikasi dan atribusi foto berlisensi Creative Commons.
class HalamanTentang extends StatefulWidget {
  const HalamanTentang({super.key});

  @override
  State<HalamanTentang> createState() => _HalamanTentangState();
}

class _HalamanTentangState extends State<HalamanTentang> {
  late final Future<List<dynamic>> _atribusi = DefaultAssetBundle.of(context)
      .loadString('assets/data/atribusi_foto.json')
      .then((teks) => jsonDecode(teks) as List<dynamic>);

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang aplikasi')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(jarakTepi),
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset('assets/ikon/ikon.png', width: 64),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Resep Nusantara',
                        style: teks.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Text('Versi 1.0.0'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Proyek akhir Pengembangan Aplikasi Mobile (TIN6145) oleh '
              'Kelompok 3: Fajri Rahmanto, Devandra Putra Ramadhan, dan '
              'Muhammad Ghafur Amanu.',
            ),
            const SizedBox(height: 24),
            const JudulBagian('Sumber resep'),
            const SizedBox(height: 6),
            const Text(
              'Halaman Jelajah menampilkan resep dari Wikibuku bahasa '
              'Indonesia dengan lisensi CC BY-SA 4.0.',
            ),
            const SizedBox(height: 24),
            const JudulBagian('Foto'),
            const SizedBox(height: 6),
            const Text(
              'Foto resep bawaan berasal dari Wikimedia Commons dan dipotong '
              'agar seragam.',
            ),
            const SizedBox(height: 8),
            FutureBuilder<List<dynamic>>(
              future: _atribusi,
              builder: (context, snapshot) => Column(
                children: [
                  for (final foto in snapshot.data ?? const [])
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          foto['berkas'] as String,
                          width: 52,
                          height: 52,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(
                        foto['judul'] as String,
                        style: teks.bodyMedium,
                      ),
                      subtitle: Text(
                        '${foto['pembuat']}, ${foto['lisensi']}',
                        style: teks.bodySmall,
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
}
