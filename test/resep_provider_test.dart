import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resep_nusantara/models/kategori.dart';
import 'package:resep_nusantara/providers/resep_provider.dart';
import 'package:resep_nusantara/services/database_helper.dart';
import 'package:resep_nusantara/services/resep_bawaan_service.dart';
import 'package:resep_nusantara/services/resep_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'bantuan/tiruan.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfiNoIsolate;

  late CloudTiruan cloud;
  late DatabaseHelper db;
  late ResepProvider provider;

  Future<ResepProvider> buka(String uid) async {
    final p = ResepProvider(
      ResepRepository(db, cloud),
      const ResepBawaanService(),
    )..gantiPengguna(uid);
    while (p.sedangMemuat) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    await p.sinkronkan();
    return p;
  }

  setUp(() async {
    cloud = CloudTiruan();
    db = DatabaseHelper(pathKhusus: inMemoryDatabasePath);
    provider = await buka('u1');
  });

  tearDown(() => db.tutup());

  test('resep bawaan lengkap dan tidak bisa diubah', () {
    expect(provider.semua, hasLength(36));
    for (final k in daftarKategori) {
      expect(provider.semua.where((r) => r.kategori == k.nama), hasLength(6));
    }
    for (final r in provider.semua) {
      expect(r.bisaDiubah, isFalse);
      expect(r.bahan.length, greaterThan(3), reason: r.judul);
      expect(r.langkah.length, greaterThan(2), reason: r.judul);
      expect(r.waktuMenit, greaterThan(0), reason: r.judul);
    }
  });

  test('setiap resep bawaan punya foto sendiri dan sumber fotonya', () async {
    final atribusi = jsonDecode(
      await rootBundle.loadString('assets/data/atribusi_foto.json'),
    ) as List;
    final foto = provider.semua.map((r) => r.gambar).toSet();
    expect(foto, hasLength(provider.semua.length));
    expect(atribusi.map((a) => (a as Map)['berkas']).toSet(), foto);
    for (final berkas in foto) {
      expect((await rootBundle.load(berkas)).lengthInBytes, greaterThan(0));
    }
  });

  test('tambah, ubah, dan hapus sampai ke cloud', () async {
    await provider.simpanResep(contohResep('a'));
    await provider.sinkronkan();
    expect(cloud.resep.keys, ['a']);

    await provider.simpanResep(contohResep('a', judul: 'Lodeh', waktu: 2));
    await provider.sinkronkan();
    expect(cloud.resep['a']!.judul, 'Lodeh');
    expect(provider.milikSaya.single.judul, 'Lodeh');

    await provider.hapusResep('a');
    await provider.sinkronkan();
    expect(cloud.resep, isEmpty);
    expect(provider.milikSaya, isEmpty);
  });

  test('perubahan saat luring tersimpan lalu terkirim saat daring', () async {
    cloud.luring = true;
    await provider.simpanResep(contohResep('a'));
    await provider.balikFavorit('bawaan-rendang');
    await provider.sinkronkan();
    expect(provider.statusSinkron, StatusSinkron.gagal);
    expect(provider.milikSaya, hasLength(1));

    // Aplikasi ditutup lalu dibuka lagi, masih luring.
    final dibukaLagi = await buka('u1');
    expect(dibukaLagi.milikSaya.single.id, 'a');
    expect(dibukaLagi.adalahFavorit('bawaan-rendang'), isTrue);

    cloud.luring = false;
    await dibukaLagi.sinkronkan();
    expect(dibukaLagi.statusSinkron, StatusSinkron.diam);
    expect(cloud.resep.keys, ['a']);
    expect(cloud.simpanan.keys, ['bawaan-rendang']);
  });

  test('penghapusan saat luring tidak muncul lagi setelah sinkron', () async {
    await provider.simpanResep(contohResep('a'));
    await provider.sinkronkan();
    cloud.luring = true;
    await provider.hapusResep('a');
    await provider.sinkronkan();
    expect(provider.milikSaya, isEmpty);

    cloud.luring = false;
    await provider.sinkronkan();
    expect(provider.milikSaya, isEmpty);
    expect(cloud.resep, isEmpty);
  });

  test('data dari ponsel lain ikut terunduh', () async {
    cloud.resep['b'] = contohResep('b');
    await provider.sinkronkan();
    expect(provider.cariId('b'), isNotNull);

    cloud.resep.clear();
    await provider.sinkronkan();
    expect(provider.cariId('b'), isNull);
  });

  test('favorit dan catatan tidak saling menimpa', () async {
    await provider.simpanCatatan('bawaan-rendang', ' kurangi cabai ');
    await provider.balikFavorit('bawaan-rendang');
    expect(provider.catatanUntuk('bawaan-rendang'), 'kurangi cabai');
    expect(provider.favorit.single.id, 'bawaan-rendang');

    await provider.balikFavorit('bawaan-rendang');
    await provider.simpanCatatan('bawaan-rendang', '');
    await provider.sinkronkan();
    expect(cloud.simpanan, isEmpty);
  });

  test('data akun lain tidak ikut terlihat', () async {
    cloud.luring = true;
    await provider.simpanResep(contohResep('a'));
    final lain = await buka('u2');
    expect(lain.milikSaya, isEmpty);
  });
}
