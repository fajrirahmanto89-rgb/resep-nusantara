import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/profil_pengguna.dart';
import '../providers/sesi_provider.dart';
import '../routes/rute.dart';

/// Drawer di beranda untuk berpindah ke halaman utama lainnya.
class LaciNavigasi extends StatelessWidget {
  const LaciNavigasi({super.key});

  static const _menu = [
    (Icons.menu_book_outlined, 'Resep saya', Rute.resepSaya),
    (Icons.favorite_outline, 'Favorit', Rute.favorit),
    (Icons.travel_explore, 'Jelajah Wikibuku', Rute.jelajah),
    (Icons.person_outline, 'Profil', Rute.profil),
    (Icons.tune, 'Pengaturan', Rute.pengaturan),
    (Icons.info_outline, 'Tentang aplikasi', Rute.tentang),
  ];

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    final profil = context.select<SesiProvider, ProfilPengguna?>(
      (s) => s.profil,
    );

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF17503A)),
            accountName: Text(
              profil?.nama ?? '',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            accountEmail: Text(
              profil?.email ?? '',
              style: const TextStyle(color: Colors.white),
            ),
            currentAccountPicture: AvatarInisial(nama: profil?.nama ?? ''),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Beranda'),
            selected: true,
            selectedTileColor: skema.secondaryContainer,
            selectedColor: skema.onSecondaryContainer,
            onTap: () => Navigator.pop(context),
          ),
          for (final (ikon, label, rute) in _menu)
            ListTile(
              leading: Icon(ikon),
              title: Text(label),
              onTap: () => Navigator.popAndPushNamed(context, rute),
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Keluar'),
            onTap: () {
              // Gerbang otomatis menampilkan halaman login setelah keluar.
              Navigator.pop(context);
              context.read<SesiProvider>().keluar();
            },
          ),
        ],
      ),
    );
  }
}

/// Lingkaran berisi huruf pertama nama pengguna.
class AvatarInisial extends StatelessWidget {
  const AvatarInisial({super.key, required this.nama, this.radius = 36});

  final String nama;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: radius,
      backgroundColor: skema.tertiary,
      child: Text(
        nama.isEmpty ? '?' : nama.characters.first.toUpperCase(),
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontSize: radius * 0.85,
          fontWeight: FontWeight.w700,
          color: skema.onTertiary,
        ),
      ),
    );
  }
}
