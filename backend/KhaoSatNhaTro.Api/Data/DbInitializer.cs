using KhaoSatNhaTro.Api.Models.Entities;

namespace KhaoSatNhaTro.Api.Data;

public static class DbInitializer
{
    public static void Seed(AppDbContext db)
    {
        db.Database.EnsureCreated();

        if (!db.Users.Any())
        {
            db.Users.AddRange(
                new User
                {
                    MaCtv = "CTV01",
                    MatKhau = "123456",
                    HoTen = "Nguyễn Văn An",
                    SoDienThoai = "0901234567"
                },
                new User
                {
                    MaCtv = "CTV02",
                    MatKhau = "123456",
                    HoTen = "Trần Thị Bình",
                    SoDienThoai = "0912345678"
                }
            );
            db.SaveChanges();
        }

        if (!db.KhuVucs.Any())
        {
            db.KhuVucs.AddRange(
                new KhuVuc
                {
                    MaKhuVuc = "KV01",
                    TenKhuVuc = "Phường 17 - Gò Vấp",
                    QuanHuyen = "Gò Vấp",
                    TinhThanh = "TP. Hồ Chí Minh",
                    MaCtvPhuTrach = "CTV01"
                },
                new KhuVuc
                {
                    MaKhuVuc = "KV02",
                    TenKhuVuc = "Phường Linh Trung",
                    QuanHuyen = "TP. Thủ Đức",
                    TinhThanh = "TP. Hồ Chí Minh",
                    MaCtvPhuTrach = "CTV01"
                }
            );
            db.SaveChanges();
        }

        if (!db.NhaTros.Any())
        {
            var today = DateTime.Today;
            db.NhaTros.AddRange(
                new NhaTro
                {
                    MaNhaTro = "NT001",
                    MaKhuVuc = "KV01",
                    TenNhaTro = "Nhà trọ An Bình",
                    TenChuTro = "Chú Bảy Bình",
                    SdtChuTro = "0909111222",
                    DiaChi = "25 Nguyễn Văn Lượng",
                    PhuongXa = "Gò Vấp",
                    TinhThanh = "TP. Hồ Chí Minh",
                    TrangThaiKs = 1,
                    BuocHienTai = 2,
                    KinhDo = 106.678912,
                    ViDo = 10.838421,
                    ThoiGianKs = 140,
                    GhiChu = "Đang khảo sát dở bước 2",
                    NgayCapNhat = today.AddHours(10).AddMinutes(30)
                },
                new NhaTro
                {
                    MaNhaTro = "NT002",
                    MaKhuVuc = "KV01",
                    TenNhaTro = "Nhà trọ Minh Tâm",
                    TenChuTro = "Cô Tâm",
                    SdtChuTro = "0909333444",
                    DiaChi = "112 Lê Đức Thọ",
                    PhuongXa = "Gò Vấp",
                    TinhThanh = "TP. Hồ Chí Minh",
                    TrangThaiKs = 2,
                    BuocHienTai = 4,
                    KinhDo = 106.674210,
                    ViDo = 10.841102,
                    ThoiGianKs = 260,
                    GhiChu = "Nhà trọ sạch sẽ, gần đại học",
                    NgayCapNhat = today.AddHours(10).AddMinutes(15)
                },
                new NhaTro
                {
                    MaNhaTro = "NT003",
                    MaKhuVuc = "KV01",
                    TenNhaTro = "Nhà trọ Hoa Mai",
                    TenChuTro = "Anh Hoàng",
                    SdtChuTro = "0909555666",
                    DiaChi = "48 Phan Văn Trị",
                    PhuongXa = "Gò Vấp",
                    TinhThanh = "TP. Hồ Chí Minh",
                    TrangThaiKs = 2,
                    BuocHienTai = 4,
                    KinhDo = 106.685120,
                    ViDo = 10.829540,
                    ThoiGianKs = 215,
                    GhiChu = "Có camera cổng ra vào",
                    NgayCapNhat = today.AddHours(9).AddMinutes(30)
                },
                new NhaTro
                {
                    MaNhaTro = "NT004",
                    MaKhuVuc = "KV02",
                    TenNhaTro = "Nhà trọ Sinh Viên Xanh",
                    TenChuTro = "Chị Lan",
                    SdtChuTro = "0909777888",
                    DiaChi = "88 Hoàng Diệu 2",
                    PhuongXa = "Linh Trung",
                    TinhThanh = "TP. Hồ Chí Minh",
                    TrangThaiKs = 0,
                    BuocHienTai = 1,
                    NgayCapNhat = today.AddHours(8)
                },
                new NhaTro
                {
                    MaNhaTro = "NT005",
                    MaKhuVuc = "KV02",
                    TenNhaTro = "Ký túc xá Tư nhân Phú Mỹ",
                    TenChuTro = "Ông Phú",
                    SdtChuTro = "0909999000",
                    DiaChi = "15 Kha Vạn Cân",
                    PhuongXa = "Linh Trung",
                    TinhThanh = "TP. Hồ Chí Minh",
                    TrangThaiKs = 0,
                    BuocHienTai = 1,
                    NgayCapNhat = today.AddHours(8)
                }
            );
            db.SaveChanges();
        }

        if (!db.PhieuKhaoSats.Any())
        {
            db.PhieuKhaoSats.AddRange(
                new PhieuKhaoSat
                {
                    MaNhaTro = "NT001",
                    MaCtv = "CTV01",
                    LoaiHinh = 1,
                    TongSoPhong = 12,
                    SoPhongTrong = 2,
                    DienTichTrungBinh = 20,
                    SoNguoiToiDa = 3,
                    GiaThueThang = 2500000,
                    GiaPhongThapNhat = 2300000,
                    GiaPhongCaoNhat = 2800000,
                    GiaDien = 3500,
                    GiaNuoc = 18000,
                    PhiWifi = 50000,
                    TienCocThang = 1,
                    CoVeSinhRieng = true,
                    CoBaiGiuXe = true,
                    PhiGuiXe = 100000,
                    CoWifi = true,
                    CoMayLanh = false,
                    CoBepRieng = false,
                    CoPccc = true,
                    CoCamera = true,
                    MucDoAnNinh = 4,
                    DanhGiaVeSinh = 4
                },
                new PhieuKhaoSat
                {
                    MaNhaTro = "NT002",
                    MaCtv = "CTV01",
                    LoaiHinh = 1,
                    TongSoPhong = 14,
                    SoPhongTrong = 2,
                    DienTichTrungBinh = 20,
                    SoNguoiToiDa = 3,
                    GiaThueThang = 2500000,
                    GiaPhongThapNhat = 2200000,
                    GiaPhongCaoNhat = 2800000,
                    GiaDien = 3500,
                    GiaNuoc = 18000,
                    PhiWifi = 50000,
                    TienCocThang = 1,
                    CoVeSinhRieng = true,
                    CoBaiGiuXe = true,
                    PhiGuiXe = 100000,
                    CoWifi = true,
                    CoMayLanh = false,
                    CoBepRieng = false,
                    CoPccc = true,
                    CoCamera = true,
                    MucDoAnNinh = 4,
                    DanhGiaVeSinh = 5
                },
                new PhieuKhaoSat
                {
                    MaNhaTro = "NT003",
                    MaCtv = "CTV01",
                    LoaiHinh = 2,
                    TongSoPhong = 10,
                    SoPhongTrong = 1,
                    DienTichTrungBinh = 22,
                    SoNguoiToiDa = 2,
                    GiaThueThang = 3000000,
                    GiaPhongThapNhat = 2800000,
                    GiaPhongCaoNhat = 3400000,
                    GiaDien = 3800,
                    GiaNuoc = 20000,
                    PhiWifi = 80000,
                    TienCocThang = 1,
                    CoVeSinhRieng = true,
                    CoBaiGiuXe = true,
                    PhiGuiXe = 120000,
                    CoWifi = true,
                    CoMayLanh = true,
                    CoBepRieng = true,
                    CoPccc = true,
                    CoCamera = true,
                    MucDoAnNinh = 5,
                    DanhGiaVeSinh = 4
                }
            );
            db.SaveChanges();
        }

        if (!db.PhongTros.Any())
        {
            db.PhongTros.AddRange(
                new PhongTro { MaNhaTro = "NT002", SoPhong = "P101", DienTich = 20, GiaPhong = 2500000, SoNguoiO = 2, DaCoNguoiThue = true },
                new PhongTro { MaNhaTro = "NT002", SoPhong = "P102", DienTich = 20, GiaPhong = 2500000, SoNguoiO = 0, DaCoNguoiThue = false },
                new PhongTro { MaNhaTro = "NT003", SoPhong = "P201", DienTich = 22, GiaPhong = 3000000, SoNguoiO = 2, DaCoNguoiThue = true }
            );
            db.SaveChanges();
        }
    }
}
