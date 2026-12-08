import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/resep.dart';
import '../providers/resep_provider.dart';
import '../routes/rute.dart';
import '../widgets/kerangka_detail.dart';
import '../widgets/tampilan_status.dart';
import 'halaman_catatan.dart';

/// Detail resep bawaan atau resep milik pengguna. Yang dikirim lewat rute
/// hanya id, sehingga layar selalu menampilkan data terbaru dari provider.
class HalamanDetailResep extends StatelessWidget {
  const HalamanDetailResep({super.key, required this.resepId});

  final String resepId;

  Future<void> _ubahCatatan(BuildContext context, Resep resep) async {
    final provider = context.read<ResepProvider>();
    final hasil = await Navigator.pushNamed(
      context,
      Rute.catatan,
      arguments: ArgumenCatatan(
        judulResep: resep.judul,
        catatan: provider.catatanUntuk(resep.id),
      ),
    );
    // Null berarti pengguna kembali tanpa menyimpan.
    if (hasil is String) await provider.simpanCatatan(resep.id, hasil);
  }

  Future<void> _hapus(BuildContext context, Resep resep) async {
    final provider = context.read<ResepProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Hapus ${resep.judul}?'),
        content: const Text(
          'Resep beserta catatannya akan dihapus dari ponsel dan cloud.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;

    navigator.pop();
    await provider.hapusResep(resep.id);
    messenger.showSnackBar(SnackBar(content: Text('${resep.judul} dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResepProvider>();
    final resep = provider.cariId(resepId);
    if (resep == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const TampilanStatus(
          ikon: Icons.no_meals_outlined,
          judul: 'Resep tidak ditemukan',
          pesan: 'Resep ini mungkin sudah dihapus.',
        ),
      );
    }

    final favorit = provider.adalahFavorit(resepId);
    return KerangkaDetail(
      resep: resep,
      aksi: [
        IconButton(
          tooltip: favorit ? 'Hapus dari favorit' : 'Jadikan favorit',
          icon: Icon(favorit ? Icons.favorite : Icons.favorite_outline),
          onPressed: () => provider.balikFavorit(resepId),
        ),
        if (resep.bisaDiubah)
          PopupMenuButton<VoidCallback>(
            tooltip: 'Menu resep',
            iconColor: Colors.white,
            onSelected: (aksi) => aksi(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () => bukaFormResep(context, resep: resep),
                child: const Text('Ubah resep'),
              ),
              PopupMenuItem(
                value: () => _hapus(context, resep),
                child: const Text('Hapus resep'),
              ),
            ],
          ),
      ],
      bagianTambahan: _KartuCatatan(
        catatan: provider.catatanUntuk(resepId),
        onTap: () => _ubahCatatan(context, resep),
      ),
    );
  }
}

class _KartuCatatan extends StatelessWidget {
  const _KartuCatatan({required this.catatan, required this.onTap});

  final String catatan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme.onSecondaryContainer;
    return Material(
      color: tema.colorScheme.secondaryContainer,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.sticky_note_2_outlined, size: 20, color: warna),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Catatan pribadi',
                      style: tema.textTheme.labelLarge?.copyWith(
                        color: warna,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      catatan.isEmpty
                          ? 'Tambahkan takaran atau trik versi Anda'
                          : catatan,
                      style: tema.textTheme.bodyMedium?.copyWith(color: warna),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                catatan.isEmpty ? Icons.add : Icons.edit_outlined,
                size: 20,
                color: warna,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
