import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/resep_provider.dart';

/// Tombol ikon bulat berlatar terang, agar terbaca di atas foto apa pun.
class TombolBulat extends StatelessWidget {
  const TombolBulat({
    super.key,
    required this.ikon,
    required this.tooltip,
    required this.onPressed,
    this.aktif = false,
  });

  final IconData ikon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool aktif;

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(ikon, size: 22),
      style: IconButton.styleFrom(
        backgroundColor: skema.surfaceContainerLow,
        foregroundColor: aktif ? skema.primary : skema.onSurface,
      ),
    );
  }
}

/// Tombol hati yang menandai atau melepas resep favorit.
class TombolFavorit extends StatelessWidget {
  const TombolFavorit({super.key, required this.resepId});

  final String resepId;

  @override
  Widget build(BuildContext context) {
    final favorit = context.select<ResepProvider, bool>(
      (p) => p.adalahFavorit(resepId),
    );
    return TombolBulat(
      ikon: favorit ? Icons.favorite : Icons.favorite_outline,
      tooltip: favorit ? 'Hapus dari favorit' : 'Jadikan favorit',
      aktif: favorit,
      onPressed: () => context.read<ResepProvider>().balikFavorit(resepId),
    );
  }
}
