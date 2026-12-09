/// Satu baris di daftar belanja.
class ItemBelanja {
  const ItemBelanja({
    required this.id,
    required this.nama,
    required this.asal,
    required this.selesai,
  });

  final int id;
  final String nama;

  /// Judul resep asalnya, atau kosong bila ditulis sendiri.
  final String asal;
  final bool selesai;

  factory ItemBelanja.fromJson(Map<String, Object?> json) => ItemBelanja(
    id: json['id']! as int,
    nama: json['nama']! as String,
    asal: json['asal']! as String,
    selesai: json['selesai'] == 1,
  );
}
