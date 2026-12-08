// Validator formulir: mengembalikan pesan kesalahan, atau null bila valid.

String? validasiNama(String? nilai) {
  final nama = nilai?.trim() ?? '';
  if (nama.isEmpty) return 'Nama belum diisi';
  if (nama.length < 3) return 'Nama minimal 3 karakter';
  return null;
}

String? validasiEmail(String? nilai) {
  final email = nilai?.trim() ?? '';
  if (email.isEmpty) return 'Email belum diisi';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Format email belum benar, contoh: nama@email.com';
  }
  return null;
}

String? validasiSandi(String? nilai) =>
    (nilai ?? '').length < 8 ? 'Kata sandi minimal 8 karakter' : null;

String? validasiKonfirmasiSandi(String? nilai, String sandi) {
  if ((nilai ?? '').isEmpty) return 'Ulangi kata sandi di sini';
  return nilai == sandi ? null : 'Kata sandi tidak sama';
}

String? validasiWajib(String? nilai, String label) =>
    (nilai?.trim() ?? '').isEmpty ? '$label belum diisi' : null;

String? validasiAngka(String? nilai, {required int maks}) {
  final angka = int.tryParse(nilai?.trim() ?? '');
  if (angka == null) return 'Isi dengan angka';
  if (angka < 1 || angka > maks) return 'Isi antara 1 dan $maks';
  return null;
}

/// Foto boleh kosong, tetapi bila diisi harus lewat HTTPS.
String? validasiUrlGambar(String? nilai) {
  final teks = nilai?.trim() ?? '';
  if (teks.isEmpty) return null;
  final url = Uri.tryParse(teks);
  if (url == null || url.scheme != 'https' || url.host.isEmpty) {
    return 'Tautan harus diawali https://';
  }
  return null;
}
