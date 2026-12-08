import 'dart:convert';

/// Asal sebuah resep. Hanya resep [bawaan] yang tidak dapat diubah pengguna.
enum SumberResep {
  bawaan('Resep bawaan'),
  pribadi('Resep saya'),
  wikibuku('Wikibuku');

  const SumberResep(this.label);
  final String label;

  static SumberResep dariNama(String? nama) =>
      values.asNameMap()[nama] ?? SumberResep.pribadi;
}

/// Data utama aplikasi.
///
/// Pada [bahan] dan [langkah], baris yang diakhiri titik dua (misalnya
/// "Bumbu halus:") dianggap subjudul, bukan butir biasa.
class Resep {
  const Resep({
    required this.id,
    required this.judul,
    required this.kategori,
    required this.bahan,
    required this.langkah,
    required this.diperbarui,
    this.deskripsi = '',
    this.daerah = '',
    this.gambar = '',
    this.waktuMenit = 0,
    this.porsi = 0,
    this.kesulitan = 'Mudah',
    this.sumber = SumberResep.pribadi,
    this.tautanSumber,
  });

  final String id;
  final String judul;
  final String deskripsi;
  final String kategori;
  final String daerah;

  /// Path aset (`assets/...`), URL `https://...`, atau kosong.
  final String gambar;

  /// 0 berarti tidak diketahui (halaman Wikibuku tidak mencantumkannya).
  final int waktuMenit;
  final int porsi;
  final String kesulitan;
  final List<String> bahan;
  final List<String> langkah;
  final SumberResep sumber;
  final String? tautanSumber;
  final DateTime diperbarui;

  bool get bisaDiubah => sumber != SumberResep.bawaan;

  /// Dipakai untuk aset JSON dan dokumen Firestore.
  factory Resep.fromJson(Map<String, dynamic> json) {
    return Resep(
      id: json['id'] as String,
      judul: json['judul'] as String,
      deskripsi: json['deskripsi'] as String? ?? '',
      kategori: json['kategori'] as String? ?? 'Lauk',
      daerah: json['daerah'] as String? ?? '',
      gambar: json['gambar'] as String? ?? '',
      waktuMenit: (json['waktuMenit'] as num?)?.toInt() ?? 0,
      porsi: (json['porsi'] as num?)?.toInt() ?? 0,
      kesulitan: json['kesulitan'] as String? ?? 'Mudah',
      bahan: List<String>.from(json['bahan'] as List? ?? const []),
      langkah: List<String>.from(json['langkah'] as List? ?? const []),
      sumber: SumberResep.dariNama(json['sumber'] as String?),
      tautanSumber: json['tautanSumber'] as String?,
      diperbarui: DateTime.fromMillisecondsSinceEpoch(
        (json['diperbarui'] as num?)?.toInt() ?? 0,
      ),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'judul': judul,
    'deskripsi': deskripsi,
    'kategori': kategori,
    'daerah': daerah,
    'gambar': gambar,
    'waktuMenit': waktuMenit,
    'porsi': porsi,
    'kesulitan': kesulitan,
    'bahan': bahan,
    'langkah': langkah,
    'sumber': sumber.name,
    'tautanSumber': tautanSumber,
    'diperbarui': diperbarui.millisecondsSinceEpoch,
  };

  /// SQLite tidak punya tipe daftar, jadi bahan dan langkah disimpan sebagai
  /// teks JSON. Selain itu isinya sama dengan [toMap].
  Map<String, Object?> toBarisDb() => {
    ...toMap(),
    'bahan': jsonEncode(bahan),
    'langkah': jsonEncode(langkah),
  };

  factory Resep.dariBarisDb(Map<String, Object?> baris) => Resep.fromJson({
    ...baris,
    'bahan': jsonDecode(baris['bahan']! as String),
    'langkah': jsonDecode(baris['langkah']! as String),
  });

  /// Benar bila judul, daerah, atau salah satu bahan memuat [kataKunci].
  bool cocokDengan(String kataKunci) {
    final kunci = kataKunci.trim().toLowerCase();
    if (kunci.isEmpty) return true;
    return judul.toLowerCase().contains(kunci) ||
        daerah.toLowerCase().contains(kunci) ||
        bahan.any((b) => b.toLowerCase().contains(kunci));
  }
}
