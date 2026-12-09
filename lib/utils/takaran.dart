/// Angka di resep: "2", "1,5", "1/2", atau "1 1/2".
const _angka = r'\d+ \d+/\d+|\d+/\d+|\d+(?:[.,]\d+)?';

const _satuanHitung =
    'butir|buah|lembar|batang|siung|ekor|keping|tusuk|potong|ikat';
const _satuanUkur = 'kg|g|gr|gram|liter|ml|sdm|sdt|gelas';

/// Yang dianggap takaran: angka di awal baris, rentang ("2-3 butir"), dan
/// angka yang diikuti satuan ("santan dari 3 butir kelapa"). Angka lain,
/// seperti "potong 4 cm" atau "rendam 2 jam", dibiarkan.
final _polaTakaran = RegExp(
  '^(?:$_angka)'
  '|(?<=^(?:$_angka) ?- ?)(?:$_angka)'
  '|(?<![\\d/,.])(?:$_angka)(?= (?:$_satuanHitung|$_satuanUkur)\\b)',
);

final _polaHitung = RegExp('^(?: ?- ?(?:$_angka))? (?:$_satuanHitung)\\b');

/// Menyesuaikan takaran bahan dengan jumlah porsi. Bahan yang dihitung satuan
/// dibulatkan agar tidak muncul "5,3 lembar daun jeruk".
String skalakanTakaran(String bahan, double faktor) {
  if (faktor == 1) return bahan;
  final teks = bahan
      .replaceAllMapped(RegExp(r'(\d)(?=[½¼¾])'), (m) => '${m[1]} ')
      .replaceAll('½', '1/2')
      .replaceAll('¼', '1/4')
      .replaceAll('¾', '3/4');
  return teks.replaceAllMapped(_polaTakaran, (m) {
    final nilai = _bacaAngka(m[0]!) * faktor;
    final dihitung = _polaHitung.hasMatch(teks.substring(m.end));
    return _tulisAngka(dihitung ? _bulatkan(nilai) : nilai);
  });
}

/// Tiga ke atas menjadi bilangan bulat, di bawahnya ke setengah terdekat.
double _bulatkan(double nilai) => switch (nilai) {
  >= 3 => nilai.roundToDouble(),
  >= 0.5 => (nilai * 2).round() / 2,
  _ => nilai,
};

double _bacaAngka(String teks) {
  var jumlah = 0.0;
  for (final bagian in teks.split(' ')) {
    final pecahan = bagian.split('/');
    jumlah += pecahan.length == 2
        ? int.parse(pecahan[0]) / (int.parse(pecahan[1]).clamp(1, 1000))
        : double.parse(bagian.replaceAll(',', '.'));
  }
  return jumlah;
}

String _tulisAngka(double nilai) {
  const pecahan = [
    (1 / 4, '1/4'),
    (1 / 3, '1/3'),
    (1 / 2, '1/2'),
    (2 / 3, '2/3'),
    (3 / 4, '3/4'),
  ];
  if (nilai < 1) {
    for (final (angka, teks) in pecahan) {
      if ((nilai - angka).abs() < 0.03) return teks;
    }
  }
  final desimal = nilai >= 20 ? 0 : (nilai >= 1 ? 1 : 2);
  return nilai
      .toStringAsFixed(desimal)
      .replaceFirst(RegExp(r'\.0+$'), '')
      .replaceFirst('.', ',');
}

/// Lama memasak yang disebut dalam sebuah langkah, misalnya "kukus 45 menit".
/// Untuk rentang "30 sampai 40 menit" dipakai angka terkecil agar masakan bisa
/// diperiksa lebih dulu. Null bila langkah tidak menyebut waktu.
Duration? durasiLangkah(String langkah) {
  final cocok = RegExp(
    r'(\d+(?:,\d+)?)(?:\s*(?:-|–|sampai|hingga)\s*\d+(?:,\d+)?)?\s*(jam|menit|detik)\b',
    caseSensitive: false,
  ).firstMatch(langkah);
  if (cocok == null) return null;
  final nilai = double.parse(cocok[1]!.replaceAll(',', '.'));
  final detik = switch (cocok[2]!.toLowerCase()) {
    'jam' => 3600,
    'menit' => 60,
    _ => 1,
  };
  final hasil = Duration(seconds: (nilai * detik).round());
  return hasil > Duration.zero ? hasil : null;
}
