class NhaTroTable {
  int? id;
  String maNhaTro;
  String maKhuVuc;
  String tenNhaTro;
  String? tenChuTro;
  String? sdtChuTro;
  String? diaChi;
  String? phuongXa;
  String? tinhThanh;
  int trangThaiKs; // 0: Chua KS, 1: Dang KS, 2: Hoan thanh, 3: Dong cua/Vang chu
  int buocHienTai; // 1..4 (de lam tiep ban nhap dung buoc)
  double? kinhDo;
  double? viDo;
  int thoiGianKs;
  String? ghiChu;
  String? ngayCapNhat;
  int isCompleted; // 0: chua xong / nhap, 1: hoan thanh
  int isSync; // 0: chua dong bo, 1: da dong bo len C# API

  NhaTroTable({
    this.id,
    required this.maNhaTro,
    required this.maKhuVuc,
    required this.tenNhaTro,
    this.tenChuTro,
    this.sdtChuTro,
    this.diaChi,
    this.phuongXa,
    this.tinhThanh,
    this.trangThaiKs = 0,
    this.buocHienTai = 1,
    this.kinhDo,
    this.viDo,
    this.thoiGianKs = 0,
    this.ghiChu,
    this.ngayCapNhat,
    this.isCompleted = 0,
    this.isSync = 0,
  });

  factory NhaTroTable.fromJson(Map<String, dynamic> json) {
    final trangThai = (json['trangThaiKs'] as num?)?.toInt() ?? 0;
    final completedRaw = json['isCompleted'];
    final syncRaw = json['isSync'];

    return NhaTroTable(
      id: (json['id'] as num?)?.toInt(),
      maNhaTro: (json['maNhaTro'] ?? '').toString(),
      maKhuVuc: (json['maKhuVuc'] ?? 'KV01').toString(),
      tenNhaTro: (json['tenNhaTro'] ?? '').toString(),
      tenChuTro: json['tenChuTro']?.toString(),
      sdtChuTro: json['sdtChuTro']?.toString(),
      diaChi: json['diaChi']?.toString(),
      phuongXa: json['phuongXa']?.toString(),
      tinhThanh: json['tinhThanh']?.toString(),
      trangThaiKs: trangThai,
      buocHienTai: (json['buocHienTai'] as num?)?.toInt() ?? 1,
      kinhDo: (json['kinhDo'] as num?)?.toDouble(),
      viDo: (json['viDo'] as num?)?.toDouble(),
      thoiGianKs: (json['thoiGianKs'] as num?)?.toInt() ?? 0,
      ghiChu: json['ghiChu']?.toString(),
      ngayCapNhat: json['ngayCapNhat']?.toString(),
      isCompleted: completedRaw != null
          ? (completedRaw is bool ? (completedRaw ? 1 : 0) : (completedRaw as num).toInt())
          : (trangThai == 2 ? 1 : 0),
      isSync: syncRaw != null
          ? (syncRaw is bool ? (syncRaw ? 1 : 0) : (syncRaw as num).toInt())
          : (trangThai == 2 ? 1 : 0),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'maNhaTro': maNhaTro,
        'maKhuVuc': maKhuVuc,
        'tenNhaTro': tenNhaTro,
        'tenChuTro': tenChuTro,
        'sdtChuTro': sdtChuTro,
        'diaChi': diaChi,
        'phuongXa': phuongXa,
        'tinhThanh': tinhThanh,
        'trangThaiKs': trangThaiKs,
        'buocHienTai': buocHienTai,
        'kinhDo': kinhDo,
        'viDo': viDo,
        'thoiGianKs': thoiGianKs,
        'ghiChu': ghiChu,
        'ngayCapNhat': ngayCapNhat ?? DateTime.now().toIso8601String(),
        'isCompleted': isCompleted,
        'isSync': isSync,
      };
}
