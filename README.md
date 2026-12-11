# Resep Nusantara

Aplikasi Flutter berisi kumpulan resep masakan Indonesia. Pengguna bisa menelusuri resep per kategori, menandai favorit, menulis catatan pribadi, membuat resep sendiri, dan mengambil resep publik dari Wikibuku.

Proyek akhir Pengembangan Aplikasi Mobile (TIN6145), Kelompok 3.

| Nama | NIM |
| --- | --- |
| Fajri Rahmanto | 24051130099 |
| Devandra Putra Ramadhan | 24051130105|
| Muhammad Ghafur Amanu | 24051130103 |

## Cara menjalankan

Kebutuhan: Flutter 3.47.2 (stable) atau yang lebih baru dengan Dart 3.13.2, Android SDK, serta emulator atau ponsel Android dengan internet.

```bash
flutter pub get
flutter run
```

Tidak ada kode yang perlu diubah. Konfigurasi klien Firebase sudah tersedia di `lib/firebase_options.dart`.

**Akun uji**

- Email: `penguji@resepnusantara.test`
- Kata sandi: `Nusantara2026`

Pengujian otomatis: `flutter test`

## Fitur

- Registrasi, login, logout, dan atur ulang kata sandi
- 36 resep bawaan dalam 6 kategori dan 6 wilayah, dengan pencarian nama, daerah, dan bahan
- Detail resep dengan pengatur porsi yang menyesuaikan takaran bahan
- Cari Bahan: pilih bahan yang ada di dapur, lalu lihat resep yang paling cocok
- Mode Masak: satu langkah per layar dengan timer, dan layar tetap menyala
- Daftar belanja dari bahan resep yang belum dicentang
- Favorit dan catatan pribadi untuk setiap resep
- Tambah, lihat, ubah, dan hapus resep sendiri
- Jelajah resep Wikibuku dan simpan ke koleksi sendiri
- Tetap bisa dipakai luring; perubahan dikirim setelah internet kembali
- Tema terang dan gelap, tampilan grid atau daftar, dan ukuran teks resep

## Pemetaan modul

| Modul | Penerapan | File | Layar |
| --- | --- | --- | --- |
| Job 1: Pengenalan Flutter | Struktur folder `lib/` dan README | `lib/main.dart`, `lib/app.dart` | Semua |
| Job 2: Dasar Dart | Null safety, List, Map, fungsi bantu terpisah | `lib/utils/format.dart`, `lib/utils/validator.dart`, `lib/models/kategori.dart` | Beranda, formulir |
| Job 3: OOP dan asynchronous | Class dengan constructor, `fromJson`, `toMap`; `async`/`await` dan `try-catch` | `lib/models/resep.dart`, `lib/models/simpanan.dart`, `lib/services/` | Semua yang memuat data |
| Job 4: Widget Flutter | `MaterialApp`, `Scaffold`, `AppBar`, `Text`, `Image`, tombol; Stateless dan Stateful | `lib/app.dart`, `lib/screens/halaman_login.dart`, `lib/screens/halaman_mode_masak.dart`, `lib/widgets/gambar_resep.dart` | Login, beranda, Mode Masak |
| Job 5: Layout dasar | `Row`, `Column`, `Container`, `Padding`, `Stack`, `Expanded` | `lib/screens/halaman_beranda.dart`, `lib/screens/halaman_cari_bahan.dart`, `lib/widgets/kerangka_detail.dart` | Beranda, Cari Bahan, detail |
| Job 6: Layout responsif dan reusable widget | Grid dan daftar, `MediaQuery`, `SafeArea`, widget yang dipakai ulang | `lib/widgets/daftar_resep_sliver.dart`, `lib/widgets/kartu_resep.dart`, `lib/widgets/tombol_bulat.dart`, `lib/widgets/tampilan_status.dart` | Beranda, kategori, wilayah, Tersimpan, Resep saya, Jelajah |
| Job 7: Formulir dan validasi | `Form`, `GlobalKey`, `TextFormField`, validator, dropdown, radio, checkbox, switch, date picker, `AlertDialog`, `SnackBar` | `lib/screens/halaman_form_resep.dart`, `lib/screens/halaman_registrasi.dart`, `lib/screens/halaman_ubah_profil.dart`, `lib/screens/halaman_pengaturan.dart`, `lib/utils/validator.dart` | Tulis resep, registrasi, ubah profil, pengaturan |
| Job 8: Navigasi multi-halaman | 18 halaman, named route, kirim dan kembalikan data, `Drawer` dan `NavigationBar` empat tab | `lib/routes/rute.dart`, `lib/screens/halaman_utama.dart`, `lib/widgets/bilah_navigasi.dart`, `lib/widgets/laci_navigasi.dart`, `lib/screens/halaman_catatan.dart` | Semua tab, menu, detail, catatan |
| Job 9: State management | `ChangeNotifier` dan `Provider` | `lib/providers/`, `lib/app.dart` | Favorit, daftar belanja, tab aktif, profil, pengaturan |
| Job 10: Penyimpanan lokal | `SharedPreferences` untuk pengaturan, SQLite untuk resep, favorit, catatan, dan daftar belanja | `lib/services/pengaturan_service.dart`, `lib/services/database_helper.dart`, `lib/services/resep_repository.dart`, `lib/services/belanja_service.dart` | Pengaturan, Resep saya, Belanja |
| Job 11: REST API dan JSON | Package `http`, `fromJson`, `FutureBuilder`, status memuat, kosong, dan gagal, timeout, HTTPS | `lib/services/wikibuku_service.dart`, `lib/utils/pengurai_wikitext.dart`, `lib/config/api_config.dart` | Jelajah Wikibuku |
| Job 12: Autentikasi dan Firebase | Firebase Authentication, profil dan data pengguna di Firestore | `lib/services/auth_service.dart`, `lib/services/resep_cloud_service.dart`, `lib/providers/sesi_provider.dart` | Login, registrasi, profil |

Grid dan daftar memakai `SliverGrid` dan `SliverList`, yaitu bentuk `GridView` dan `ListView` di dalam `CustomScrollView`. `ListView` biasa dipakai di drawer, Belanja, Mode Masak, profil, dan pengaturan.

## Penyimpanan data

```
pengguna/{uid}               nama, email, asal, tanggal lahir
pengguna/{uid}/resep/{id}    resep milik pengguna
pengguna/{uid}/simpanan/{id} favorit dan catatan
```

1. Setiap perubahan ditulis ke SQLite dengan `tersinkron = 0`, lalu layar diperbarui.
2. Perubahan dikirim ke Firestore di latar belakang dan ditandai `tersinkron = 1`.
3. Bila internet putus, perubahan menunggu di SQLite. Pengiriman diulang saat aplikasi dibuka, layar ditarik ke bawah, ada perubahan lain, atau tombol "Coba lagi" ditekan.

Daftar belanja hanya disimpan di SQLite karena dipakai di ponsel saat berbelanja. Basis data versi 1 dari rilis sebelumnya otomatis ditambahi tabel `belanja` tanpa mengubah data resep.

`firestore.rules` hanya mengizinkan pengguna membaca dan mengubah datanya sendiri.

## REST API dan kunci API

Aplikasi memakai [MediaWiki Action API](https://www.mediawiki.org/wiki/API:Main_page) milik Wikibuku bahasa Indonesia:

```
GET https://id.wikibooks.org/w/api.php?action=query&generator=categorymembers
    &gcmtitle=Kategori:Resep dari Indonesia&prop=revisions&rvprop=content&format=json
```

**API ini tidak memerlukan kunci.** Alamat, header, dan batas waktunya ada di satu file, `lib/config/api_config.dart`. Bila diganti dengan API berkunci, kuncinya disimpan di file yang sama.

`apiKey` di `lib/firebase_options.dart` adalah pengenal klien Firebase, bukan kunci rahasia. Tidak ada service account di dalam proyek.

## Sumber luar

| Sumber | Digunakan untuk | Lisensi |
| --- | --- | --- |
| [Wikibuku: Resep dari Indonesia](https://id.wikibooks.org/wiki/Kategori:Resep_dari_Indonesia) | Resep di halaman Jelajah | CC BY-SA 4.0 |
| [Plus Jakarta Sans](https://fonts.google.com/specimen/Plus+Jakarta+Sans) | Huruf aplikasi | SIL OFL 1.1, lihat `assets/fonts/OFL.txt` |
| [Dokumentasi Flutter](https://docs.flutter.dev) | Rujukan widget, navigasi, dan pengujian | |
| [Dokumentasi FlutterFire](https://firebase.google.com/docs/flutter/setup) | Rujukan Authentication dan Firestore | |
| [Claude Code](https://claude.com/claude-code) | Alat bantu AI dalam penulisan kode, resep bawaan, pengujian, dan dokumen | |

Paket pub.dev: [provider](https://pub.dev/packages/provider), [shared_preferences](https://pub.dev/packages/shared_preferences), [sqflite](https://pub.dev/packages/sqflite), [path](https://pub.dev/packages/path), [http](https://pub.dev/packages/http), [firebase_core](https://pub.dev/packages/firebase_core), [firebase_auth](https://pub.dev/packages/firebase_auth), [cloud_firestore](https://pub.dev/packages/cloud_firestore), [sqflite_common_ffi](https://pub.dev/packages/sqflite_common_ffi), [wakelock_plus](https://pub.dev/packages/wakelock_plus) untuk menjaga layar menyala di Mode Masak, dan [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons).

### Rujukan resep bawaan

Resep ditulis ulang dengan kata-kata sendiri. Bahan dan takaran 23 resep yang ditambahkan belakangan dibandingkan dengan sumber berikut.

| Resep | Rujukan |
| --- | --- |
| Opor Ayam | [Fimela](https://www.fimela.com/food/read/4902486/resep-opor-ayam-kuning-spesial) |
| Ayam Bakar Taliwang | [Orami](https://www.orami.co.id/tools/resep/resep-ayam-taliwang-lombok) |
| Ayam Betutu | [Indonesia Travel](https://www.indonesia.travel/id/id/travel-ideas/gastronomy/ayam-betutuu/) |
| Gudeg Jogja | [Liputan6](https://www.liputan6.com/lifestyle/read/6272279/resep-gudeg-jogja) |
| Pecel Madiun | [Wikibuku](https://id.wikibooks.org/wiki/Resep:Pecel_Madiun) |
| Karedok | [Wikibuku](https://id.wikibooks.org/wiki/Resep:Karedok) |
| Plecing Kangkung | [Halodoc](https://www.halodoc.com/artikel/resep-plecing-kangkung-lombok-pedas-segar-ala-rumahan) |
| Nasi Uduk Betawi | [Orami](https://www.orami.co.id/magazine/resep-nasi-uduk-betawi) |
| Nasi Kuning Tumpeng | [Fimela](https://www.fimela.com/lifestyle/read/3717170/nasi-kuning-tumpeng) |
| Mi Goreng Tek-Tek | [Orami](https://www.orami.co.id/magazine/resep-mie-tek-tek) |
| Mi Celor Palembang | [Detik](https://www.detik.com/sumbagsel/kuliner/d-8194294/resep-mie-celor-palembang-kuah-creamy-dan-gurih-dengan-topping-lezat) |
| Soto Betawi | [Orami](https://www.orami.co.id/magazine/resep-soto-betawi) |
| Coto Makassar | [Detik](https://www.detik.com/sulsel/kuliner/d-6910214/resep-coto-makassar-asli-lengkap-dengan-sambal-tauco) |
| Soto Banjar | [Viva](https://www.viva.co.id/edukasi/1485007-resep-soto-banjar) |
| Papeda Kuah Kuning | [Good News From Indonesia](https://www.goodnewsfromindonesia.id/2025/06/24/resep-papeda-makanan-olahan-sagu-asli-papua) |
| Pempek Lenjer | [HaiBunda](https://www.haibunda.com/moms-life/20210520103322-90-215011/3-resep-pempek-palembang-mudah-dibuat-di-rumah-bun) |
| Serabi Solo | [Orami](https://www.orami.co.id/magazine/serabi-solo) |
| Dadar Gulung | [Wikibuku](https://id.wikibooks.org/wiki/Resep:Dadar_gulung) |
| Lemper Ayam | [Halodoc](https://www.halodoc.com/artikel/simpel-dan-praktis-ini-resep-lemper-ayam-yang-pulen-dan-gurih) |
| Es Teler | [Liputan6](https://www.liputan6.com/hot/read/4896277/10-cara-membuat-es-teler-istimewa-manis-menyegarkan) |
| Wedang Ronde | [Orami](https://www.orami.co.id/tools/resep/resep-wedang-ronde-isi-kacang) |
| Bajigur | [Halodoc](https://www.halodoc.com/artikel/cara-membuat-bajigur-resep-mudah-enak-dan-hangat) |
| Bandrek | [Popbela](https://www.popbela.com/lifestyle/food/resep-bandrek-sederhana-00-vp6g8-qq8bzh) |

### Foto resep bawaan

Semua foto berasal dari Wikimedia Commons dan dipotong ke rasio 4:3.

| File | Judul asli | Pembuat | Lisensi |
| --- | --- | --- | --- |
| `rendang.jpg` | [Rendang daging sapi asli Padang.JPG](https://commons.wikimedia.org/wiki/File:Rendang_daging_sapi_asli_Padang.JPG) | Midori | CC BY 3.0 |
| `nasi_goreng.jpg` | [Nasi Goreng Kampung (11967588375).jpg](https://commons.wikimedia.org/wiki/File:Nasi_Goreng_Kampung_%2811967588375%29.jpg) | shankar s. from Dubai, united arab emirates | CC BY 2.0 |
| `soto_ayam.jpg` | [Soto Lamongan.jpg](https://commons.wikimedia.org/wiki/File:Soto_Lamongan.jpg) | Wiwik P | CC BY-SA 4.0 |
| `gado_gado.jpg` | [Gado-gado in Jakarta.JPG](https://commons.wikimedia.org/wiki/File:Gado-gado_in_Jakarta.JPG) | Sakurai Midori | CC BY 3.0 |
| `klepon.jpg` | [Klepon Khas Tulungagung.jpg](https://commons.wikimedia.org/wiki/File:Klepon_Khas_Tulungagung.jpg) | Robijuniarta | CC BY-SA 4.0 |
| `es_cendol.jpg` | [Es cendol dawet.jpg](https://commons.wikimedia.org/wiki/File:Es_cendol_dawet.jpg) | Who'sisthis | CC BY 4.0 |
| `sate_ayam.jpg` | [Sate ayam madura.jpg](https://commons.wikimedia.org/wiki/File:Sate_ayam_madura.jpg) | Icfam90 | CC BY-SA 4.0 |
| `rawon.jpg` | [Rawon Setan.jpg](https://commons.wikimedia.org/wiki/File:Rawon_Setan.jpg) | christian r from Jakarta | CC BY-SA 2.0 |
| `mi_aceh.jpg` | [Mie Aceh.jpg](https://commons.wikimedia.org/wiki/File:Mie_Aceh.jpg) | Yasmina Haryono | CC BY-SA 2.0 |
| `urap.jpg` | [Urap.JPG](https://commons.wikimedia.org/wiki/File:Urap.JPG) | Gunawan Kartapranata | CC BY-SA 3.0 |
| `pepes_ikan.jpg` | [Pepes ikan emas (pais lauk mas) Sunda.jpg](https://commons.wikimedia.org/wiki/File:Pepes_ikan_emas_%28pais_lauk_mas%29_Sunda.jpg) | Gunawan Kartapranata | CC BY-SA 3.0 |
| `onde_onde.jpg` | [Onde-Onde Wijen.jpg](https://commons.wikimedia.org/wiki/File:Onde-Onde_Wijen.jpg) | Supardisahabu | CC BY-SA 4.0 |
| `wedang_jahe.jpg` | [Ginger Tea .jpg](https://commons.wikimedia.org/wiki/File:Ginger_Tea_.jpg) | Trupti.gauns | CC BY-SA 4.0 |
| `opor_ayam.jpg` | [Opor Ayam 2.jpg](https://commons.wikimedia.org/wiki/File:Opor_Ayam_2.jpg) | Pitchrigi | CC BY-SA 4.0 |
| `nasi_uduk.jpg` | [Nasi Uduk with emping.jpg](https://commons.wikimedia.org/wiki/File:Nasi_Uduk_with_emping.jpg) | Dina Middin from Jakarta, Indonesia | CC BY 2.0 |
| `soto_betawi.jpg` | [SOTO BETAWI.jpg](https://commons.wikimedia.org/wiki/File:SOTO_BETAWI.jpg) | Irhanz | CC BY-SA 4.0 |
| `gudeg.jpg` | [Nasi Gudeg.jpg](https://commons.wikimedia.org/wiki/File:Nasi_Gudeg.jpg) | christian razukas from Honolulu, Hawaii | CC BY-SA 2.0 |
| `pempek_lenjer.jpg` | [Pempek Lenjer Kecil khas Palembang.jpg](https://commons.wikimedia.org/wiki/File:Pempek_Lenjer_Kecil_khas_Palembang.jpg) | Mm4tchaaa | CC BY 4.0 |
| `es_teler.jpg` | [Es Teller 77.jpg](https://commons.wikimedia.org/wiki/File:Es_Teller_77.jpg) | Gunawan Kartapranata | CC BY-SA 3.0 |
| `ayam_taliwang.jpg` | [Ayam bakar khas Taliwang 2.JPG](https://commons.wikimedia.org/wiki/File:Ayam_bakar_khas_Taliwang_2.JPG) | Midori | CC BY 3.0 |
| `nasi_kuning.jpg` | [Nasi Kuning dan Ungkep Ayam.jpg](https://commons.wikimedia.org/wiki/File:Nasi_Kuning_dan_Ungkep_Ayam.jpg) | RahmadHimawan Photography | CC BY-SA 4.0 |
| `coto_makassar.jpg` | [Coto Makassar-dish.JPG](https://commons.wikimedia.org/wiki/File:Coto_Makassar-dish.JPG) | Lofor | CC BY 3.0 |
| `pecel_madiun.jpg` | [Nasi Pecel Khas Madiun.jpg](https://commons.wikimedia.org/wiki/File:Nasi_Pecel_Khas_Madiun.jpg) | SATELIT BM | CC BY-SA 4.0 |
| `serabi_solo.jpg` | [Srabi Solo.jpg](https://commons.wikimedia.org/wiki/File:Srabi_Solo.jpg) | Meursault2004 | CC BY-SA 3.0 |
| `wedang_ronde.jpg` | [Wedang Ronde Yg DiJual DiAlun Alun Kebumen.jpg](https://commons.wikimedia.org/wiki/File:Wedang_Ronde_Yg_DiJual_DiAlun_Alun_Kebumen.jpg) | DARMAS BS | CC BY-SA 4.0 |
| `ayam_betutu.jpg` | [Ayam betutu khas Gilimanuk.jpg](https://commons.wikimedia.org/wiki/File:Ayam_betutu_khas_Gilimanuk.jpg) | Ezagren | CC BY-SA 4.0 |
| `mi_tek_tek.jpg` | [Mi goreng tek-tek.JPG](https://commons.wikimedia.org/wiki/File:Mi_goreng_tek-tek.JPG) | Midori | CC BY-SA 3.0 |
| `soto_banjar.jpg` | [Soto banjar, Pak Ahmat, Martapura, South Kalimantan, 2018-07-28 02.jpg](https://commons.wikimedia.org/wiki/File:Soto_banjar,_Pak_Ahmat,_Martapura,_South_Kalimantan,_2018-07-28_02.jpg) | Crisco 1492 | CC BY-SA 4.0 |
| `karedok.jpg` | [Karedok.JPG](https://commons.wikimedia.org/wiki/File:Karedok.JPG) | Gunawan Kartapranata | CC BY-SA 3.0 |
| `dadar_gulung.jpg` | [Indonesian Food, Dadar Gulung Cake.jpg](https://commons.wikimedia.org/wiki/File:Indonesian_Food,_Dadar_Gulung_Cake.jpg) | Sitt Mulya | CC BY-SA 4.0 |
| `bajigur.jpg` | [Bajigur DSC 1981.jpg](https://commons.wikimedia.org/wiki/File:Bajigur_DSC_1981.jpg) | Kembangraps | CC0 |
| `mi_celor.jpg` | [Mie Celor Palembang 2.jpg](https://commons.wikimedia.org/wiki/File:Mie_Celor_Palembang_2.jpg) | Asel Arba Mayranda | CC BY-SA 4.0 |
| `papeda_kuah_kuning.jpg` | [Papeda Ikan Kuah Kuning.jpg](https://commons.wikimedia.org/wiki/File:Papeda_Ikan_Kuah_Kuning.jpg) | Rachmalin | CC BY-SA 4.0 |
| `plecing_kangkung.jpg` | [Pelecing kangkung.JPG](https://commons.wikimedia.org/wiki/File:Pelecing_kangkung.JPG) | Midori | CC BY 3.0 |
| `lemper_ayam.jpg` | [Lemper.jpg](https://commons.wikimedia.org/wiki/File:Lemper.jpg) | Hariadhi | CC BY-SA 4.0 |
| `bandrek.jpg` | [Bandrek Bandung.JPG](https://commons.wikimedia.org/wiki/File:Bandrek_Bandung.JPG) | Midori | CC BY 3.0 |
