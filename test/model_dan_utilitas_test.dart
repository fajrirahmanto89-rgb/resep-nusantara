import 'package:flutter_test/flutter_test.dart';
import 'package:resep_nusantara/models/profil_pengguna.dart';
import 'package:resep_nusantara/models/resep.dart';
import 'package:resep_nusantara/models/simpanan.dart';
import 'package:resep_nusantara/utils/format.dart';
import 'package:resep_nusantara/utils/validator.dart';

import 'bantuan/tiruan.dart';

void main() {
  group('Validator', () {
    test('email', () {
      expect(validasiEmail('budi@kampus.ac.id'), isNull);
      for (final salah in ['', 'budi', 'budi@', '@', 'a b@c.id']) {
        expect(validasiEmail(salah), isNotNull, reason: salah);
      }
    });

    test('kata sandi dan konfirmasinya', () {
      expect(validasiSandi('1234567'), isNotNull);
      expect(validasiSandi('12345678'), isNull);
      expect(validasiKonfirmasiSandi('12345678', '12345678'), isNull);
      expect(validasiKonfirmasiSandi('1234567a', '12345678'), isNotNull);
    });

    test('angka di dalam rentang', () {
      expect(validasiAngka('30', maks: 100), isNull);
      for (final salah in ['', '0', '101', 'x']) {
        expect(validasiAngka(salah, maks: 100), isNotNull, reason: salah);
      }
    });

    test('tautan foto hanya menerima HTTPS', () {
      expect(validasiUrlGambar(''), isNull);
      expect(validasiUrlGambar('https://contoh.id/a.jpg'), isNull);
      expect(validasiUrlGambar('http://contoh.id/a.jpg'), isNotNull);
      expect(validasiUrlGambar('foto.jpg'), isNotNull);
    });
  });

  test('format durasi dan pemecahan baris', () {
    expect(formatDurasi(45), '45 mnt');
    expect(formatDurasi(120), '2 jam');
    expect(formatDurasi(90), '1 jam 30 mnt');
    expect(barisKeDaftar(' garam \n\n gula\n'), ['garam', 'gula']);
  });

  test('Resep tetap sama setelah lewat Map Firestore dan baris SQLite', () {
    final asli = contohResep('a');
    expect(Resep.fromJson(asli.toMap()).toMap(), asli.toMap());
    expect(Resep.dariBarisDb(asli.toBarisDb()).toMap(), asli.toMap());
  });

  test('Resep.fromJson memberi nilai bawaan untuk kolom yang hilang', () {
    final resep = Resep.fromJson({'id': 'x', 'judul': 'Tempe'});
    expect(resep.bahan, isEmpty);
    expect(resep.waktuMenit, 0);
    expect(resep.bisaDiubah, isTrue);
  });

  test('pencarian memeriksa judul dan bahan', () {
    final resep = contohResep('a');
    expect(resep.cocokDengan('LODEH'), isTrue);
    expect(resep.cocokDengan('labu'), isTrue);
    expect(resep.cocokDengan('durian'), isFalse);
  });

  test('Simpanan membaca bool dari SQLite dan Firestore', () {
    final s = Simpanan(
      resepId: 'a',
      favorit: true,
      diperbarui: DateTime.fromMillisecondsSinceEpoch(5),
    );
    expect(Simpanan.fromJson(s.toMap()).favorit, isTrue);
    expect(Simpanan.fromJson(s.toBarisDb()).favorit, isTrue);
    expect(s.salin(favorit: false).kosong, isTrue);
  });

  test('ProfilPengguna menyimpan tanggal lahir dan menerima profil lama', () {
    final p = ProfilPengguna(
      uid: 'u',
      nama: 'Sari',
      email: 's@contoh.test',
      tanggalLahir: DateTime(2005, 8, 17),
    );
    expect(p.toMap()['tanggalLahir'], '2005-08-17');
    final dibaca = ProfilPengguna.fromJson('u', p.toMap());
    expect(formatTanggal(dibaca.tanggalLahir!), '17 Agustus 2005');
    expect(ProfilPengguna.fromJson('u', {'nama': 'A'}).tanggalLahir, isNull);
  });
}
