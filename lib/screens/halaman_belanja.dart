import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/item_belanja.dart';
import '../providers/belanja_provider.dart';
import '../theme/tema.dart';
import '../widgets/kerangka_detail.dart' show JudulBagian;
import '../widgets/tampilan_status.dart';

/// Daftar belanja dari bahan resep atau yang ditulis sendiri.
class HalamanBelanja extends StatefulWidget {
  const HalamanBelanja({super.key});

  @override
  State<HalamanBelanja> createState() => _HalamanBelanjaState();
}

class _HalamanBelanjaState extends State<HalamanBelanja> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _tambah() {
    if (_controller.text.trim().isEmpty) return;
    context.read<BelanjaProvider>().tambah(_controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BelanjaProvider>();
    final adaSelesai = provider.jumlahBelum < provider.daftar.length;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Daftar belanja'),
        actions: [
          if (adaSelesai)
            IconButton(
              tooltip: 'Hapus yang sudah dibeli',
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: provider.hapusSelesai,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(jarakTepi),
        children: [
          TextField(
            key: const Key('belanja_kolom'),
            controller: _controller,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _tambah(),
            decoration: InputDecoration(
              hintText: 'Tambah barang',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              suffixIcon: IconButton(
                tooltip: 'Tambah',
                icon: const Icon(Icons.add),
                onPressed: _tambah,
              ),
            ),
          ),
          if (provider.daftar.isEmpty)
            const TampilanStatus(
              ikon: Icons.shopping_cart_outlined,
              judul: 'Daftar belanja kosong',
              pesan:
                  'Buka sebuah resep lalu tekan ikon keranjang untuk '
                  'memasukkan bahannya.',
            ),
          for (final MapEntry(key: asal, value: isi)
              in provider.perAsal.entries) ...[
            const SizedBox(height: 20),
            JudulBagian(asal.isEmpty ? 'Lainnya' : asal),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [for (final item in isi) _BarisBelanja(item: item)],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BarisBelanja extends StatelessWidget {
  const _BarisBelanja({required this.item});

  final ItemBelanja item;

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    final provider = context.read<BelanjaProvider>();
    return CheckboxListTile(
      value: item.selesai,
      onChanged: (nilai) => provider.tandai(item, selesai: nilai!),
      dense: true,
      contentPadding: const EdgeInsets.only(left: 8, right: 4),
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(
        item.nama,
        style: TextStyle(
          fontSize: 15,
          color: item.selesai ? skema.onSurfaceVariant : skema.onSurface,
          decoration: item.selesai ? TextDecoration.lineThrough : null,
        ),
      ),
      secondary: IconButton(
        tooltip: 'Hapus ${item.nama}',
        icon: const Icon(Icons.close, size: 20),
        onPressed: () => provider.hapus(item),
      ),
    );
  }
}
