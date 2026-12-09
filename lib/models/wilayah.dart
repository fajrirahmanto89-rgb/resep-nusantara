/// Pengelompokan daerah asal resep untuk "Jelajah Kuliner Daerah". Kata
/// kuncinya dicari di isian daerah, termasuk yang ditulis pengguna sendiri.
const Map<String, List<String>> daftarWilayah = {
  'Sumatra': [
    'sumatra',
    'sumatera',
    'aceh',
    'medan',
    'padang',
    'minang',
    'minangkabau',
    'riau',
    'jambi',
    'palembang',
    'bengkulu',
    'lampung',
    'bangka',
  ],
  'Jawa': [
    'jawa',
    'jakarta',
    'betawi',
    'banten',
    'bandung',
    'sunda',
    'cirebon',
    'semarang',
    'solo',
    'yogyakarta',
    'jogja',
    'surabaya',
    'madura',
    'malang',
    'mojokerto',
    'madiun',
  ],
  'Sulawesi': ['sulawesi', 'makassar', 'manado', 'toraja', 'gorontalo'],
  'Bali & Nusa Tenggara': ['bali', 'nusa tenggara', 'lombok', 'ntb', 'ntt'],
  'Kalimantan': [
    'kalimantan',
    'banjar',
    'banjarmasin',
    'balikpapan',
    'pontianak',
    'samarinda',
  ],
  'Papua & Maluku': ['papua', 'maluku', 'ambon', 'ternate'],
};

/// Null bila daerahnya kosong atau tidak dikenali.
String? wilayahDari(String daerah) {
  final kata = daerah.toLowerCase();
  for (final MapEntry(key: nama, value: kunci) in daftarWilayah.entries) {
    if (kunci.any((k) => RegExp('\\b$k\\b').hasMatch(kata))) return nama;
  }
  return null;
}
