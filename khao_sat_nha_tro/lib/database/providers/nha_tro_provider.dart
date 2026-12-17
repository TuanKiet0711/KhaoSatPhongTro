import 'package:sqflite/sqflite.dart';
import 'package:khao_sat_nha_tro/database/database_helper.dart';
import 'package:khao_sat_nha_tro/database/providers/provider_interface.dart';
import 'package:khao_sat_nha_tro/database/string_contance.dart';
import 'package:khao_sat_nha_tro/models/table/nha_tro_table.dart';

class NhaTroProvider implements ProviderInterface<NhaTroTable> {
  @override
  Future<void> init(Database db) async {
    await DatabaseHelper.db.addColumnIfNotExists(
      db,
      DbConstants.tableNhaTro,
      'buocHienTai',
      'INTEGER DEFAULT 1',
    );
    await DatabaseHelper.db.addColumnIfNotExists(
      db,
      DbConstants.tableNhaTro,
      'phuongXa',
      'TEXT',
    );
    await DatabaseHelper.db.addColumnIfNotExists(
      db,
      DbConstants.tableNhaTro,
      'tinhThanh',
      'TEXT',
    );
  }

  @override
  Future<void> create(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbConstants.tableNhaTro} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        maNhaTro TEXT NOT NULL UNIQUE,
        maKhuVuc TEXT NOT NULL,
        tenNhaTro TEXT NOT NULL,
        tenChuTro TEXT,
        sdtChuTro TEXT,
        diaChi TEXT,
        phuongXa TEXT,
        tinhThanh TEXT,
        trangThaiKs INTEGER DEFAULT 0,
        buocHienTai INTEGER DEFAULT 1,
        kinhDo REAL,
        viDo REAL,
        thoiGianKs INTEGER DEFAULT 0,
        ghiChu TEXT,
        ngayCapNhat TEXT,
        isCompleted INTEGER DEFAULT 0,
        isSync INTEGER DEFAULT 0
      )
    ''');
  }

  @override
  Future<int> insert(NhaTroTable item) async {
    final db = await DatabaseHelper.db.database;
    return await db.insert(
      DbConstants.tableNhaTro,
      item.toJson()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertBatch(List<NhaTroTable> items) async {
    final db = await DatabaseHelper.db.database;
    final batch = db.batch();
    for (final item in items) {
      batch.insert(
        DbConstants.tableNhaTro,
        item.toJson()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<int> update(NhaTroTable item) async {
    final db = await DatabaseHelper.db.database;
    item.ngayCapNhat = DateTime.now().toIso8601String();
    return await db.update(
      DbConstants.tableNhaTro,
      item.toJson()..remove('id'),
      where: '${DbConstants.colMaNhaTro} = ?',
      whereArgs: [item.maNhaTro],
    );
  }

  Future<void> upsert(NhaTroTable item) async {
    final existing = await getByCode(item.maNhaTro);
    if (existing == null) {
      await insert(item);
    } else {
      await update(item);
    }
  }

  @override
  Future<int> delete(String maNhaTro) async {
    final db = await DatabaseHelper.db.database;
    return await db.delete(
      DbConstants.tableNhaTro,
      where: '${DbConstants.colMaNhaTro} = ?',
      whereArgs: [maNhaTro],
    );
  }

  @override
  Future<void> deleteData() async {
    final db = await DatabaseHelper.db.database;
    await db.delete(DbConstants.tableNhaTro);
  }

  @override
  Future<List<NhaTroTable>> getAll() async {
    final db = await DatabaseHelper.db.database;
    final maps = await db.query(
      DbConstants.tableNhaTro,
      orderBy: 'ngayCapNhat DESC, id DESC',
    );
    return maps.map((e) => NhaTroTable.fromJson(e)).toList();
  }

  Future<NhaTroTable?> getByCode(String maNhaTro) async {
    final db = await DatabaseHelper.db.database;
    final maps = await db.query(
      DbConstants.tableNhaTro,
      where: '${DbConstants.colMaNhaTro} = ?',
      whereArgs: [maNhaTro],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return NhaTroTable.fromJson(maps.first);
  }

  Future<List<NhaTroTable>> getByKhuVuc(String maKhuVuc) async {
    final db = await DatabaseHelper.db.database;
    final maps = await db.query(
      DbConstants.tableNhaTro,
      where: '${DbConstants.colMaKhuVuc} = ?',
      whereArgs: [maKhuVuc],
      orderBy: 'ngayCapNhat DESC, id DESC',
    );
    return maps.map((e) => NhaTroTable.fromJson(e)).toList();
  }

  /// Bản nháp: Đang làm dở (trangThaiKs == 1 && isCompleted == 0)
  Future<List<NhaTroTable>> getDrafts() async {
    final db = await DatabaseHelper.db.database;
    final maps = await db.query(
      DbConstants.tableNhaTro,
      where: '${DbConstants.colTrangThaiKs} = 1 AND ${DbConstants.colIsCompleted} = 0',
      orderBy: 'ngayCapNhat DESC, id DESC',
    );
    return maps.map((e) => NhaTroTable.fromJson(e)).toList();
  }

  /// Đã hoàn thành (cả đã đồng bộ lẫn đang chờ đồng bộ)
  Future<List<NhaTroTable>> getCompleted() async {
    final db = await DatabaseHelper.db.database;
    final maps = await db.query(
      DbConstants.tableNhaTro,
      where: '${DbConstants.colIsCompleted} = 1',
      orderBy: 'ngayCapNhat DESC, id DESC',
    );
    return maps.map((e) => NhaTroTable.fromJson(e)).toList();
  }

  /// Phiếu đã hoàn thành nhưng chưa đồng bộ lên Backend C#
  Future<List<NhaTroTable>> getPendingSync() async {
    final db = await DatabaseHelper.db.database;
    final maps = await db.query(
      DbConstants.tableNhaTro,
      where: '${DbConstants.colIsCompleted} = 1 AND ${DbConstants.colIsSync} = 0',
      orderBy: 'ngayCapNhat DESC, id DESC',
    );
    return maps.map((e) => NhaTroTable.fromJson(e)).toList();
  }

  Future<void> markSynced(String maNhaTro) async {
    final db = await DatabaseHelper.db.database;
    await db.update(
      DbConstants.tableNhaTro,
      {
        DbConstants.colIsSync: 1,
        'ngayCapNhat': DateTime.now().toIso8601String(),
      },
      where: '${DbConstants.colMaNhaTro} = ?',
      whereArgs: [maNhaTro],
    );
  }
}
