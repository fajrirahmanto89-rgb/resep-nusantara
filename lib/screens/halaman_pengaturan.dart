import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/pengaturan_provider.dart';
import '../theme/tema.dart';
import '../widgets/kerangka_detail.dart' show JudulBagian;

/// Semua pilihan di halaman ini tersimpan di SharedPreferences.
class HalamanPengaturan extends StatelessWidget {
  const HalamanPengaturan({super.key});

  @override
  Widget build(BuildContext context) {
    final pengaturan = context.watch<PengaturanProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(jarakTepi),
          children: [
            const JudulBagian('Tema'),
            const SizedBox(height: 12),
            SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('Otomatis')),
                ButtonSegment(value: ThemeMode.light, label: Text('Terang')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Gelap')),
              ],
              selected: {pengaturan.modeTema},
              onSelectionChanged: (n) => pengaturan.ubahModeTema(n.first),
            ),
            const SizedBox(height: 20),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tampilkan resep sebagai grid'),
              subtitle: const Text('Matikan untuk tampilan daftar'),
              value: pengaturan.tampilanGrid,
              onChanged: pengaturan.ubahTampilanGrid,
            ),
            const SizedBox(height: 20),
            const JudulBagian('Ukuran teks resep'),
            Slider(
              value: pengaturan.skalaTeks,
              min: 0.9,
              max: 1.5,
              divisions: 6,
              label: '${(pengaturan.skalaTeks * 100).round()}%',
              onChanged: pengaturan.ubahSkalaTeks,
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Tumis bumbu halus sampai harum dan minyaknya keluar.',
                  style: TextStyle(
                    fontSize: 15 * pengaturan.skalaTeks,
                    height: 1.55,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
