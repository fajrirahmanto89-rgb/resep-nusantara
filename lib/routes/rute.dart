import 'package:flutter/material.dart';

import '../models/resep.dart';
import '../screens/gerbang.dart';
import '../screens/halaman_catatan.dart';
import '../screens/halaman_detail_resep.dart';
import '../screens/halaman_detail_wikibuku.dart';
import '../screens/halaman_form_resep.dart';
import '../screens/halaman_jelajah.dart';
import '../screens/halaman_kategori.dart';
import '../screens/halaman_mode_masak.dart';
import '../screens/halaman_pengaturan.dart';
import '../screens/halaman_profil.dart';
import '../screens/halaman_registrasi.dart';
import '../screens/halaman_resep_saya.dart';
import '../screens/halaman_tentang.dart';
import '../screens/halaman_ubah_profil.dart';

/// Nama semua rute, supaya tidak ada salah ketik di halaman.
class Rute {
  const Rute._();

  static const gerbang = '/'; // login atau beranda, tergantung sesi
  static const registrasi = '/registrasi';
  static const kategori = '/kategori'; // argumen: String nama kategori
  static const wilayah = '/wilayah'; // argumen: String nama wilayah
  static const detail = '/resep'; // argumen: String id resep
  static const form = '/resep/form'; // argumen: Resep? ; hasil: Resep
  static const catatan =
      '/resep/catatan'; // argumen: ArgumenCatatan ; hasil: String
  static const modeMasak = '/resep/masak'; // argumen: ArgumenMasak
  static const resepSaya = '/resep-saya';
  static const jelajah = '/jelajah';
  static const detailWikibuku = '/jelajah/detail'; // argumen: Resep
  static const profil = '/profil';
  static const ubahProfil = '/profil/ubah'; // hasil: bool
  static const pengaturan = '/pengaturan';
  static const tentang = '/tentang';
}

T _argumen<T>(BuildContext context) =>
    ModalRoute.of(context)!.settings.arguments as T;

final Map<String, WidgetBuilder> daftarRute = {
  Rute.gerbang: (_) => const Gerbang(),
  Rute.registrasi: (_) => const HalamanRegistrasi(),
  Rute.kategori: (c) => HalamanKategori.kategori(_argumen<String>(c)),
  Rute.wilayah: (c) => HalamanKategori.wilayah(_argumen<String>(c)),
  Rute.detail: (c) => HalamanDetailResep(resepId: _argumen<String>(c)),
  Rute.form: (c) => HalamanFormResep(resepAwal: _argumen<Resep?>(c)),
  Rute.catatan: (c) => HalamanCatatan(argumen: _argumen<ArgumenCatatan>(c)),
  Rute.modeMasak: (c) => HalamanModeMasak(argumen: _argumen<ArgumenMasak>(c)),
  Rute.resepSaya: (_) => const HalamanResepSaya(),
  Rute.jelajah: (_) => const HalamanJelajah(),
  Rute.detailWikibuku: (c) => HalamanDetailWikibuku(resep: _argumen<Resep>(c)),
  Rute.profil: (_) => const HalamanProfil(),
  Rute.ubahProfil: (_) => const HalamanUbahProfil(),
  Rute.pengaturan: (_) => const HalamanPengaturan(),
  Rute.tentang: (_) => const HalamanTentang(),
};

/// Membuka formulir resep, menunggu resep yang dikembalikannya, lalu memberi
/// tahu pengguna. Dipakai beranda, Resep Saya, dan halaman detail.
Future<void> bukaFormResep(BuildContext context, {Resep? resep}) async {
  final hasil = await Navigator.pushNamed(context, Rute.form, arguments: resep);
  if (hasil is! Resep || !context.mounted) return;

  final baru = resep == null;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          baru
              ? '${hasil.judul} ditambahkan'
              : 'Perubahan ${hasil.judul} disimpan',
        ),
        persist: false,
        action: baru
            ? SnackBarAction(
                label: 'Lihat',
                onPressed: () {
                  if (!context.mounted) return;
                  Navigator.pushNamed(
                    context,
                    Rute.detail,
                    arguments: hasil.id,
                  );
                },
              )
            : null,
      ),
    );
}
