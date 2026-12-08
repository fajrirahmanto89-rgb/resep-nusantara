import 'package:sqflite/sqflite.dart';

import '../models/resep.dart';
import '../models/simpanan.dart';
import 'database_helper.dart';
import 'resep_cloud_service.dart';

/// Menggabungkan SQLite (cache di ponsel) dan Firestore (cloud).
///
/// Setiap perubahan ditulis ke SQLite lebih dulu dengan `tersinkron = 0`,
/// sehingga aplikasi tetap bisa dipakai tanpa internet. [sinkronkan] lalu
/// mengirim perubahan yang tertunda dan mengambil data terbaru dari cloud.
class ResepRepository {
  ResepRepository(this._dbHelper, this._cloud);

  final DatabaseHelper _dbHelper;
  final ResepCloudService _cloud;

  // ---------------------------------------------------------------- Lokal

  Future<List<Resep>> ambilResep(String uid) async {
    final db = await _dbHelper.database;
    final baris = await db.query(
      'resep',
      where: 'uid = ? AND dihapus = 0',
      whereArgs: [uid],
      orderBy: 'diperbarui DESC',
    );
    return baris.map(Resep.dariBarisDb).toList();
  }

  Future<Map<String, Simpanan>> ambilSimpanan(String uid) async {
    final db = await _dbHelper.database;
    final baris = await db.query(
      'simpanan',
      where: 'uid = ?',
      whereArgs: [uid],
    );
    return {
      for (final b in baris) b['resepId']! as String: Simpanan.fromJson(b),
    };
  }

  Future<void> simpanResep(String uid, Resep resep) async {
    final db = await _dbHelper.database;
    await db.insert('resep', {
      ...resep.toBarisDb(),
      'uid': uid,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Resep hanya ditandai terhapus; barisnya dibuang setelah penghapusan di
  /// Firestore berhasil. Favorit dan catatannya ikut dikosongkan.
  Future<void> hapusResep(String uid, String id) async {
    final db = await _dbHelper.database;
    await db.transaction((trx) async {
      await trx.update(
        'resep',
        {'dihapus': 1, 'tersinkron': 0},
        where: 'uid = ? AND id = ?',
        whereArgs: [uid, id],
      );
      await trx.update(
        'simpanan',
        {
          'favorit': 0,
          'catatan': '',
          'tersinkron': 0,
          'diperbarui': DateTime.now().millisecondsSinceEpoch,
        },
        where: 'uid = ? AND resepId = ?',
        whereArgs: [uid, id],
      );
    });
  }

  Future<void> simpanSimpanan(String uid, Simpanan simpanan) async {
    final db = await _dbHelper.database;
    await db.insert('simpanan', {
      ...simpanan.toBarisDb(),
      'uid': uid,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // --------------------------------------------------------- Sinkronisasi

  /// Melempar exception bila cloud tidak terjangkau; data lokal tetap aman.
  /// Jangan dijalankan bersamaan; ResepProvider yang mengatur gilirannya.
  Future<void> sinkronkan(String uid) async {
    await _kirimTertunda(uid);
    await _unduh(uid);
  }

  Future<void> _kirimTertunda(String uid) async {
    final db = await _dbHelper.database;

    final resepTertunda = await db.query(
      'resep',
      where: 'uid = ? AND tersinkron = 0',
      whereArgs: [uid],
    );
    for (final baris in resepTertunda) {
      final resep = Resep.dariBarisDb(baris);
      if (baris['dihapus'] == 1) {
        await _cloud.hapusResep(uid, resep.id);
        await db.delete(
          'resep',
          where: 'uid = ? AND id = ? AND dihapus = 1',
          whereArgs: [uid, resep.id],
        );
      } else {
        await _cloud.simpanResep(uid, resep);
        // Syarat `diperbarui` mencegah baris yang diedit lagi selama
        // pengiriman ikut ditandai sudah terkirim.
        await db.update(
          'resep',
          {'tersinkron': 1},
          where: 'uid = ? AND id = ? AND diperbarui = ? AND dihapus = 0',
          whereArgs: [uid, resep.id, baris['diperbarui']],
        );
      }
    }

    final simpananTertunda = await db.query(
      'simpanan',
      where: 'uid = ? AND tersinkron = 0',
      whereArgs: [uid],
    );
    for (final baris in simpananTertunda) {
      final simpanan = Simpanan.fromJson(baris);
      await _cloud.simpanSimpanan(uid, simpanan);
      await db.update(
        'simpanan',
        {'tersinkron': 1},
        where: 'uid = ? AND resepId = ? AND diperbarui = ?',
        whereArgs: [uid, simpanan.resepId, baris['diperbarui']],
      );
    }
  }

  /// Mengganti cache dengan isi cloud, kecuali baris yang masih tertunda.
  Future<void> _unduh(String uid) async {
    final daftarResep = await _cloud.ambilResep(uid);
    final daftarSimpanan = await _cloud.ambilSimpanan(uid);

    final db = await _dbHelper.database;
    await db.transaction((trx) async {
      for (final tabel in ['resep', 'simpanan']) {
        await trx.delete(
          tabel,
          where: 'uid = ? AND tersinkron = 1',
          whereArgs: [uid],
        );
      }
      for (final resep in daftarResep) {
        await trx.insert('resep', {
          ...resep.toBarisDb(),
          'uid': uid,
          'tersinkron': 1,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      for (final simpanan in daftarSimpanan) {
        await trx.insert('simpanan', {
          ...simpanan.toBarisDb(),
          'uid': uid,
          'tersinkron': 1,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    });
  }
}
