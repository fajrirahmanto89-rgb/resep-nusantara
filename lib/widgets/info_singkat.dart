import 'package:flutter/material.dart';

import '../models/resep.dart';
import '../utils/format.dart';

/// Ikon kecil dan teks, misalnya jam dan "45 mnt".
class InfoSingkat extends StatelessWidget {
  const InfoSingkat({super.key, required this.ikon, required this.teks});

  final IconData ikon;
  final String teks;

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, size: 16, color: warna),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            teks,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: warna),
          ),
        ),
      ],
    );
  }
}

/// Info paling berguna untuk kartu: waktu memasak, atau kategori bila
/// waktunya tidak diketahui.
class InfoKartu extends StatelessWidget {
  const InfoKartu({super.key, required this.resep});

  final Resep resep;

  @override
  Widget build(BuildContext context) => resep.waktuMenit > 0
      ? InfoSingkat(ikon: Icons.schedule, teks: formatDurasi(resep.waktuMenit))
      : InfoSingkat(ikon: Icons.sell_outlined, teks: resep.kategori);
}

/// Waktu memasak dan tingkat kesulitan dalam satu baris.
class InfoWaktu extends StatelessWidget {
  const InfoWaktu({super.key, required this.resep});

  final Resep resep;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Flexible(child: InfoKartu(resep: resep)),
      const SizedBox(width: 16),
      Flexible(
        child: InfoSingkat(
          ikon: Icons.signal_cellular_alt,
          teks: resep.kesulitan,
        ),
      ),
    ],
  );
}
