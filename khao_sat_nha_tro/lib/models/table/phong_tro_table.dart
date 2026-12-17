class PhongTroTable {
  int? id;
  String maNhaTro;
  String soPhong;
  double? dienTich;
  int? giaPhong;
  int soNguoiO;
  int daCoNguoiThue; // 0: Trong, 1: Da thue

  PhongTroTable({
    this.id,
    required this.maNhaTro,
    required this.soPhong,
    this.dienTich,
    this.giaPhong,
    this.soNguoiO = 0,
    this.daCoNguoiThue = 0,
  });

  bool get isRented => daCoNguoiThue == 1;

  factory PhongTroTable.fromJson(Map<String, dynamic> json) {
    final rentedRaw = json['daCoNguoiThue'];
    return PhongTroTable(
      id: (json['id'] as num?)?.toInt(),
      maNhaTro: (json['maNhaTro'] ?? '').toString(),
      soPhong: (json['soPhong'] ?? '').toString(),
      dienTich: (json['dienTich'] as num?)?.toDouble(),
      giaPhong: (json['giaPhong'] as num?)?.toInt(),
      soNguoiO: (json['soNguoiO'] as num?)?.toInt() ?? 0,
      daCoNguoiThue: rentedRaw is bool
          ? (rentedRaw ? 1 : 0)
          : ((rentedRaw as num?)?.toInt() ?? 0),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'maNhaTro': maNhaTro,
        'soPhong': soPhong,
        'dienTich': dienTich,
        'giaPhong': giaPhong,
        'soNguoiO': soNguoiO,
        'daCoNguoiThue': daCoNguoiThue,
      };

  Map<String, dynamic> toApiJson() => {
        'soPhong': soPhong,
        'dienTich': dienTich,
        'giaPhong': giaPhong,
        'soNguoiO': soNguoiO,
        'daCoNguoiThue': daCoNguoiThue == 1,
      };
}
