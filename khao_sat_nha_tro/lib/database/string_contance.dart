class DbConstants {
  DbConstants._();

  static const String dbName = 'nha_tro.db';
  static const int dbVersion = 1;

  // Table names
  static const String tableKhuVuc = 'KHU_VUC';
  static const String tableNhaTro = 'NHA_TRO';
  static const String tablePhongTro = 'PHONG_TRO';
  static const String tablePhieuKhaoSat = 'PHIEU_KHAO_SAT';

  // Common columns
  static const String colId = 'id';
  static const String colMaKhuVuc = 'maKhuVuc';
  static const String colMaNhaTro = 'maNhaTro';
  static const String colMaCtv = 'maCtv';
  static const String colIsCompleted = 'isCompleted';
  static const String colIsSync = 'isSync';
  static const String colTrangThaiKs = 'trangThaiKs';
}
