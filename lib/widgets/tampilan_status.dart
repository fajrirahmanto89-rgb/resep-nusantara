import 'package:flutter/material.dart';

/// Pesan di tengah halaman untuk keadaan kosong atau gagal.
class TampilanStatus extends StatelessWidget {
  const TampilanStatus({
    super.key,
    required this.ikon,
    required this.judul,
    required this.pesan,
    this.labelAksi,
    this.onAksi,
  });

  final IconData ikon;
  final String judul;
  final String pesan;
  final String? labelAksi;
  final VoidCallback? onAksi;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 52, color: tema.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
            if (labelAksi != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: onAksi, child: Text(labelAksi!)),
            ],
          ],
        ),
      ),
    );
  }
}
