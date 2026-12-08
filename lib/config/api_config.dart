/// Satu-satunya tempat pengaturan REST API.
///
/// API Wikibuku (MediaWiki Action API) bersifat publik dan TIDAK memerlukan
/// kunci. Bila nanti diganti API berkunci, simpan kuncinya di berkas ini.
class ApiConfig {
  const ApiConfig._();

  static const String host = 'id.wikibooks.org';
  static const String path = '/w/api.php';
  static const String hostGambar = 'commons.wikimedia.org';
  static const String kategori = 'Kategori:Resep dari Indonesia';

  /// Nomor ruang nama "Resep" di Wikibuku bahasa Indonesia.
  static const int ruangNamaResep = 100;

  static const Duration batasWaktu = Duration(seconds: 15);

  /// Wikimedia meminta setiap aplikasi menyebutkan namanya.
  static const Map<String, String> header = {
    'User-Agent': 'ResepNusantara/1.0 (aplikasi Flutter untuk pembelajaran)',
  };

  /// Halaman yang tidak ditampilkan: memakai satwa dilindungi atau daging yang
  /// tidak layak disajikan, serta halaman daftar yang bukan resep.
  static const Set<String> judulDikecualikan = {
    'Anjing panggang',
    'Kari penyu',
    'Masakan dan Jajanan Sunda',
  };
}
