/// Profil pengguna di dokumen Firestore `pengguna/{uid}`.
class ProfilPengguna {
  const ProfilPengguna({
    required this.uid,
    required this.nama,
    required this.email,
    this.asal = '',
    this.tanggalLahir,
  });

  final String uid;
  final String nama;
  final String email;
  final String asal;

  /// Null bila tidak diisi. Di Firestore disimpan sebagai teks `2005-08-17`.
  final DateTime? tanggalLahir;

  factory ProfilPengguna.fromJson(String uid, Map<String, dynamic> json) =>
      ProfilPengguna(
        uid: uid,
        nama: json['nama'] as String? ?? 'Pengguna',
        email: json['email'] as String? ?? '',
        asal: json['asal'] as String? ?? '',
        tanggalLahir: DateTime.tryParse(json['tanggalLahir'] as String? ?? ''),
      );

  Map<String, dynamic> toMap() => {
    'nama': nama,
    'email': email,
    'asal': asal,
    'tanggalLahir': tanggalLahir?.toIso8601String().substring(0, 10),
  };

  /// Semua isian wajib diberikan supaya [tanggalLahir] bisa dikosongkan lagi.
  ProfilPengguna ubah({
    required String nama,
    required String asal,
    required DateTime? tanggalLahir,
  }) => ProfilPengguna(
    uid: uid,
    email: email,
    nama: nama,
    asal: asal,
    tanggalLahir: tanggalLahir,
  );
}
