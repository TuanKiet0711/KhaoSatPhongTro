import 'package:sqflite/sqflite.dart';
import 'package:khao_sat_nha_tro/database/database_helper.dart';
import 'package:khao_sat_nha_tro/database/providers/provider_interface.dart';
import 'package:khao_sat_nha_tro/database/string_contance.dart';
import 'package:khao_sat_nha_tro/models/table/phong_tro_table.dart';

class PhongTroProvider implements ProviderInterface<PhongTroTable> {
  @override
  Future<void> init(Database db) async {}

  @override
  Future<void> create(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbConstants.tablePhongTro} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        maNhaTro TEXT NOT NULL,
        soPhong TEXT NOT NULL,
        dienTich REAL,
        giaPhong INTEGER,
        soNguoiO INTEGER DEFAULT 0,
        daCoNguoiThue INTEGER DEFAULT 0
      )
    ''');
  }

  @override
  Future<int> insert(PhongTroTable item) async {
    final db = await DatabaseHelper.db.database;
    return await db.insert(
      DbConstants.tablePhongTro,
      item.toJson()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<int> update(PhongTroTable item) async {
    final db = await DatabaseHelper.db.database;
    return await db.update(
      DbConstants.tablePhongTro,
      item.toJson()..remove('id'),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  @override
  Future<int> delete(String id) async {
    final db = await DatabaseHelper.db.database;
    return await db.delete(
      DbConstants.tablePhongTro,
      where: 'id = ?',
      whereArgs: [int.tryParse(id) ?? -1],
    );
  }

  Future<void> replaceByNhaTro(String maNhaTro, List<PhongTroTable> rooms) async {
    final db = await DatabaseHelper.db.database;
    await db.delete(
      DbConstants.tablePhongTro,
      where: '${DbConstants.colMaNhaTro} = ?',
      whereArgs: [maNhaTro],
    );
    final batch = db.batch();
    for (final room in rooms) {
      room.maNhaTro = maNhaTro;
      batch.insert(DbConstants.tablePhongTro, room.toJson()..remove('id'));
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<void> deleteData() async {
    final db = await DatabaseHelper.db.database;
    await db.delete(DbConstants.tablePhongTro);
  }

  @override
  Future<List<PhongTroTable>> getAll() async {
    final db = await DatabaseHelper.db.database;
    final maps = await db.query(DbConstants.tablePhongTro);
    return maps.map((e) => PhongTroTable.fromJson(e)).toList();
  }

  Future<List<PhongTroTable>> getByNhaTro(String maNhaTro) async {
    final db = await DatabaseHelper.db.database;
    final maps = await db.query(
      DbConstants.tablePhongTro,
      where: '${DbConstants.colMaNhaTro} = ?',
      whereArgs: [maNhaTro],
      orderBy: 'soPhong ASC',
    );
    return maps.map((e) => PhongTroTable.fromJson(e)).toList();
  }
}
