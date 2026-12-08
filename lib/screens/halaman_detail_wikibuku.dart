import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/resep.dart';
import '../providers/resep_provider.dart';
import '../routes/rute.dart';
import '../widgets/kerangka_detail.dart';

/// Pratinjau resep dari API. Seluruh objek [Resep] dikirim lewat rute karena
/// belum tersimpan di ponsel.
class HalamanDetailWikibuku extends StatelessWidget {
  const HalamanDetailWikibuku({super.key, required this.resep});

  final Resep resep;

  @override
  Widget build(BuildContext context) {
    final tersimpan = context.select<ResepProvider, bool>(
      (p) => p.cariId(resep.id) != null,
    );

    return KerangkaDetail(
      resep: resep,
      bagianTambahan: SizedBox(
        width: double.infinity,
        child: tersimpan
            ? OutlinedButton.icon(
                onPressed: () => Navigator.pushReplacementNamed(
                  context,
                  Rute.detail,
                  arguments: resep.id,
                ),
                icon: const Icon(Icons.check),
                label: const Text('Buka di Resep saya'),
              )
            : FilledButton.icon(
                onPressed: () =>
                    context.read<ResepProvider>().simpanResep(resep),
                icon: const Icon(Icons.bookmark_add_outlined),
                label: const Text('Simpan ke Resep saya'),
              ),
      ),
    );
  }
}
