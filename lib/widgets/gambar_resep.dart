import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../models/kategori.dart';
import '../models/resep.dart';

/// Foto resep dari aset atau internet. Bila tidak ada foto atau gagal dimuat,
/// yang tampil adalah ikon kategorinya.
class GambarResep extends StatelessWidget {
  const GambarResep({super.key, required this.resep});

  final Resep resep;

  @override
  Widget build(BuildContext context) {
    final cadangan = _GambarCadangan(
      kategori: kategoriDariNama(resep.kategori),
    );
    final sumber = resep.gambar;

    if (sumber.startsWith('assets/')) {
      return Image.asset(
        sumber,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => cadangan,
      );
    }
    if (sumber.startsWith('https://')) {
      return Image.network(
        sumber,
        headers: ApiConfig.header,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        cacheWidth: 900,
        frameBuilder: (_, gambar, frame, langsung) =>
            frame == null && !langsung ? cadangan : gambar,
        errorBuilder: (_, _, _) => cadangan,
      );
    }
    return cadangan;
  }
}

class _GambarCadangan extends StatelessWidget {
  const _GambarCadangan({required this.kategori});

  final Kategori kategori;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Color.alphaBlend(
        kategori.warna.withValues(alpha: 0.18),
        Theme.of(context).colorScheme.surface,
      ),
      child: SizedBox.expand(
        child: FractionallySizedBox(
          widthFactor: 0.4,
          heightFactor: 0.3,
          child: FittedBox(child: Icon(kategori.ikon, color: kategori.warna)),
        ),
      ),
    );
  }
}
