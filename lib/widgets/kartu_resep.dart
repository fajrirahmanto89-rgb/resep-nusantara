import 'package:flutter/material.dart';

import '../models/resep.dart';
import 'gambar_resep.dart';
import 'info_singkat.dart';

/// Kartu resep untuk tampilan grid.
class KartuResep extends StatelessWidget {
  const KartuResep({
    super.key,
    required this.resep,
    required this.onTap,
    this.favorit = false,
  });

  final Resep resep;
  final VoidCallback onTap;
  final bool favorit;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  GambarResep(resep: resep),
                  if (favorit)
                    const Positioned(top: 8, right: 8, child: TandaFavorit()),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    resep.judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  InfoKartu(resep: resep),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Baris resep untuk tampilan daftar.
class BarisResep extends StatelessWidget {
  const BarisResep({
    super.key,
    required this.resep,
    required this.onTap,
    this.favorit = false,
  });

  final Resep resep;
  final VoidCallback onTap;
  final bool favorit;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final keterangan = resep.daerah.isNotEmpty ? resep.daerah : resep.deskripsi;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox.square(
                  dimension: 76,
                  child: GambarResep(resep: resep),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resep.judul,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (keterangan.isNotEmpty)
                      Text(
                        keterangan,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.bodySmall,
                      ),
                    const SizedBox(height: 4),
                    InfoKartu(resep: resep),
                  ],
                ),
              ),
              if (favorit) const TandaFavorit(),
            ],
          ),
        ),
      ),
    );
  }
}

class TandaFavorit extends StatelessWidget {
  const TandaFavorit({super.key});

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: skema.surfaceContainerLow,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.favorite,
        size: 14,
        color: skema.primary,
        semanticLabel: 'Favorit',
      ),
    );
  }
}
