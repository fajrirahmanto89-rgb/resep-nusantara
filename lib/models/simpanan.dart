/// Tanda favorit dan catatan pribadi seorang pengguna untuk satu resep.
class Simpanan {
  const Simpanan({
    required this.resepId,
    required this.diperbarui,
    this.favorit = false,
    this.catatan = '',
  });

  final String resepId;
  final bool favorit;
  final String catatan;
  final DateTime diperbarui;

  /// Tidak favorit dan tidak bercatatan: tidak perlu disimpan di cloud.
  bool get kosong => !favorit && catatan.isEmpty;

  Simpanan salin({bool? favorit, String? catatan}) => Simpanan(
    resepId: resepId,
    favorit: favorit ?? this.favorit,
    catatan: catatan ?? this.catatan,
    diperbarui: DateTime.now(),
  );

  /// SQLite menyimpan bool sebagai 0/1, Firestore sebagai true/false.
  factory Simpanan.fromJson(Map<String, dynamic> json) => Simpanan(
    resepId: json['resepId'] as String,
    favorit: json['favorit'] == true || json['favorit'] == 1,
    catatan: json['catatan'] as String? ?? '',
    diperbarui: DateTime.fromMillisecondsSinceEpoch(
      (json['diperbarui'] as num?)?.toInt() ?? 0,
    ),
  );

  Map<String, dynamic> toMap() => {
    'resepId': resepId,
    'favorit': favorit,
    'catatan': catatan,
    'diperbarui': diperbarui.millisecondsSinceEpoch,
  };

  Map<String, Object?> toBarisDb() => {...toMap(), 'favorit': favorit ? 1 : 0};
}
