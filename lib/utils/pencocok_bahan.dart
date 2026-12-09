import '../models/resep.dart';
import 'format.dart';

/// Resep beserta bahan pilihan pengguna yang dipakainya.
class HasilCocok {
  const HasilCocok(this.resep, this.terpakai, this.jumlahDipilih);

  final Resep resep;
  final List<String> terpakai;
  final int jumlahDipilih;

  /// Berapa persen bahan pilihan pengguna yang dipakai resep ini.
  int get persen => (terpakai.length * 100 / jumlahDipilih).round();
}

/// Kata yang mengubah arti bahan di belakangnya: "tepung beras" bukan beras,
/// "daun jeruk" bukan jeruk.
const _pengubah = 'tepung|minyak|kaldu|kerupuk|daun|sambal';

bool memakaiBahan(Resep resep, String bahan) {
  final pola = RegExp(
    '(?<!\\b(?:$_pengubah) )\\b${RegExp.escape(bahan.toLowerCase())}\\b',
  );
  return resep.bahan.any(
    (b) => !adalahSubjudul(b) && pola.hasMatch(b.toLowerCase()),
  );
}

/// Resep yang memakai paling sedikit satu bahan pilihan, diurutkan dari yang
/// paling cocok. Bila sama, resep dengan bahan lebih sedikit didahulukan.
List<HasilCocok> cocokkanBahan(List<Resep> daftar, Set<String> dipilih) {
  final hasil = [
    for (final resep in daftar)
      HasilCocok(resep, [
        for (final bahan in dipilih)
          if (memakaiBahan(resep, bahan)) bahan,
      ], dipilih.length),
  ].where((h) => h.terpakai.isNotEmpty).toList();
  hasil.sort((a, b) {
    final selisih = b.terpakai.length.compareTo(a.terpakai.length);
    return selisih != 0
        ? selisih
        : a.resep.bahan.length.compareTo(b.resep.bahan.length);
  });
  return hasil;
}
