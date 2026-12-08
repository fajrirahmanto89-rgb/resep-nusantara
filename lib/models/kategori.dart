import 'package:flutter/material.dart';

/// Kategori resep beserta ikon dan warna penandanya.
class Kategori {
  const Kategori(this.nama, this.ikon, this.warna);

  final String nama;
  final IconData ikon;
  final Color warna;
}

const List<Kategori> daftarKategori = [
  Kategori('Lauk', Icons.set_meal_outlined, Color(0xFFB4532A)),
  Kategori('Sayuran', Icons.eco_outlined, Color(0xFF4C8B2B)),
  Kategori('Nasi & Mi', Icons.ramen_dining_outlined, Color(0xFFC08A00)),
  Kategori('Sup & Soto', Icons.soup_kitchen_outlined, Color(0xFF2F7F86)),
  Kategori('Jajanan', Icons.bakery_dining_outlined, Color(0xFFA6487A)),
  Kategori('Minuman', Icons.local_cafe_outlined, Color(0xFF5A63A8)),
];

const List<String> daftarKesulitan = ['Mudah', 'Sedang', 'Sulit'];

Kategori kategoriDariNama(String nama) => daftarKategori.firstWhere(
  (k) => k.nama == nama,
  orElse: () => daftarKategori.first,
);
