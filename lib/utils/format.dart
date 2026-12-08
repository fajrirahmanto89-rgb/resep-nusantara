import 'dart:math';

/// 45 menjadi "45 mnt", 90 menjadi "1 jam 30 mnt".
String formatDurasi(int menit) {
  final jam = menit ~/ 60;
  final sisa = menit % 60;
  return [
    if (jam > 0) '$jam jam',
    if (sisa > 0 || jam == 0) '$sisa mnt',
  ].join(' ');
}

const _namaBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Misalnya "17 Agustus 2005".
String formatTanggal(DateTime t) =>
    '${t.day} ${_namaBulan[t.month - 1]} ${t.year}';

/// Memecah isian banyak baris menjadi daftar, tanpa baris kosong.
List<String> barisKeDaftar(String teks) => [
  for (final baris in teks.split('\n'))
    if (baris.trim().isNotEmpty) baris.trim(),
];

/// Baris berakhiran titik dua adalah subjudul, misalnya "Bumbu halus:".
bool adalahSubjudul(String baris) => baris.endsWith(':');

String salamWaktu(DateTime waktu) => switch (waktu.hour) {
  >= 4 && < 11 => 'Selamat pagi',
  >= 11 && < 15 => 'Selamat siang',
  >= 15 && < 18 => 'Selamat sore',
  _ => 'Selamat malam',
};

/// Id unik untuk resep baru; dibuat di ponsel agar bisa dipakai saat luring.
String buatId() {
  final waktu = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final acak = Random().nextInt(1 << 20).toRadixString(36);
  return '$waktu$acak';
}
