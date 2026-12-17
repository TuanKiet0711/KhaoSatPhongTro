import 'package:khao_sat_nha_tro/database/database_helper.dart';
import 'package:khao_sat_nha_tro/database/providers/khu_vuc_provider.dart';
import 'package:khao_sat_nha_tro/database/providers/nha_tro_provider.dart';
import 'package:khao_sat_nha_tro/database/providers/phieu_ks_provider.dart';
import 'package:khao_sat_nha_tro/database/providers/phong_tro_provider.dart';

/// Mixin gom toàn bộ SQLite DB providers để Controller dùng qua `with BaseDbProvider`
mixin BaseDbProvider {
  KhuVucProvider get khuVucProvider => DatabaseHelper.db.khuVucProvider;
  NhaTroProvider get nhaTroProvider => DatabaseHelper.db.nhaTroProvider;
  PhongTroProvider get phongTroProvider => DatabaseHelper.db.phongTroProvider;
  PhieuKsProvider get phieuKsProvider => DatabaseHelper.db.phieuKsProvider;
}
