class TrangThaiKhaoSat {
  static const int chuaKhaoSat = 0;
  static const int dangKhaoSat = 1;
  static const int hoanThanh = 2;
  static const int dongCuaVangChu = 3;

  static String label(int status) {
    switch (status) {
      case dangKhaoSat:
        return 'Đang khảo sát';
      case hoanThanh:
        return 'Hoàn thành';
      case dongCuaVangChu:
        return 'Đóng cửa / Vắng chủ';
      default:
        return 'Chưa khảo sát';
    }
  }
}

class LoaiHinhNhaTro {
  static const int dayTro = 1;
  static const int chungCuMini = 2;
  static const int oChungChu = 3;

  static String label(int? value) {
    switch (value) {
      case dayTro:
        return 'Dãy trọ sinh viên';
      case chungCuMini:
        return 'Chung cư mini';
      case oChungChu:
        return 'Ở chung chủ';
      default:
        return 'Chưa chọn';
    }
  }
}
