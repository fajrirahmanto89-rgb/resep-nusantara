import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:resep_nusantara/services/api_exception.dart';
import 'package:resep_nusantara/services/wikibuku_service.dart';
import 'package:resep_nusantara/utils/pengurai_wikitext.dart';

import 'bantuan/tiruan.dart';

const _cireng =
    '''
{{penganan|Cireng}}
[[Berkas:Cireng indonesian snack.jpg|jmpl|Cireng [[resep:aci|aci]]]]
'''
    """'''[http://contoh.com/ Cireng]''' adalah makanan khas [[w:Sunda|Sunda]].

== Bahan ==
*100 g tepung kanji
*1 sdt [[resep:garam|garam]]

=== Bumbu ===
*1 siung bawang putih

== Cara membuat ==
*Aduk tepung dengan air.
*Goreng hingga kering.

== Pranala Luar ==
* [https://contoh.com Resep lain]
[[Kategori:Resep dari Indonesia]]
""";

void main() {
  group('Pengurai wikitext', () {
    test('memisahkan deskripsi, bahan, dan langkah', () {
      final isi = uraiWikitext(_cireng);
      expect(isi.deskripsi, 'Cireng adalah makanan khas Sunda.');
      expect(isi.bahan, [
        '100 g tepung kanji',
        '1 sdt garam',
        'Bumbu:',
        '1 siung bawang putih',
      ]);
      expect(isi.langkah, ['Aduk tepung dengan air.', 'Goreng hingga kering.']);
    });

    test('mengenali judul tebal dan langkah bernomor tanpa judul', () {
      final isi = uraiWikitext(
        "'''Bahan'''\n* tahu\n* telur\n# Kocok.\n# Goreng.",
      );
      expect(isi.bahan, ['tahu', 'telur']);
      expect(isi.langkah, ['Kocok.', 'Goreng.']);
    });

    test('menghasilkan URL foto dan tautan HTTPS', () {
      final resep = resepDariHalamanWiki(halamanWiki(7, 'Cireng', _cireng))!;
      expect(resep.id, 'wiki-7');
      expect(
        resep.gambar,
        startsWith(
          'https://commons.wikimedia.org/wiki/Special:FilePath/Cireng',
        ),
      );
      expect(resep.tautanSumber, 'https://id.wikibooks.org/wiki/Resep:Cireng');
    });

    test('melewati halaman yang dikecualikan atau tidak lengkap', () {
      expect(resepDariHalamanWiki(halamanWiki(1, 'Kari penyu', _cireng)), null);
      expect(resepDariHalamanWiki(halamanWiki(2, 'Rintisan', 'Kosong')), null);
    });

    test('kategori ditebak per kata, bukan potongan kata', () {
      expect(tebakKategori('Sate ayam'), 'Lauk');
      expect(tebakKategori('Nasi goreng pete'), 'Nasi & Mi');
      expect(tebakKategori('Kue lapis'), 'Jajanan');
    });
  });

  group('WikibukuService', () {
    http.Response jawab(Object isi) =>
        http.Response.bytes(utf8.encode(jsonEncode(isi)), 200);

    test('mengikuti halaman lanjutan dan menyimpan hasil di memori', () async {
      final permintaan = <Uri>[];
      final service = WikibukuService(
        client: clientTiruan((req) async {
          permintaan.add(req.url);
          final lanjutan = req.url.queryParameters['gcmcontinue'] != null;
          return jawab({
            if (!lanjutan) 'continue': {'gcmcontinue': 'p2', 'continue': '-||'},
            'query': {
              'pages': [
                lanjutan
                    ? halamanWiki(2, 'Cenil', _cireng)
                    : halamanWiki(1, 'Cireng', _cireng),
              ],
            },
          });
        }),
      );

      final hasil = await service.ambilResep();
      expect(hasil.map((r) => r.judul), ['Cenil', 'Cireng']);
      expect(permintaan.every((u) => u.scheme == 'https'), isTrue);

      await service.ambilResep();
      expect(permintaan, hasLength(2));
      await service.ambilResep(paksa: true);
      expect(permintaan, hasLength(4));
    });

    Future<void> harusGagal(
      Future<http.Response> Function(http.Request) aksi,
      String potongan,
    ) => expectLater(
      WikibukuService(client: clientTiruan(aksi)).ambilResep(),
      throwsA(
        isA<ApiException>().having((e) => e.pesan, 'pesan', contains(potongan)),
      ),
    );

    test('memberi pesan jelas untuk setiap jenis kegagalan', () async {
      await harusGagal((_) async => http.Response('', 503), '503');
      await harusGagal((_) async => http.Response('<html>', 200), 'dibaca');
      await harusGagal(
        (_) async => throw http.ClientException('putus'),
        'koneksi',
      );
    });

    testWidgets('berhenti menunggu setelah batas waktu', (tester) async {
      final service = WikibukuService(
        client: clientTiruan(
          (_) => Future.delayed(
            const Duration(minutes: 1),
            () => http.Response('{}', 200),
          ),
        ),
      );
      Object? galat;
      unawaited(
        service.ambilResep().then<void>(
          (_) {},
          onError: (Object e) {
            galat = e;
          },
        ),
      );
      await tester.pump(const Duration(seconds: 16));
      expect('$galat', contains('terlalu lama'));
      await tester.pump(const Duration(minutes: 1));
    });
  });
}
