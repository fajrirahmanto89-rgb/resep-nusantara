import '../models/item_belanja.dart';
import 'database_helper.dart';

/// Daftar belanja di SQLite, terpisah untuk setiap akun.
class BelanjaService {
  BelanjaService(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<List<ItemBelanja>> ambil(String uid) async {
    final db = await _dbHelper.database;
    final baris = await db.query(
      'belanja',
      where: 'uid = ?',
      whereArgs: [uid],
      orderBy: 'id',
    );
    return baris.map(ItemBelanja.fromJson).toList();
  }

  Future<void> tambah(String uid, String nama) async {
    final db = await _dbHelper.database;
    await db.insert('belanja', {'uid': uid, 'nama': nama, 'asal': ''});
  }

  /// Bahan dari resep yang sama diganti, supaya menambahkan ulang dengan porsi
  /// lain tidak membuat isinya ganda.
  Future<void> gantiDariResep(
    String uid,
    String judulResep,
    List<String> bahan,
  ) async {
    final db = await _dbHelper.database;
    await db.transaction((trx) async {
      await trx.delete(
        'belanja',
        where: 'uid = ? AND asal = ?',
        whereArgs: [uid, judulResep],
      );
      for (final nama in bahan) {
        await trx.insert('belanja', {
          'uid': uid,
          'nama': nama,
          'asal': judulResep,
        });
      }
    });
  }

  Future<void> tandai(int id, {required bool selesai}) async {
    final db = await _dbHelper.database;
    await db.update(
      'belanja',
      {'selesai': selesai ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> hapus(int id) async {
    final db = await _dbHelper.database;
    await db.delete('belanja', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> hapusSelesai(String uid) async {
    final db = await _dbHelper.database;
    await db.delete(
      'belanja',
      where: 'uid = ? AND selesai = 1',
      whereArgs: [uid],
    );
  }
}
