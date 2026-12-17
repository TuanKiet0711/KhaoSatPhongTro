import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:khao_sat_nha_tro/database/providers/khu_vuc_provider.dart';
import 'package:khao_sat_nha_tro/database/providers/nha_tro_provider.dart';
import 'package:khao_sat_nha_tro/database/providers/phieu_ks_provider.dart';
import 'package:khao_sat_nha_tro/database/providers/phong_tro_provider.dart';
import 'package:khao_sat_nha_tro/database/string_contance.dart';
import 'package:khao_sat_nha_tro/models/table/khu_vuc_table.dart';
import 'package:khao_sat_nha_tro/models/table/nha_tro_table.dart';
import 'package:khao_sat_nha_tro/models/table/phieu_khao_sat_table.dart';
import 'package:khao_sat_nha_tro/models/table/phong_tro_table.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper db = DatabaseHelper._();

  Database? _database;
  Future<Database>? _opening;

  final khuVucProvider = KhuVucProvider();
  final nhaTroProvider = NhaTroProvider();
  final phongTroProvider = PhongTroProvider();
  final phieuKsProvider = PhieuKsProvider();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _opening ??= initDB();
    _database = await _opening!;
    return _database!;
  }

  Future<Database> initDB() async {
    late final String dbPath;
    if (kIsWeb) {
      dbPath = DbConstants.dbName;
    } else {
      final docsDir = await getApplicationDocumentsDirectory();
      dbPath = join(docsDir.path, DbConstants.dbName);
    }

    return await openDatabase(
      dbPath,
      version: DbConstants.dbVersion,
      onCreate: (Database db, int version) async {
        await khuVucProvider.create(db);
        await nhaTroProvider.create(db);
        await phongTroProvider.create(db);
        await phieuKsProvider.create(db);
      },
      onOpen: (Database db) async {
        await khuVucProvider.init(db);
        await nhaTroProvider.init(db);
        await phongTroProvider.init(db);
        await phieuKsProvider.init(db);
      },
    );
  }

  /// An toàn khi nâng cấp schema: kiểm tra cột tồn tại trước khi ALTER TABLE
  Future<void> addColumnIfNotExists(
    Database db,
    String tableName,
    String columnName,
    String columnDefinition,
  ) async {
    final columns = await db.rawQuery('PRAGMA table_info($tableName)');
    final exists = columns.any((col) => col['name'] == columnName);
    if (!exists) {
      await db.execute(
        'ALTER TABLE $tableName ADD COLUMN $columnName $columnDefinition',
      );
    }
  }

  /// Xóa toàn bộ dữ liệu các bảng cục bộ
  Future<void> cleanDb() async {
    await phongTroProvider.deleteData();
    await phieuKsProvider.deleteData();
    await nhaTroProvider.deleteData();
    await khuVucProvider.deleteData();
  }

  /// Dữ liệu mẫu cục bộ khớp Figma để dùng thử Offline ngay cả khi chưa bật Backend
  Future<void> seedOfflineSampleData({String maCtv = 'CTV01'}) async {
    final existing = await nhaTroProvider.getAll();
    if (existing.isNotEmpty) return;

    final now = DateTime.now();
    final todayBase = DateTime(now.year, now.month, now.day);

    await khuVucProvider.insertBatch([
      KhuVucTable(
        maKhuVuc: 'KV01',
        tenKhuVuc: 'Phường 17 - Gò Vấp',
        quanHuyen: 'Gò Vấp',
        tinhThanh: 'TP. Hồ Chí Minh',
        maCtvPhuTrach: maCtv,
      ),
      KhuVucTable(
        maKhuVuc: 'KV02',
        tenKhuVuc: 'Phường Linh Trung',
        quanHuyen: 'TP. Thủ Đức',
        tinhThanh: 'TP. Hồ Chí Minh',
        maCtvPhuTrach: maCtv,
      ),
    ]);

    await nhaTroProvider.insertBatch([
      NhaTroTable(
        maNhaTro: 'NT001',
        maKhuVuc: 'KV01',
        tenNhaTro: 'Nhà trọ An Bình',
        tenChuTro: 'Chú Bảy Bình',
        sdtChuTro: '0909111222',
        diaChi: '25 Nguyễn Văn Lượng',
        phuongXa: 'Gò Vấp',
        tinhThanh: 'TP. Hồ Chí Minh',
        trangThaiKs: 1,
        buocHienTai: 2,
        kinhDo: 106.678912,
        viDo: 10.838421,
        thoiGianKs: 140,
        ghiChu: 'Đang làm dở ở bước 2',
        ngayCapNhat: todayBase.add(const Duration(hours: 10, minutes: 30)).toIso8601String(),
        isCompleted: 0,
        isSync: 0,
      ),
      NhaTroTable(
        maNhaTro: 'NT002',
        maKhuVuc: 'KV01',
        tenNhaTro: 'Nhà trọ Minh Tâm',
        tenChuTro: 'Cô Tâm',
        sdtChuTro: '0909333444',
        diaChi: '112 Lê Đức Thọ',
        phuongXa: 'Gò Vấp',
        tinhThanh: 'TP. Hồ Chí Minh',
        trangThaiKs: 2,
        buocHienTai: 4,
        kinhDo: 106.674210,
        viDo: 10.841102,
        thoiGianKs: 260,
        ghiChu: 'Nhà trọ sạch sẽ, gần trường',
        ngayCapNhat: todayBase.add(const Duration(hours: 10, minutes: 15)).toIso8601String(),
        isCompleted: 1,
        isSync: 1,
      ),
      NhaTroTable(
        maNhaTro: 'NT003',
        maKhuVuc: 'KV01',
        tenNhaTro: 'Nhà trọ Hoa Mai',
        tenChuTro: 'Anh Hoàng',
        sdtChuTro: '0909555666',
        diaChi: '48 Phan Văn Trị',
        phuongXa: 'Gò Vấp',
        tinhThanh: 'TP. Hồ Chí Minh',
        trangThaiKs: 2,
        buocHienTai: 4,
        kinhDo: 106.685120,
        viDo: 10.829540,
        thoiGianKs: 215,
        ghiChu: 'Có camera an ninh cổng ra vào',
        ngayCapNhat: todayBase.add(const Duration(hours: 9, minutes: 30)).toIso8601String(),
        isCompleted: 1,
        isSync: 1,
      ),
      NhaTroTable(
        maNhaTro: 'NT004',
        maKhuVuc: 'KV02',
        tenNhaTro: 'Nhà trọ Sinh Viên Xanh',
        tenChuTro: 'Chị Lan',
        sdtChuTro: '0909777888',
        diaChi: '88 Hoàng Diệu 2',
        phuongXa: 'Linh Trung',
        tinhThanh: 'TP. Hồ Chí Minh',
        trangThaiKs: 0,
        buocHienTai: 1,
        ngayCapNhat: todayBase.add(const Duration(hours: 8)).toIso8601String(),
        isCompleted: 0,
        isSync: 0,
      ),
    ]);

    await phieuKsProvider.insert(
      PhieuKhaoSatTable(
        maNhaTro: 'NT001',
        maCtv: maCtv,
        loaiHinh: 1,
        tongSoPhong: 12,
        soPhongTrong: 2,
        dienTichTrungBinh: 20,
        soNguoiToiDa: 3,
        giaThueThang: 2500000,
        giaPhongThapNhat: 2300000,
        giaPhongCaoNhat: 2800000,
        giaDien: 3500,
        giaNuoc: 18000,
        phiWifi: 50000,
        tienCocThang: 1,
        coVeSinhRieng: 1,
        coBaiGiuXe: 1,
        phiGuiXe: 100000,
        coWifi: 1,
        coMayLanh: 0,
        coBepRieng: 0,
        coPccc: 1,
        coCamera: 1,
        mucDoAnNinh: 4,
        danhGiaVeSinh: 4,
      ),
    );

    await phieuKsProvider.insert(
      PhieuKhaoSatTable(
        maNhaTro: 'NT002',
        maCtv: maCtv,
        loaiHinh: 1,
        tongSoPhong: 14,
        soPhongTrong: 2,
        dienTichTrungBinh: 20,
        soNguoiToiDa: 3,
        giaThueThang: 2500000,
        giaPhongThapNhat: 2200000,
        giaPhongCaoNhat: 2800000,
        giaDien: 3500,
        giaNuoc: 18000,
        phiWifi: 50000,
        tienCocThang: 1,
        coVeSinhRieng: 1,
        coBaiGiuXe: 1,
        phiGuiXe: 100000,
        coWifi: 1,
        coMayLanh: 0,
        coBepRieng: 0,
        coPccc: 1,
        coCamera: 1,
        mucDoAnNinh: 4,
        danhGiaVeSinh: 5,
      ),
    );

    await phieuKsProvider.insert(
      PhieuKhaoSatTable(
        maNhaTro: 'NT003',
        maCtv: maCtv,
        loaiHinh: 2,
        tongSoPhong: 10,
        soPhongTrong: 1,
        dienTichTrungBinh: 22,
        soNguoiToiDa: 2,
        giaThueThang: 3000000,
        giaPhongThapNhat: 2800000,
        giaPhongCaoNhat: 3400000,
        giaDien: 3800,
        giaNuoc: 20000,
        phiWifi: 80000,
        tienCocThang: 1,
        coVeSinhRieng: 1,
        coBaiGiuXe: 1,
        phiGuiXe: 120000,
        coWifi: 1,
        coMayLanh: 1,
        coBepRieng: 1,
        coPccc: 1,
        coCamera: 1,
        mucDoAnNinh: 5,
        danhGiaVeSinh: 4,
      ),
    );

    await phongTroProvider.replaceByNhaTro('NT002', [
      PhongTroTable(
        maNhaTro: 'NT002',
        soPhong: 'P101',
        dienTich: 20,
        giaPhong: 2500000,
        soNguoiO: 2,
        daCoNguoiThue: 1,
      ),
      PhongTroTable(
        maNhaTro: 'NT002',
        soPhong: 'P102',
        dienTich: 20,
        giaPhong: 2500000,
        soNguoiO: 0,
        daCoNguoiThue: 0,
      ),
    ]);
  }
}
