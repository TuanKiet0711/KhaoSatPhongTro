import 'package:sqflite/sqflite.dart';
import 'package:khao_sat_nha_tro/database/database_helper.dart';
import 'package:khao_sat_nha_tro/database/providers/provider_interface.dart';
import 'package:khao_sat_nha_tro/database/string_contance.dart';
import 'package:khao_sat_nha_tro/models/table/khu_vuc_table.dart';

class KhuVucProvider implements ProviderInterface<KhuVucTable> {
  @override
  Future<void> init(Database db) async {}

  @override
  Future<void> create(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbConstants.tableKhuVuc} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        maKhuVuc TEXT NOT NULL UNIQUE,
        tenKhuVuc TEXT NOT NULL,
        quanHuyen TEXT,
        tinhThanh TEXT,
        maCtvPhuTrach TEXT
      )
    ''');
  }

  @override
  Future<int> insert(KhuVucTable item) async {
    final db = await DatabaseHelper.db.database;
    return await db.insert(
      DbConstants.tableKhuVuc,
      item.toJson()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertBatch(List<KhuVucTable> items) async {
    final db = await DatabaseHelper.db.database;
    final batch = db.batch();
    for (final item in items) {
      batch.insert(
        DbConstants.tableKhuVuc,
        item.toJson()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<int> update(KhuVucTable item) async {
    final db = await DatabaseHelper.db.database;
    return await db.update(
      DbConstants.tableKhuVuc,
      item.toJson()..remove('id'),
      where: '${DbConstants.colMaKhuVuc} = ?',
      whereArgs: [item.maKhuVuc],
    );
  }

  @override
  Future<int> delete(String maKhuVuc) async {
    final db = await DatabaseHelper.db.database;
    return await db.delete(
      DbConstants.tableKhuVuc,
      where: '${DbConstants.colMaKhuVuc} = ?',
      whereArgs: [maKhuVuc],
    );
  }

  @override
  Future<void> deleteData() async {
    final db = await DatabaseHelper.db.database;
    await db.delete(DbConstants.tableKhuVuc);
  }

  @override
  Future<List<KhuVucTable>> getAll() async {
    final db = await DatabaseHelper.db.database;
    final maps = await db.query(DbConstants.tableKhuVuc, orderBy: 'maKhuVuc ASC');
    return maps.map((e) => KhuVucTable.fromJson(e)).toList();
  }

  Future<KhuVucTable?> getByCode(String maKhuVuc) async {
    final db = await DatabaseHelper.db.database;
    final maps = await db.query(
      DbConstants.tableKhuVuc,
      where: '${DbConstants.colMaKhuVuc} = ?',
      whereArgs: [maKhuVuc],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return KhuVucTable.fromJson(maps.first);
  }
}
