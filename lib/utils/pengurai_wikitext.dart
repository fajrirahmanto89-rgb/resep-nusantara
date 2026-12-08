// Wikibuku mengirim resep sebagai wikitext (teks bertanda), bukan kolom yang
// sudah terpisah. Berkas ini mengubahnya menjadi model Resep.

import '../config/api_config.dart';
import '../models/resep.dart';
import 'format.dart';

final _komentar = RegExp(r'<!--.*?-->', dotAll: true);
final _rujukan = RegExp(r'<ref[^>]*/>|<ref.*?</ref>', dotAll: true);
final _templat = RegExp(r'\{\{[^{}]*\}\}');
final _tabel = RegExp(r'\{\|.*?\|\}', dotAll: true);
final _berkas = RegExp(
  r'\[\[\s*(?:Berkas|File|Gambar|Image)\s*:\s*([^|\]]+)'
  r'(?:[^\[\]]|\[\[[^\]]*\]\])*\]\]',
  caseSensitive: false,
);
final _kategori = RegExp(
  r'\[\[\s*(?:Kategori|Category)\s*:[^\]]*\]\]',
  caseSensitive: false,
);
// Tautan ke Wikibuku bahasa lain, misalnya [[en:Cookbook:Gado-gado]].
final _antarbahasa = RegExp(
  r'^\s*\[\[[a-z]{2,3}:[^\]]*\]\]\s*$',
  multiLine: true,
);
final _tautanDalam = RegExp(r'\[\[(?:[^|\]]*\|)?([^\]]*)\]\]');
final _tautanLuar = RegExp(r'\[https?://\S+\s*([^\]]*)\]');
final _tagHtml = RegExp(r'<[^>]+>');
final _tandaHuruf = RegExp(r"'{2,}");
final _judulBagian = RegExp(r'^=+\s*(.*?)\s*=+$');
final _tebalSebaris = RegExp(r"^'''(.+?)'''\s*:?$");

final _kataAbaikan = RegExp(
  r'pranala|lihat|referensi|sumber|catatan|tips|galeri',
  caseSensitive: false,
);
final _kataLangkah = RegExp(
  r'cara|proses|langkah|pembuatan|membuat|penyajian|sajikan|menghidangkan',
  caseSensitive: false,
);
final _kataBahan = RegExp(r'bahan|bumbu', caseSensitive: false);

/// Judul yang tidak perlu ditampilkan karena halaman detail sudah punya
/// bagian "Bahan" dan "Cara membuat" sendiri.
final _judulUmum = RegExp(
  r'^(bahan([- ]bahan)?|cara (membuat(nya)?|pembuatan|memasak)|'
  r'proses( pembuatan)?|langkah([- ]langkah)?|pembuatan)[\s:]*$',
  caseSensitive: false,
);

/// Baris promosi atau rujukan yang ikut ditulis di dalam daftar langkah.
final _barisLuar = RegExp(
  r'^(lainnya di|see more|sumber)\b',
  caseSensitive: false,
);

enum _Bagian { pembuka, bahan, langkah, abaikan }

typedef IsiWikitext = ({
  String deskripsi,
  List<String> bahan,
  List<String> langkah,
});

/// Null bila halaman dikecualikan atau bahan/langkahnya tidak ditemukan.
Resep? resepDariHalamanWiki(Map<String, dynamic> halaman) {
  final judulLengkap = halaman['title'] as String;
  final judul = judulLengkap.substring(judulLengkap.indexOf(':') + 1);
  if (ApiConfig.judulDikecualikan.contains(judul)) return null;

  final revisi = halaman['revisions'] as List<dynamic>?;
  if (revisi == null || revisi.isEmpty) return null;
  final wikitext = revisi.first['slots']['main']['content'] as String;

  final isi = uraiWikitext(wikitext);
  if (isi.bahan.length < 2 || isi.langkah.isEmpty) return null;

  return Resep(
    id: 'wiki-${halaman['pageid']}',
    judul: judul,
    deskripsi: isi.deskripsi,
    kategori: tebakKategori(judul),
    gambar: _urlGambar(wikitext),
    bahan: isi.bahan,
    langkah: isi.langkah,
    sumber: SumberResep.wikibuku,
    tautanSumber: Uri.https(
      ApiConfig.host,
      '/wiki/${judulLengkap.replaceAll(' ', '_')}',
    ).toString(),
    diperbarui: DateTime.now(),
  );
}

/// Membaca wikitext baris demi baris sambil mengingat sedang di bagian mana.
IsiWikitext uraiWikitext(String wikitext) {
  var deskripsi = '';
  final bahan = <String>[];
  final langkah = <String>[];
  var bagian = _Bagian.pembuka;
  var bahanBertanda = ''; // '*' atau '#', sesuai butir bahan terakhir

  for (final barisMentah in _buangBlok(wikitext).split('\n')) {
    final baris = barisMentah.trim();
    if (baris.isEmpty) continue;

    final judul = _ambilJudul(baris);
    if (judul != null) {
      bagian = _tentukanBagian(judul, bagian);
      final subjudul = '${judul.replaceAll(RegExp(r'[\s:]+$'), '')}:';
      if (!_judulUmum.hasMatch(judul)) {
        if (bagian == _Bagian.bahan) bahan.add(subjudul);
        if (bagian == _Bagian.langkah) langkah.add(subjudul);
      }
      continue;
    }

    final berbutir = RegExp(r'^[*#:;]').hasMatch(baris);
    final teks = _bersihkan(baris.replaceFirst(RegExp(r'^[*#:;\s]+'), ''));
    if (teks.isEmpty || _barisLuar.hasMatch(teks)) continue;
    if (_judulUmum.hasMatch(teks)) {
      // Judul yang ditulis sebagai butir, misalnya "* Cara membuat".
      bagian = _tentukanBagian(teks, bagian);
      continue;
    }

    // Sebagian halaman menulis langkah sebagai daftar bernomor tanpa judul.
    if (bagian == _Bagian.bahan &&
        bahanBertanda == '*' &&
        baris.startsWith('#')) {
      bagian = _Bagian.langkah;
    }

    switch (bagian) {
      case _Bagian.pembuka when berbutir:
        bagian = _Bagian.bahan;
        bahanBertanda = baris[0];
        bahan.add(teks);
      case _Bagian.pembuka:
        // Potongan sangat pendek biasanya sisa templat, bukan deskripsi.
        if (deskripsi.isEmpty && teks.length > 20) deskripsi = teks;
      case _Bagian.bahan:
        if (berbutir) {
          bahanBertanda = baris[0];
          bahan.add(teks);
        }
      case _Bagian.langkah:
        langkah.add(teks);
      case _Bagian.abaikan:
        break;
    }
  }

  return (
    deskripsi: deskripsi,
    bahan: _buangSubjudulKosong(bahan),
    langkah: _buangSubjudulKosong(langkah),
  );
}

/// Wikibuku tidak memakai kategori aplikasi ini, jadi ditebak dari judulnya.
String tebakKategori(String judul) {
  const petunjuk = {
    'Sup & Soto': 'soto sup sop rawon garang bakso',
    'Nasi & Mi': 'nasi mi mie bubur lontong arem-arem ketupat',
    'Sayuran': 'sayur gado-gado pecel karedok urap ulukutek',
    'Minuman': 'es wedang bajigur bandrek jus',
    'Lauk':
        'rendang sate pepes ayam ikan gulai kari daging perkedel mendol '
        'kagape sambal tempe telur opor semur',
  };
  final kataJudul = judul.toLowerCase().split(' ');
  for (final MapEntry(key: kategori, value: kata) in petunjuk.entries) {
    if (kata.split(' ').any(kataJudul.contains)) return kategori;
  }
  return 'Jajanan';
}

String _urlGambar(String wikitext) {
  final nama = _berkas.firstMatch(wikitext)?.group(1)?.trim();
  if (nama == null) return '';
  return Uri.https(ApiConfig.hostGambar, '/wiki/Special:FilePath/$nama', {
    'width': '500',
  }).toString();
}

String _buangBlok(String teks) {
  var hasil = teks.replaceAll(_komentar, '').replaceAll(_rujukan, '');
  // Templat dapat bersarang: buang dari yang terdalam sampai habis.
  while (_templat.hasMatch(hasil)) {
    hasil = hasil.replaceAll(_templat, '');
  }
  return hasil
      .replaceAll(_tabel, '')
      .replaceAll(_berkas, '')
      .replaceAll(_kategori, '')
      .replaceAll(_antarbahasa, '')
      .replaceAll(RegExp(r'<br\s*/?>'), '\n');
}

String _bersihkan(String teks) => teks
    .replaceAllMapped(_tautanDalam, (m) => m[1]!)
    .replaceAllMapped(_tautanLuar, (m) => m[1]!)
    .replaceAll(_tagHtml, '')
    .replaceAll(_tandaHuruf, '')
    .replaceAll(RegExp(r'&nbsp;|\|'), ' ')
    // Karakter rusak sisa pengodean lama di beberapa halaman.
    .replaceAll(RegExp('[�\u0080-\u009F]'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

String? _ambilJudul(String baris) {
  final cocok =
      _judulBagian.firstMatch(baris) ?? _tebalSebaris.firstMatch(baris);
  if (cocok != null) return _bersihkan(cocok[1]!);

  // Contoh: "Bahan:" atau "Cara membuat :" tanpa tanda apa pun.
  final polos = _bersihkan(baris);
  final miripJudul =
      !RegExp(r'^[*#]').hasMatch(baris) &&
      adalahSubjudul(polos) &&
      polos.length < 40;
  return miripJudul ? polos : null;
}

_Bagian _tentukanBagian(String judul, _Bagian sekarang) {
  if (_kataAbaikan.hasMatch(judul)) return _Bagian.abaikan;
  // "Bahan untuk membuat klepon" tetap bagian bahan.
  if (judul.toLowerCase().startsWith('bahan')) return _Bagian.bahan;
  if (_kataLangkah.hasMatch(judul)) return _Bagian.langkah;
  if (_kataBahan.hasMatch(judul)) return _Bagian.bahan;
  return sekarang; // subjudul seperti "Kulit" mengikuti bagian induknya
}

List<String> _buangSubjudulKosong(List<String> daftar) => [
  for (var i = 0; i < daftar.length; i++)
    if (!adalahSubjudul(daftar[i]) ||
        (i + 1 < daftar.length && !adalahSubjudul(daftar[i + 1])))
      daftar[i],
];
