import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/resep_provider.dart';
import '../providers/sesi_provider.dart';
import '../routes/rute.dart';
import '../theme/tema.dart';
import '../utils/format.dart';
import '../widgets/laci_navigasi.dart' show AvatarInisial;

class HalamanProfil extends StatelessWidget {
  const HalamanProfil({super.key});

  Future<void> _ubah(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final berhasil = await Navigator.pushNamed(context, Rute.ubahProfil);
    if (berhasil == true) {
      messenger.showSnackBar(const SnackBar(content: Text('Profil disimpan')));
    }
  }

  void _keluar(BuildContext context) {
    Navigator.popUntil(context, (rute) => rute.isFirst);
    context.read<SesiProvider>().keluar();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final profil = context.watch<SesiProvider>().profil;
    final resep = context.watch<ResepProvider>();
    if (profil == null) return const Scaffold();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(jarakTepi),
          children: [
            Row(
              children: [
                AvatarInisial(nama: profil.nama),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profil.nama,
                        style: tema.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(profil.email),
                      if (profil.asal.isNotEmpty) Text('Asal ${profil.asal}'),
                      if (profil.tanggalLahir case final tanggal?)
                        Text('Lahir ${formatTanggal(tanggal)}'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Row(
                  children: [
                    _Jumlah(resep.milikSaya.length, 'Resep'),
                    _Jumlah(resep.favorit.length, 'Favorit'),
                    _Jumlah(resep.jumlahCatatan, 'Catatan'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => _ubah(context),
              child: const Text('Ubah profil'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => _keluar(context),
              child: const Text('Keluar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Jumlah extends StatelessWidget {
  const _Jumlah(this.nilai, this.label);

  final int nilai;
  final String label;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Text(
            '$nilai',
            style: teks.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(label, style: teks.bodySmall),
        ],
      ),
    );
  }
}
