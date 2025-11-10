// lib/database_helper.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'models/sarana_model.dart'; // Import model

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('sarana_collector.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    final idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    final textType = 'TEXT NOT NULL';
    final doubleType = 'REAL NOT NULL';
    final intType = 'INTEGER NOT NULL';

    // PASTIKAN BARIS INI BENAR MENGGUNAKAN SaranaFields.tableName
    await db.execute('''
      CREATE TABLE ${SaranaFields.tableName} ( 
        ${SaranaFields.id} $idType,
        ${SaranaFields.namaOdtwa} $textType,
        ${SaranaFields.namaSarana} $textType,
        ${SaranaFields.lokasiLat} $doubleType,
        ${SaranaFields.lokasiLon} $doubleType,
        ${SaranaFields.kondisi} $textType,
        ${SaranaFields.bangunan} $textType,
        ${SaranaFields.tahunBangun} $intType,
        ${SaranaFields.sumberDana} $textType,
        ${SaranaFields.fotoPath} $textType,
        ${SaranaFields.fotoLat} $doubleType,
        ${SaranaFields.fotoLon} $doubleType,
        ${SaranaFields.waktuInput} $textType 
      )
      ''');
  }

  Future<Sarana> create(Sarana sarana) async {
    final db = await instance.database;
    
    // PASTIKAN BARIS INI BENAR MENGGUNAKAN SaranaFields.tableName
    final id = await db.insert(SaranaFields.tableName, sarana.toJson()); 
    return sarana.copyWith(id: id); 
  }

  Future<List<Sarana>> readAllSarana() async {
    final db = await instance.database;
    
    final orderBy = '${SaranaFields.waktuInput} DESC'; 
    // PASTIKAN BARIS INI BENAR MENGGUNAKAN SaranaFields.tableName
    final result = await db.query(SaranaFields.tableName, orderBy: orderBy); 

    return result.map((json) => Sarana.fromJson(json)).toList();
  }

  Future close() async {
    final db = await instance.database;
    _database = null; 
    db.close();
  }
  // 7. Operasi READ ONE (Mengambil Satu Data Berdasarkan ID)
Future<Sarana> readSarana(int id) async {
  final db = await instance.database;

  final maps = await db.query(
    SaranaFields.tableName,
    columns: SaranaFields.values,
    where: '${SaranaFields.id} = ?', // Menggunakan placeholder untuk keamanan
    whereArgs: [id],
  );

  if (maps.isNotEmpty) {
    return Sarana.fromJson(maps.first);
  } else {
    throw Exception('ID $id tidak ditemukan');
  }
}

// 8. Operasi UPDATE (Mengubah Data)
Future<int> update(Sarana sarana) async {
  final db = await instance.database;
  
  // Mengupdate data berdasarkan ID
  return db.update(
    SaranaFields.tableName,
    sarana.toJson(),
    where: '${SaranaFields.id} = ?',
    whereArgs: [sarana.id],
  );
}

// 9. Operasi DELETE (Menghapus Data)
Future<int> delete(int id) async {
  final db = await instance.database;

  // Hapus item dari database
  return await db.delete(
    SaranaFields.tableName,
    where: '${SaranaFields.id} = ?',
    whereArgs: [id],
  );
}
}