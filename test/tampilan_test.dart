import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:resep_nusantara/app.dart';
import 'package:resep_nusantara/models/profil_pengguna.dart';
import 'package:resep_nusantara/models/resep.dart';
import 'package:resep_nusantara/routes/rute.dart';
import 'package:resep_nusantara/screens/halaman_catatan.dart';
import 'package:resep_nusantara/screens/halaman_mode_masak.dart';
import 'package:resep_nusantara/services/belanja_service.dart';
import 'package:resep_nusantara/services/database_helper.dart';
import 'package:resep_nusantara/services/pengaturan_service.dart';
import 'package:resep_nusantara/services/resep_repository.dart';
import 'package:resep_nusantara/services/wikibuku_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'bantuan/tiruan.dart';

/// Pengujian ini otomatis gagal bila ada widget yang overflow.
void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfiNoIsolate;

  late CloudTiruan cloud;

  // Font asli dimuat supaya lebar teks sama dengan di ponsel.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await (FontLoader(
      'PlusJakartaSans',
    )..addFont(rootBundle.load('assets/fonts/PlusJakartaSans.ttf'))).load();
  });

  Future<void> tunggu(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> bukaAplikasi(
    WidgetTester tester, {
    ProfilPengguna? pengguna = AuthTiruan.penguji,
    Size ukuran = const Size(390, 844),
    double skalaTeks = 1,
    Map<String, Object> pengaturan = const {},
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = ukuran;
    tester.platformDispatcher.textScaleFactorTestValue = skalaTeks;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    // Aset yang di-cache oleh tes sebelumnya terikat pada zona waktu tiruannya.
    rootBundle.clear();
    SharedPreferences.setMockInitialValues(pengaturan);
    cloud = CloudTiruan()..resep['a'] = contohResep('a');
    final db = DatabaseHelper(pathKhusus: inMemoryDatabasePath);

    await tester.pumpWidget(
      AplikasiResep(
        authService: AuthTiruan(awal: pengguna),
        resepRepository: ResepRepository(db, cloud),
        belanjaService: BelanjaService(db),
        pengaturanService: PengaturanService(
          await SharedPreferences.getInstance(),
        ),
        wikibukuService: WikibukuService(
          client: clientTiruan(
            (_) async => http.Response(
              jsonEncode({
                'query': {
                  'pages': [
                    halamanWiki(
                      9,
                      'Cucur',
                      '==Bahan==\n* tepung\n* gula\n==Cara membuat==\n# Goreng.',
                    ),
                  ],
                },
              }),
              200,
            ),
          ),
        ),
      ),
    );
    await tunggu(tester);
  }

  NavigatorState navigator(WidgetTester tester) =>
      tester.state<NavigatorState>(find.byType(Navigator).first);

  final halaman = <String, Object?>{
    Rute.registrasi: null,
    Rute.kategori: 'Lauk',
    Rute.detail: 'bawaan-soto-ayam',
    Rute.form: null,
    Rute.catatan: const ArgumenCatatan(judulResep: 'Rawon', catatan: 'x'),
    Rute.resepSaya: null,
    Rute.wilayah: 'Bali & Nusa Tenggara',
    Rute.modeMasak: ArgumenMasak(resep: contohResep('m'), faktor: 1.5),
    Rute.jelajah: null,
    Rute.detailWikibuku: contohResep('w'),
    Rute.profil: null,
    Rute.ubahProfil: null,
    Rute.pengaturan: null,
    Rute.tentang: null,
  };

  for (final (nama, ukuran, skala, grid) in [
    ('ponsel kecil, huruf besar', const Size(320, 568), 1.4, true),
    ('ponsel kecil, mode daftar', const Size(320, 568), 1.4, false),
    ('ponsel umum', const Size(390, 844), 1.0, true),
    ('mendatar', const Size(844, 390), 1.0, true),
  ]) {
    testWidgets('semua halaman tidak overflow: $nama', (tester) async {
      await bukaAplikasi(
        tester,
        ukuran: ukuran,
        skalaTeks: skala,
        pengaturan: {'tampilan_grid': grid, 'skala_teks': 1.5},
      );
      expect(find.text('Resep Nusantara'), findsOneWidget);

      tester.state<ScaffoldState>(find.byType(Scaffold).first).openEndDrawer();
      await tunggu(tester);
      expect(find.text('Jelajah Wikibuku'), findsOneWidget);
      navigator(tester).pop();
      await tunggu(tester);

      for (final tab in ['Cari Bahan', 'Tersimpan', 'Belanja', 'Jelajah']) {
        await tester.tap(find.text(tab));
        await tunggu(tester);
        expect(tester.takeException(), isNull, reason: tab);
        if (tab == 'Cari Bahan') {
          await tester.tap(find.textContaining('Ayam').first);
          await tunggu(tester);
          await tester.drag(
            find.text('Punya Bahan Apa?'),
            const Offset(0, -500),
          );
          await tunggu(tester);
          expect(find.textContaining('Cocok'), findsWidgets);
          expect(tester.takeException(), isNull, reason: 'hasil cocok');
        }
      }

      for (final MapEntry(key: rute, value: argumen) in halaman.entries) {
        navigator(tester).pushNamed(rute, arguments: argumen);
        await tunggu(tester);
        expect(tester.takeException(), isNull, reason: rute);
        final gulir = find.byType(Scrollable);
        if (gulir.evaluate().isNotEmpty) {
          await tester.drag(
            gulir.last,
            const Offset(0, -900),
            warnIfMissed: false,
          );
        }
        await tunggu(tester);
        expect(tester.takeException(), isNull, reason: '$rute digulir');
        navigator(tester).pop();
        await tunggu(tester);
      }
    });
  }

  testWidgets('login: validasi, masuk ke beranda, lalu keluar', (tester) async {
    await bukaAplikasi(tester, pengguna: null, ukuran: const Size(320, 640));

    Future<void> tekan(Finder tombol) async {
      await tester.ensureVisible(tombol);
      await tester.tap(tombol);
      await tunggu(tester);
    }

    await tekan(find.text('Masuk'));
    expect(find.text('Email belum diisi'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'penguji@contoh.test',
    );
    await tester.enterText(find.byKey(const Key('login_sandi')), 'rahasia123');
    await tekan(find.text('Masuk'));
    expect(find.text('Pilihan hari ini'), findsOneWidget);

    tester.state<ScaffoldState>(find.byType(Scaffold).first).openEndDrawer();
    await tunggu(tester);
    await tekan(find.text('Keluar'));
    expect(find.text('Buat akun baru'), findsOneWidget);
  });

  testWidgets('formulir menolak isian kosong lalu menyimpan resep', (
    tester,
  ) async {
    await bukaAplikasi(tester, ukuran: const Size(390, 1800));
    await tester.tap(find.text('Tulis resep'));
    await tunggu(tester);

    await tester.tap(find.text('Simpan resep'));
    await tunggu(tester);
    expect(find.text('Nama masakan belum diisi'), findsOneWidget);
    expect(find.text('Pilih satu kategori'), findsOneWidget);

    Future<void> isi(String kunci, String teks) =>
        tester.enterText(find.byKey(Key(kunci)), teks);
    await isi('form_judul', 'Tempe Bacem');
    await isi('form_waktu', '60');
    await isi('form_porsi', '4');
    await isi('form_bahan', 'tempe\ngula merah');
    await isi('form_langkah', 'Ungkep.\nGoreng.');
    await tester.tap(find.byKey(const Key('form_kategori')));
    await tunggu(tester);
    await tester.tap(find.text('Lauk').last);
    await tunggu(tester);
    await tester.tap(find.text('Simpan resep'));
    await tunggu(tester);

    expect(find.text('Tempe Bacem ditambahkan'), findsOneWidget);
    expect(cloud.resep.values.map((r) => r.judul), contains('Tempe Bacem'));
  });

  testWidgets('resep Wikibuku bisa disimpan ke Resep saya', (tester) async {
    await bukaAplikasi(tester);
    navigator(tester).pushNamed(Rute.jelajah);
    await tunggu(tester);
    await tester.tap(find.text('Cucur'));
    await tunggu(tester);
    await tester.tap(find.text('Simpan ke Resep saya'));
    await tunggu(tester);
    expect(find.text('Buka di Resep saya'), findsOneWidget);
    expect(cloud.resep.keys, contains('wiki-9'));
  });

  testWidgets('tanggal lahir dipilih lewat kalender lalu tampil di profil', (
    tester,
  ) async {
    await bukaAplikasi(tester);
    navigator(tester).pushNamed(Rute.profil);
    await tunggu(tester);
    await tester.tap(find.text('Ubah profil'));
    await tunggu(tester);
    await tester.tap(find.byKey(const Key('profil_tanggal')));
    await tunggu(tester);
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('17'));
    final label = MaterialLocalizations.of(
      tester.element(find.byType(DatePickerDialog)),
    ).okButtonLabel;
    await tester.tap(find.text(label));
    await tunggu(tester);
    await tester.tap(find.text('Simpan profil'));
    await tunggu(tester);
    final tahun = DateTime.now().year - 20;
    expect(find.text('Lahir 17 Januari $tahun'), findsOneWidget);
  });

  testWidgets('porsi mengubah takaran, lalu bahan masuk daftar belanja', (
    tester,
  ) async {
    await bukaAplikasi(tester, ukuran: const Size(390, 1800));
    navigator(tester).pushNamed(Rute.detail, arguments: 'bawaan-wedang-jahe');
    await tunggu(tester);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byTooltip('Tambah porsi'));
      await tester.pump();
    }
    expect(find.text('8 Porsi'), findsOneWidget);
    expect(find.text('4 batang serai, memarkan'), findsOneWidget);

    // Bahan yang dicentang sudah ada di dapur, jadi tidak ikut dibeli.
    await tester.tap(find.text('2 liter air'));
    await tester.pump();
    await tester.tap(find.byTooltip('Tambah ke daftar belanja'));
    await tunggu(tester);
    expect(find.text('4 bahan masuk daftar belanja'), findsOneWidget);

    await tester.tap(find.text('Belanja'));
    await tunggu(tester);
    expect(find.text('Daftar belanja'), findsOneWidget);
    expect(find.text('200 g gula batu'), findsOneWidget);
    expect(find.text('2 liter air'), findsNothing);

    await tester.tap(find.text('200 g gula batu'));
    await tunggu(tester);
    await tester.tap(find.byTooltip('Hapus yang sudah dibeli'));
    await tunggu(tester);
    expect(find.text('200 g gula batu'), findsNothing);
    expect(find.text('4 batang serai, memarkan'), findsOneWidget);
  });

  testWidgets('mode masak berpindah langkah dan menjalankan timer', (
    tester,
  ) async {
    await bukaAplikasi(tester);
    navigator(tester).pushNamed(
      Rute.modeMasak,
      arguments: ArgumenMasak(
        resep: Resep(
          id: 'm',
          judul: 'Uji',
          kategori: 'Lauk',
          bahan: const ['1 butir telur'],
          langkah: const ['Isi:', 'Kocok telur.', 'Kukus 45 menit.'],
          diperbarui: DateTime(2026),
        ),
      ),
    );
    await tunggu(tester);
    expect(find.text('Langkah 1 dari 2'), findsOneWidget);
    expect(find.text('05:00'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tunggu(tester);
    expect(find.text('45:00'), findsOneWidget);

    await tester.tap(find.text('Mulai'));
    await tunggu(tester);
    expect(find.text('Jeda'), findsOneWidget);

    // Timer yang berjalan tidak diganti saat kembali ke langkah lain.
    await tester.tap(find.text('Mundur'));
    await tunggu(tester);
    expect(find.text('Timer langkah 2'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tunggu(tester);
    await tester.tap(find.text('Selesai'));
    await tunggu(tester);
    expect(find.text('Uji selesai. Selamat menikmati!'), findsOneWidget);
  });

  testWidgets('tombol kembali dari tab lain menuju Jelajah', (tester) async {
    await bukaAplikasi(tester);
    await tester.tap(find.text('Belanja'));
    await tunggu(tester);
    await tester.binding.handlePopRoute();
    await tunggu(tester);
    expect(find.text('Pilihan hari ini'), findsOneWidget);
  });
}
