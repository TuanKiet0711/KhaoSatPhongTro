import 'package:khao_sat_nha_tro/models/table/nha_tro_table.dart';
import 'package:khao_sat_nha_tro/models/table/phieu_khao_sat_table.dart';
import 'package:khao_sat_nha_tro/models/table/phong_tro_table.dart';

class SyncKhaoSatRequest {
  final NhaTroTable nhaTro;
  final PhieuKhaoSatTable phieuKhaoSat;
  final List<PhongTroTable> phongTros;

  SyncKhaoSatRequest({
    required this.nhaTro,
    required this.phieuKhaoSat,
    required this.phongTros,
  });

  Map<String, dynamic> toJson() => {
        'nhaTro': {
          'maNhaTro': nhaTro.maNhaTro,
          'maKhuVuc': nhaTro.maKhuVuc,
          'tenNhaTro': nhaTro.tenNhaTro,
          'tenChuTro': nhaTro.tenChuTro,
          'sdtChuTro': nhaTro.sdtChuTro,
          'diaChi': nhaTro.diaChi,
          'phuongXa': nhaTro.phuongXa,
          'tinhThanh': nhaTro.tinhThanh,
          'trangThaiKs': nhaTro.trangThaiKs,
          'buocHienTai': nhaTro.buocHienTai,
          'kinhDo': nhaTro.kinhDo,
          'viDo': nhaTro.viDo,
          'thoiGianKs': nhaTro.thoiGianKs,
          'ghiChu': nhaTro.ghiChu,
        },
        'phieuKhaoSat': phieuKhaoSat.toApiJson(),
        'phongTros': phongTros.map((e) => e.toApiJson()).toList(),
      };
}
