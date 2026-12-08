import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/resep_provider.dart';
import '../theme/tema.dart';

/// Pemberitahuan saat cloud tidak terjangkau. Kosong bila semuanya lancar.
class PitaSinkron extends StatelessWidget {
  const PitaSinkron({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select<ResepProvider, StatusSinkron>(
      (p) => p.statusSinkron,
    );
    if (status != StatusSinkron.gagal) return const SizedBox.shrink();

    final skema = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(jarakTepi, 0, jarakTepi, 16),
      padding: const EdgeInsets.only(left: 14, right: 4),
      decoration: BoxDecoration(
        color: skema.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_outlined, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                'Sedang luring. Perubahan tersimpan di ponsel.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
          TextButton(
            onPressed: () => context.read<ResepProvider>().sinkronkan(),
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }
}
