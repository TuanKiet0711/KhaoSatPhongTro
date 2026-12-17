import 'package:sqflite/sqflite.dart';
import 'package:khao_sat_nha_tro/database/database_helper.dart';
import 'package:khao_sat_nha_tro/database/providers/provider_interface.dart';
import 'package:khao_sat_nha_tro/database/string_contance.dart';
import 'package:khao_sat_nha_tro/models/table/phieu_khao_sat_table.dart';

class PhieuKsProvider implements ProviderInterface<PhieuKhaoSatTable> {
  @override
  Future<void> init(Database db) async {}

  @override
  Future<void> create(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbConstants.tablePhieuKhaoSat} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        maNhaTro TEXT NOT NULL UNIQUE,
        maCtv TEXT NOT NULL,
        loaiHinh INTEGER,
        tongSoPhong INTEGER,
        soPhongTrong INTEGER,
        dienTichTrungBinh REAL,
        soNguoiToiDa INTEGER,
        giaThueThang INTEGER,
        giaPhongThapNhat INTEGER,
        giaPhongCaoNhat INTEGER,
        giaDien INTEGER,
        giaNuoc INTEGER,
        phiWifi INTEGER,
        tienCocThang INTEGER,
        coVeSinhRieng INTEGER DEFAULT 0,
        coBaiGiuXe INTEGER DEFAULT 0,
        phiGuiXe INTEGER,
        coWifi INTEGER DEFAULT 0,
        coMayLanh INTEGER DEFAULT 0,
        coBepRieng INTEGER DEFAULT 0,
        coPccc INTEGER DEFAULT 0,
        coCamera INTEGER DEFAULT 0,
        mucDoAnNinh INTEGER,
        danhGiaVeSinh INTEGER,
        ngayDongBo TEXT
      )
    ''');
  }

  @override
  Future<int> insert(PhieuKhaoSatTable item) async {
    final db = await DatabaseHelper.db.database;
    return await db.insert(
      DbConstants.tablePhieuKhaoSat,
      item.toJson()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<int> update(PhieuKhaoSatTable item) async {
    final db = await DatabaseHelper.db.database;
    return await db.update(
      DbConstants.tablePhieuKhaoSat,
      item.toJson()..remove('id'),
      where: '${DbConstants.colMaNhaTro} = ?',
      whereArgs: [item.maNhaTro],
    );
  }

  Future<void> upsert(PhieuKhaoSatTable item) async {
    final existing = await getByNhaTro(item.maNhaTro);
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
      DbConstants.tablePhieuKhaoSat,
      where: '${DbConstants.colMaNhaTro} = ?',
      whereArgs: [maNhaTro],
    );
  }

  @override
  Future<void> deleteData() async {
    final db = await DatabaseHelper.db.database;
    await db.delete(DbConstants.tablePhieuKhaoSat);
  }

  @override
  Future<List<PhieuKhaoSatTable>> getAll() async {
    final db = await DatabaseHelper.db.database;
    final maps = await db.query(DbConstants.tablePhieuKhaoSat);
    return maps.map((e) => PhieuKhaoSatTable.fromJson(e)).toList();
  }

  Future<PhieuKhaoSatTable?> getByNhaTro(String maNhaTro) async {
    final db = await DatabaseHelper.db.database;
    final maps = await db.query(
      DbConstants.tablePhieuKhaoSat,
      where: '${DbConstants.colMaNhaTro} = ?',
      whereArgs: [maNhaTro],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return PhieuKhaoSatTable.fromJson(maps.first);
  }
}
