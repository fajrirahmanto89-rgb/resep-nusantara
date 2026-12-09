import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Membuka basis data SQLite dan membuat tabelnya.
///
/// Semua tabel memakai kolom `uid` supaya data beberapa akun di satu ponsel
/// tidak tercampur. Tabel resep dan simpanan juga memakai `tersinkron` untuk menandai perubahan yang belum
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
    return openDatabase(
      path,
      version: 2,
      onCreate: _buatTabel,
      onUpgrade: (db, lama, _) async {
        // Versi 2 menambahkan daftar belanja; data resep tidak disentuh.
        if (lama < 2) await _buatTabelBelanja(db);
      },
    );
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
    await _buatTabelBelanja(db);
  }

  /// Daftar belanja hanya disimpan di ponsel, jadi tidak perlu `tersinkron`.
  Future<void> _buatTabelBelanja(Database db) => db.execute('''
      CREATE TABLE belanja (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        uid TEXT NOT NULL,
        nama TEXT NOT NULL,
        asal TEXT NOT NULL,
        selesai INTEGER NOT NULL DEFAULT 0
      )
    ''');

  Future<void> tutup() async {
    final proses = _membuka;
    _membuka = null;
    if (proses != null) await (await proses).close();
  }
}
