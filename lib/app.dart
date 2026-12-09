import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'providers/belanja_provider.dart';
import 'providers/navigasi_provider.dart';
import 'providers/pengaturan_provider.dart';
import 'providers/resep_provider.dart';
import 'providers/sesi_provider.dart';
import 'routes/rute.dart';
import 'services/auth_service.dart';
import 'services/belanja_service.dart';
import 'services/pengaturan_service.dart';
import 'services/resep_bawaan_service.dart';
import 'services/resep_repository.dart';
import 'services/wikibuku_service.dart';
import 'theme/tema.dart';

/// Widget akar. Semua service diterima lewat constructor agar pengujian bisa
/// menggantinya dengan versi tiruan.
class AplikasiResep extends StatelessWidget {
  const AplikasiResep({
    super.key,
    required this.authService,
    required this.resepRepository,
    required this.belanjaService,
    required this.pengaturanService,
    required this.wikibukuService,
  });

  final AuthService authService;
  final ResepRepository resepRepository;
  final BelanjaService belanjaService;
  final PengaturanService pengaturanService;
  final WikibukuService wikibukuService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: wikibukuService),
        ChangeNotifierProvider(
          create: (_) => PengaturanProvider(pengaturanService),
        ),
        ChangeNotifierProvider(create: (_) => SesiProvider(authService)),
        // Data resep mengikuti pengguna yang sedang masuk.
        ChangeNotifierProxyProvider<SesiProvider, ResepProvider>(
          create: (_) =>
              ResepProvider(resepRepository, const ResepBawaanService()),
          update: (_, sesi, resep) => resep!..gantiPengguna(sesi.uid),
        ),
        ChangeNotifierProxyProvider<SesiProvider, BelanjaProvider>(
          create: (_) => BelanjaProvider(belanjaService),
          update: (_, sesi, belanja) => belanja!..gantiPengguna(sesi.uid),
        ),
        // Setelah berganti akun, aplikasi mulai lagi dari tab pertama.
        ChangeNotifierProxyProvider<SesiProvider, NavigasiProvider>(
          create: (_) => NavigasiProvider(),
          update: (_, sesi, navigasi) => navigasi!..gantiPengguna(sesi.uid),
        ),
      ],
      child: Builder(
        builder: (context) => MaterialApp(
          title: 'Resep Nusantara',
          debugShowCheckedModeBanner: false,
          // Label bawaan Flutter (Kembali, Salin, Tempel) ikut berbahasa Indonesia.
          locale: const Locale('id'),
          supportedLocales: const [Locale('id')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: temaTerang(),
          darkTheme: temaGelap(),
          themeMode: context.select<PengaturanProvider, ThemeMode>(
            (p) => p.modeTema,
          ),
          initialRoute: Rute.gerbang,
          routes: daftarRute,
        ),
      ),
    );
  }
}
