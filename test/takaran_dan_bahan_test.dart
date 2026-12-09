import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:resep_nusantara/models/resep.dart';
import 'package:resep_nusantara/models/wilayah.dart';
import 'package:resep_nusantara/services/belanja_service.dart';
import 'package:resep_nusantara/services/database_helper.dart';
import 'package:resep_nusantara/utils/pencocok_bahan.dart';
import 'package:resep_nusantara/utils/takaran.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'bantuan/tiruan.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  final bawaan = [
    for (final json in jsonDecode(
      File('assets/data/resep_bawaan.json').readAsStringSync(),
    ) as List)
      Resep.fromJson(json as Map<String, dynamic>),
  ];

  test('takaran mengikuti porsi, angka lain dibiarkan', () {
    expect(skalakanTakaran('2 batang serai', 2), '4 batang serai');
    expect(skalakanTakaran('1/2 sdt garam', 2), '1 sdt garam');
    expect(skalakanTakaran('1 sdt garam', 0.5), '1/2 sdt garam');
    expect(skalakanTakaran('1 1/2 sdt garam', 2), '3 sdt garam');
    expect(skalakanTakaran('2-3 buah cabai', 2), '4-6 buah cabai');
    expect(
      skalakanTakaran('4 lembar daun jeruk', 4 / 3),
      '5 lembar daun jeruk',
    );
    expect(skalakanTakaran('2 batang serai', 4 / 3), '2,5 batang serai');
    expect(skalakanTakaran('1/2 butir kelapa', 0.5), '1/4 butir kelapa');
    expect(skalakanTakaran('2 liter air', 4 / 3), '2,7 liter air');
    expect(
      skalakanTakaran('Bawang merah, 6 butir', 2),
      'Bawang merah, 12 butir',
    );
    expect(skalakanTakaran('1½ sdt garam', 2), '3 sdt garam');
    expect(skalakanTakaran('175 g gula', 1.5), '263 g gula');
    expect(
      skalakanTakaran('1,5 liter santan dari 3 butir kelapa', 2),
      '3 liter santan dari 6 butir kelapa',
    );
    expect(
      skalakanTakaran('150 g kacang panjang, potong 4 cm', 2),
      '300 g kacang panjang, potong 4 cm',
    );
    expect(skalakanTakaran('Garam secukupnya', 3), 'Garam secukupnya');
  });

  test('durasi dibaca dari kalimat langkah', () {
    expect(durasiLangkah('Kukus 45 menit.'), const Duration(minutes: 45));
    expect(
      durasiLangkah('Kukus lagi 30 sampai 40 menit.'),
      const Duration(minutes: 30),
    );
    expect(
      durasiLangkah('Masak sekitar 1,5 jam.'),
      const Duration(minutes: 90),
    );
    expect(durasiLangkah('Potong 4 cm.'), isNull);
  });

  test('pencocokan bahan membedakan bahan yang namanya mirip', () {
    Resep dengan(String bahan) => Resep(
      id: bahan,
      judul: bahan,
      kategori: 'Lauk',
      bahan: [bahan],
      langkah: const ['Masak.'],
      diperbarui: DateTime(2026),
    );
    expect(memakaiBahan(dengan('500 g beras'), 'beras'), isTrue);
    expect(memakaiBahan(dengan('500 g tepung beras'), 'beras'), isFalse);
    expect(memakaiBahan(dengan('4 lembar daun jeruk'), 'jeruk'), isFalse);
    expect(memakaiBahan(dengan('1 sdm air jeruk nipis'), 'jeruk'), isTrue);
    expect(memakaiBahan(dengan('Bumbu kacang:'), 'kacang'), isFalse);
  });

  test('resep bawaan diurutkan dari yang paling cocok', () {
    final hasil = cocokkanBahan(bawaan, {'ayam', 'santan', 'serai'});
    expect(hasil.first.persen, 100);
    expect(
      hasil.where((h) => h.persen == 100).map((h) => h.resep.judul),
      containsAll(['Opor Ayam', 'Lemper Ayam']),
    );
    for (var i = 1; i < hasil.length; i++) {
      expect(hasil[i].persen, lessThanOrEqualTo(hasil[i - 1].persen));
    }
    expect(cocokkanBahan(bawaan, {}), isEmpty);
  });

  test('semua wilayah punya resep bawaan', () {
    final terisi = {for (final r in bawaan) wilayahDari(r.daerah)};
    expect(terisi, containsAll(daftarWilayah.keys));
    expect(wilayahDari('Balikpapan'), 'Kalimantan');
    expect(wilayahDari(''), isNull);
    expect(
      [
        for (final r in bawaan)
          if (wilayahDari(r.daerah) == null) r.daerah,
      ],
      ['Berbagai daerah'],
    );
  });

  test(
    'basis data versi 1 mendapat tabel belanja tanpa kehilangan resep',
    () async {
      final folder = await Directory.systemTemp.createTemp('resep_uji');
      addTearDown(() => folder.delete(recursive: true));
      final path = '${folder.path}/lama.db';

      // Meniru ponsel yang masih memakai aplikasi versi sebelumnya.
      final baru = DatabaseHelper(pathKhusus: path);
      final db = await baru.database;
      await db.insert('resep', {...contohResep('a').toBarisDb(), 'uid': 'u1'});
      await db.execute('DROP TABLE belanja');
      await db.setVersion(1);
      await baru.tutup();

      final helper = DatabaseHelper(pathKhusus: path);
      final belanja = BelanjaService(helper);
      await belanja.tambah('u1', 'telur');
      expect((await belanja.ambil('u1')).single.nama, 'telur');
      expect(await belanja.ambil('u2'), isEmpty);
      expect(await (await helper.database).query('resep'), hasLength(1));

      // Menambahkan resep yang sama lagi tidak membuat isinya ganda.
      await belanja.gantiDariResep('u1', 'Opor', ['1 ekor ayam']);
      await belanja.gantiDariResep('u1', 'Opor', ['2 ekor ayam']);
      expect((await belanja.ambil('u1')).map((i) => i.nama), [
        'telur',
        '2 ekor ayam',
      ]);
      await helper.tutup();
    },
  );
}
