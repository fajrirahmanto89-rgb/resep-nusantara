import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/resep.dart';

/// Membaca resep bawaan dari `assets/data/resep_bawaan.json`.
class ResepBawaanService {
  const ResepBawaanService();

  Future<List<Resep>> muat() async {
    final teks = await rootBundle.loadString('assets/data/resep_bawaan.json');
    return [
      for (final json in jsonDecode(teks) as List<dynamic>)
        Resep.fromJson({...json as Map<String, dynamic>, 'sumber': 'bawaan'}),
    ];
  }
}
