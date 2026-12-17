class PhieuKhaoSatTable {
  int? id;
  String maNhaTro;
  String maCtv;

  // Section 1: Co so vat chat
  int? loaiHinh;
  int? tongSoPhong;
  int? soPhongTrong;
  double? dienTichTrungBinh;
  int? soNguoiToiDa;

  // Section 2: Gia & chi phi
  int? giaThueThang;
  int? giaPhongThapNhat;
  int? giaPhongCaoNhat;
  int? giaDien;
  int? giaNuoc;
  int? phiWifi;
  int? tienCocThang;

  // Section 3: Tien nghi (Figma + Plan)
  int coVeSinhRieng;
  int coBaiGiuXe;
  int? phiGuiXe;
  int coWifi;
  int coMayLanh;
  int coBepRieng;
  int coPccc;
  int coCamera;

  // Danh gia chung
  int? mucDoAnNinh;
  int? danhGiaVeSinh;
  String? ngayDongBo;

  PhieuKhaoSatTable({
    this.id,
    required this.maNhaTro,
    required this.maCtv,
    this.loaiHinh = 1,
    this.tongSoPhong,
    this.soPhongTrong,
    this.dienTichTrungBinh,
    this.soNguoiToiDa,
    this.giaThueThang,
    this.giaPhongThapNhat,
    this.giaPhongCaoNhat,
    this.giaDien,
    this.giaNuoc,
    this.phiWifi,
    this.tienCocThang,
    this.coVeSinhRieng = 0,
    this.coBaiGiuXe = 0,
    this.phiGuiXe,
    this.coWifi = 0,
    this.coMayLanh = 0,
    this.coBepRieng = 0,
    this.coPccc = 0,
    this.coCamera = 0,
    this.mucDoAnNinh = 4,
    this.danhGiaVeSinh = 4,
    this.ngayDongBo,
  });

  static int _toBit(dynamic v) {
    if (v == null) return 0;
    if (v is bool) return v ? 1 : 0;
    if (v is num) return v.toInt() != 0 ? 1 : 0;
    return 0;
  }

  factory PhieuKhaoSatTable.fromJson(Map<String, dynamic> json) {
    return PhieuKhaoSatTable(
      id: (json['id'] as num?)?.toInt(),
      maNhaTro: (json['maNhaTro'] ?? '').toString(),
      maCtv: (json['maCtv'] ?? 'CTV01').toString(),
      loaiHinh: (json['loaiHinh'] as num?)?.toInt() ?? 1,
      tongSoPhong: (json['tongSoPhong'] as num?)?.toInt(),
      soPhongTrong: (json['soPhongTrong'] as num?)?.toInt(),
      dienTichTrungBinh: (json['dienTichTrungBinh'] as num?)?.toDouble(),
      soNguoiToiDa: (json['soNguoiToiDa'] as num?)?.toInt(),
      giaThueThang: (json['giaThueThang'] as num?)?.toInt(),
      giaPhongThapNhat: (json['giaPhongThapNhat'] as num?)?.toInt(),
      giaPhongCaoNhat: (json['giaPhongCaoNhat'] as num?)?.toInt(),
      giaDien: (json['giaDien'] as num?)?.toInt(),
      giaNuoc: (json['giaNuoc'] as num?)?.toInt(),
      phiWifi: (json['phiWifi'] as num?)?.toInt(),
      tienCocThang: (json['tienCocThang'] as num?)?.toInt(),
      coVeSinhRieng: _toBit(json['coVeSinhRieng']),
      coBaiGiuXe: _toBit(json['coBaiGiuXe']),
      phiGuiXe: (json['phiGuiXe'] as num?)?.toInt(),
      coWifi: _toBit(json['coWifi']),
      coMayLanh: _toBit(json['coMayLanh']),
      coBepRieng: _toBit(json['coBepRieng']),
      coPccc: _toBit(json['coPccc']),
      coCamera: _toBit(json['coCamera']),
      mucDoAnNinh: (json['mucDoAnNinh'] as num?)?.toInt(),
      danhGiaVeSinh: (json['danhGiaVeSinh'] as num?)?.toInt(),
      ngayDongBo: json['ngayDongBo']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'maNhaTro': maNhaTro,
        'maCtv': maCtv,
        'loaiHinh': loaiHinh,
        'tongSoPhong': tongSoPhong,
        'soPhongTrong': soPhongTrong,
        'dienTichTrungBinh': dienTichTrungBinh,
        'soNguoiToiDa': soNguoiToiDa,
        'giaThueThang': giaThueThang,
        'giaPhongThapNhat': giaPhongThapNhat,
        'giaPhongCaoNhat': giaPhongCaoNhat,
        'giaDien': giaDien,
        'giaNuoc': giaNuoc,
        'phiWifi': coWifi == 1 ? phiWifi : null,
        'tienCocThang': tienCocThang,
        'coVeSinhRieng': coVeSinhRieng,
        'coBaiGiuXe': coBaiGiuXe,
        'phiGuiXe': coBaiGiuXe == 1 ? phiGuiXe : null,
        'coWifi': coWifi,
        'coMayLanh': coMayLanh,
        'coBepRieng': coBepRieng,
        'coPccc': coPccc,
        'coCamera': coCamera,
        'mucDoAnNinh': mucDoAnNinh,
        'danhGiaVeSinh': danhGiaVeSinh,
        'ngayDongBo': ngayDongBo ?? DateTime.now().toIso8601String(),
      };

  Map<String, dynamic> toApiJson() => {
        'maNhaTro': maNhaTro,
        'maCtv': maCtv,
        'loaiHinh': loaiHinh,
        'tongSoPhong': tongSoPhong,
        'soPhongTrong': soPhongTrong,
        'dienTichTrungBinh': dienTichTrungBinh,
        'soNguoiToiDa': soNguoiToiDa,
        'giaThueThang': giaThueThang,
        'giaPhongThapNhat': giaPhongThapNhat ?? giaThueThang,
        'giaPhongCaoNhat': giaPhongCaoNhat ?? giaThueThang,
        'giaDien': giaDien,
        'giaNuoc': giaNuoc,
        'phiWifi': coWifi == 1 ? phiWifi : null,
        'tienCocThang': tienCocThang,
        'coVeSinhRieng': coVeSinhRieng == 1,
        'coBaiGiuXe': coBaiGiuXe == 1,
        'phiGuiXe': coBaiGiuXe == 1 ? phiGuiXe : null,
        'coWifi': coWifi == 1,
        'coMayLanh': coMayLanh == 1,
        'coBepRieng': coBepRieng == 1,
        'coPccc': coPccc == 1,
        'coCamera': coCamera == 1,
        'mucDoAnNinh': mucDoAnNinh,
        'danhGiaVeSinh': danhGiaVeSinh,
      };

  List<String> get selectedAmenities {
    final items = <String>[];
    if (coVeSinhRieng == 1) items.add('Nhà vệ sinh riêng');
    if (coBaiGiuXe == 1) items.add('Chỗ để xe');
    if (coWifi == 1) items.add('Wi-Fi');
    if (coMayLanh == 1) items.add('Máy lạnh');
    if (coBepRieng == 1) items.add('Bếp riêng');
    if (coPccc == 1) items.add('Bình chữa cháy PCCC');
    if (coCamera == 1) items.add('Camera an ninh');
    return items;
  }
}
