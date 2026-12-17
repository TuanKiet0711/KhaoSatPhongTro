class KhuVucTable {
  int? id;
  String maKhuVuc;
  String tenKhuVuc;
  String? quanHuyen;
  String? tinhThanh;
  String? maCtvPhuTrach;

  KhuVucTable({
    this.id,
    required this.maKhuVuc,
    required this.tenKhuVuc,
    this.quanHuyen,
    this.tinhThanh,
    this.maCtvPhuTrach,
  });

  factory KhuVucTable.fromJson(Map<String, dynamic> json) {
    return KhuVucTable(
      id: json['id'] as int?,
      maKhuVuc: (json['maKhuVuc'] ?? '').toString(),
      tenKhuVuc: (json['tenKhuVuc'] ?? '').toString(),
      quanHuyen: json['quanHuyen']?.toString(),
      tinhThanh: json['tinhThanh']?.toString(),
      maCtvPhuTrach: json['maCtvPhuTrach']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'maKhuVuc': maKhuVuc,
        'tenKhuVuc': tenKhuVuc,
        'quanHuyen': quanHuyen,
        'tinhThanh': tinhThanh,
        'maCtvPhuTrach': maCtvPhuTrach,
      };
}
