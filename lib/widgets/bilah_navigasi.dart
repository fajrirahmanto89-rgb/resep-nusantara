import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/belanja_provider.dart';
import '../providers/navigasi_provider.dart';

/// Navigasi bawah di halaman utama dan halaman detail.
class BilahNavigasi extends StatelessWidget {
  const BilahNavigasi({super.key});

  /// Kembali ke halaman utama pada [tab] yang dipilih.
  static void buka(BuildContext context, TabUtama tab) {
    context.read<NavigasiProvider>().pilih(tab);
    Navigator.popUntil(context, (rute) => rute.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final tab = context.select<NavigasiProvider, TabUtama>((n) => n.tab);
    final belum = context.select<BelanjaProvider, int>((b) => b.jumlahBelum);

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: NavigationBar(
        selectedIndex: tab.index,
        onDestinationSelected: (i) => buka(context, TabUtama.values[i]),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Jelajah',
          ),
          const NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Cari Bahan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Tersimpan',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: belum,
              isLabelVisible: belum > 0,
              child: Icon(
                tab == TabUtama.belanja
                    ? Icons.shopping_cart
                    : Icons.shopping_cart_outlined,
              ),
            ),
            label: 'Belanja',
          ),
        ],
      ),
    );
  }
}
