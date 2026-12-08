import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/resep.dart';
import '../utils/pengurai_wikitext.dart';
import 'api_exception.dart';

/// Mengambil resep publik dari Wikibuku bahasa Indonesia lewat REST API.
class WikibukuService {
  WikibukuService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  List<Resep>? _hasilTerakhir;

  /// Hasil disimpan di memori agar membuka halaman lagi tidak mengunduh ulang.
  /// Isi [paksa] dengan true untuk memuat ulang.
  Future<List<Resep>> ambilResep({bool paksa = false}) async {
    final tersimpan = _hasilTerakhir;
    if (tersimpan != null && !paksa) return tersimpan;

    try {
      return _hasilTerakhir = await _unduhSemua();
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Wikibuku terlalu lama merespons. Coba lagi sebentar lagi.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Tidak bisa terhubung ke Wikibuku. Periksa koneksi internet.',
      );
    } on FormatException {
      throw const ApiException('Data dari Wikibuku tidak dapat dibaca.');
    } on TypeError {
      throw const ApiException('Data dari Wikibuku tidak dapat dibaca.');
    }
  }

  Future<List<Resep>> _unduhSemua() async {
    final daftar = <Resep>[];
    var lanjutan = <String, String>{};

    // API memberi paling banyak 50 halaman sekali minta. Bila masih ada
    // sisanya, jawaban memuat "continue" untuk permintaan berikutnya.
    for (var putaran = 0; putaran < 5; putaran++) {
      final json = await _minta(lanjutan);
      if (json.containsKey('error')) {
        throw const ApiException('Wikibuku menolak permintaan. Coba lagi.');
      }
      final kueri = json['query'] as Map<String, dynamic>?;
      for (final halaman in kueri?['pages'] as List<dynamic>? ?? const []) {
        final resep = resepDariHalamanWiki(halaman as Map<String, dynamic>);
        if (resep != null) daftar.add(resep);
      }
      final berikutnya = json['continue'] as Map<String, dynamic>?;
      if (berikutnya == null) break;
      lanjutan = berikutnya.map((k, v) => MapEntry(k, '$v'));
    }

    daftar.sort((a, b) => a.judul.compareTo(b.judul));
    return daftar;
  }

  Future<Map<String, dynamic>> _minta(Map<String, String> lanjutan) async {
    final url = Uri.https(ApiConfig.host, ApiConfig.path, {
      'action': 'query',
      'format': 'json',
      'formatversion': '2',
      'generator': 'categorymembers',
      'gcmtitle': ApiConfig.kategori,
      'gcmnamespace': '${ApiConfig.ruangNamaResep}',
      'gcmlimit': '50',
      'prop': 'revisions',
      'rvprop': 'content',
      'rvslots': 'main',
      ...lanjutan,
    });

    final respons = await _client
        .get(url, headers: ApiConfig.header)
        .timeout(ApiConfig.batasWaktu);
    if (respons.statusCode != 200) {
      throw ApiException(
        'Wikibuku sedang bermasalah (kode ${respons.statusCode}).',
      );
    }
    return jsonDecode(utf8.decode(respons.bodyBytes)) as Map<String, dynamic>;
  }
}
