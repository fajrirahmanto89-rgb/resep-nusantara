import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Membuka basis data SQLite dan membuat tabelnya.
///
/// Semua tabel memakai kolom `uid` supaya data beberapa akun di satu ponsel
/// tidak tercampur, dan `tersinkron` untuk menandai perubahan yang belum
/// terkirim ke Firestore.
class DatabaseHelper {
  DatabaseHelper({this.pathKhusus});

  /// Diisi oleh pengujian agar tidak memakai berkas basis data asli.
  final String? pathKhusus;

  // Yang disimpan adalah Future-nya, supaya dua pemanggil yang datang
  // bersamaan tetap memakai satu koneksi.
  Future<Database>? _membuka;

  Future<Database> get database => _membuka ??= _buka();

  Future<Database> _buka() async {
    final path =
        pathKhusus ?? join(await getDatabasesPath(), 'resep_nusantara.db');
    return openDatabase(path, version: 1, onCreate: _buatTabel);
  }

  Future<void> _buatTabel(Database db, int versi) async {
    await db.execute('''
      CREATE TABLE resep (
        uid TEXT NOT NULL,
        id TEXT NOT NULL,
        judul TEXT NOT NULL,
        deskripsi TEXT NOT NULL,
        kategori TEXT NOT NULL,
        daerah TEXT NOT NULL,
        gambar TEXT NOT NULL,
        waktuMenit INTEGER NOT NULL,
        porsi INTEGER NOT NULL,
        kesulitan TEXT NOT NULL,
        bahan TEXT NOT NULL,
        langkah TEXT NOT NULL,
        sumber TEXT NOT NULL,
        tautanSumber TEXT,
        diperbarui INTEGER NOT NULL,
        tersinkron INTEGER NOT NULL DEFAULT 0,
        dihapus INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (uid, id)
      )
    ''');
    await db.execute('''
      CREATE TABLE simpanan (
        uid TEXT NOT NULL,
        resepId TEXT NOT NULL,
        favorit INTEGER NOT NULL,
        catatan TEXT NOT NULL,
        diperbarui INTEGER NOT NULL,
        tersinkron INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (uid, resepId)
      )
    ''');
  }

  Future<void> tutup() async {
    final proses = _membuka;
    _membuka = null;
    if (proses != null) await (await proses).close();
  }
}
