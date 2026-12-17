using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace KhaoSatNhaTro.Api.Models.Entities;

[Table("Users")]
public class User
{
    [Key]
    [Column("id")]
    public int Id { get; set; }

    [Required]
    [MaxLength(50)]
    [Column("maCtv")]
    public string MaCtv { get; set; } = string.Empty;

    [Required]
    [MaxLength(255)]
    [Column("matKhau")]
    public string MatKhau { get; set; } = string.Empty;

    [MaxLength(100)]
    [Column("hoTen")]
    public string? HoTen { get; set; }

    [MaxLength(20)]
    [Column("soDienThoai")]
    public string? SoDienThoai { get; set; }

    [MaxLength(100)]
    [Column("deviceId")]
    public string? DeviceId { get; set; }
}

[Table("KhuVuc")]
public class KhuVuc
{
    [Key]
    [Column("id")]
    public int Id { get; set; }

    [Required]
    [MaxLength(50)]
    [Column("maKhuVuc")]
    public string MaKhuVuc { get; set; } = string.Empty;

    [Required]
    [MaxLength(150)]
    [Column("tenKhuVuc")]
    public string TenKhuVuc { get; set; } = string.Empty;

    [MaxLength(100)]
    [Column("quanHuyen")]
    public string? QuanHuyen { get; set; }

    [MaxLength(100)]
    [Column("tinhThanh")]
    public string? TinhThanh { get; set; }

    [MaxLength(50)]
    [Column("maCtvPhuTrach")]
    public string? MaCtvPhuTrach { get; set; }
}

[Table("NhaTro")]
public class NhaTro
{
    [Key]
    [Column("id")]
    public int Id { get; set; }

    [Required]
    [MaxLength(50)]
    [Column("maNhaTro")]
    public string MaNhaTro { get; set; } = string.Empty;

    [Required]
    [MaxLength(50)]
    [Column("maKhuVuc")]
    public string MaKhuVuc { get; set; } = string.Empty;

    [Required]
    [MaxLength(150)]
    [Column("tenNhaTro")]
    public string TenNhaTro { get; set; } = string.Empty;

    [MaxLength(100)]
    [Column("tenChuTro")]
    public string? TenChuTro { get; set; }

    [MaxLength(20)]
    [Column("sdtChuTro")]
    public string? SdtChuTro { get; set; }

    [MaxLength(255)]
    [Column("diaChi")]
    public string? DiaChi { get; set; }

    [MaxLength(100)]
    [Column("phuongXa")]
    public string? PhuongXa { get; set; }

    [MaxLength(100)]
    [Column("tinhThanh")]
    public string? TinhThanh { get; set; }

    [Column("trangThaiKs")]
    public int TrangThaiKs { get; set; } = 0;

    [Column("buocHienTai")]
    public int BuocHienTai { get; set; } = 1;

    [Column("kinhDo")]
    public double? KinhDo { get; set; }

    [Column("viDo")]
    public double? ViDo { get; set; }

    [Column("thoiGianKs")]
    public int ThoiGianKs { get; set; } = 0;

    [MaxLength(500)]
    [Column("ghiChu")]
    public string? GhiChu { get; set; }

    [Column("ngayCapNhat")]
    public DateTime NgayCapNhat { get; set; } = DateTime.Now;
}

[Table("PhongTro")]
public class PhongTro
{
    [Key]
    [Column("id")]
    public int Id { get; set; }

    [Required]
    [MaxLength(50)]
    [Column("maNhaTro")]
    public string MaNhaTro { get; set; } = string.Empty;

    [Required]
    [MaxLength(20)]
    [Column("soPhong")]
    public string SoPhong { get; set; } = string.Empty;

    [Column("dienTich")]
    public double? DienTich { get; set; }

    [Column("giaPhong")]
    public int? GiaPhong { get; set; }

    [Column("soNguoiO")]
    public int SoNguoiO { get; set; } = 0;

    [Column("daCoNguoiThue")]
    public bool DaCoNguoiThue { get; set; } = false;
}

[Table("PhieuKhaoSat")]
public class PhieuKhaoSat
{
    [Key]
    [Column("id")]
    public int Id { get; set; }

    [Required]
    [MaxLength(50)]
    [Column("maNhaTro")]
    public string MaNhaTro { get; set; } = string.Empty;

    [Required]
    [MaxLength(50)]
    [Column("maCtv")]
    public string MaCtv { get; set; } = string.Empty;

    // Section 1: Co so vat chat
    [Column("loaiHinh")]
    public int? LoaiHinh { get; set; }

    [Column("tongSoPhong")]
    public int? TongSoPhong { get; set; }

    [Column("soPhongTrong")]
    public int? SoPhongTrong { get; set; }

    [Column("dienTichTrungBinh")]
    public double? DienTichTrungBinh { get; set; }

    [Column("soNguoiToiDa")]
    public int? SoNguoiToiDa { get; set; }

    // Section 2: Gia & chi phi
    [Column("giaThueThang")]
    public int? GiaThueThang { get; set; }

    [Column("giaPhongThapNhat")]
    public int? GiaPhongThapNhat { get; set; }

    [Column("giaPhongCaoNhat")]
    public int? GiaPhongCaoNhat { get; set; }

    [Column("giaDien")]
    public int? GiaDien { get; set; }

    [Column("giaNuoc")]
    public int? GiaNuoc { get; set; }

    [Column("phiWifi")]
    public int? PhiWifi { get; set; }

    [Column("tienCocThang")]
    public int? TienCocThang { get; set; }

    // Section 3: Tien nghi (Figma + Plan)
    [Column("coVeSinhRieng")]
    public bool CoVeSinhRieng { get; set; }

    [Column("coBaiGiuXe")]
    public bool CoBaiGiuXe { get; set; }

    [Column("phiGuiXe")]
    public int? PhiGuiXe { get; set; }

    [Column("coWifi")]
    public bool CoWifi { get; set; }

    [Column("coMayLanh")]
    public bool CoMayLanh { get; set; }

    [Column("coBepRieng")]
    public bool CoBepRieng { get; set; }

    [Column("coPccc")]
    public bool CoPccc { get; set; }

    [Column("coCamera")]
    public bool CoCamera { get; set; }

    // Danh gia chung
    [Column("mucDoAnNinh")]
    public int? MucDoAnNinh { get; set; }

    [Column("danhGiaVeSinh")]
    public int? DanhGiaVeSinh { get; set; }

    [Column("ngayDongBo")]
    public DateTime NgayDongBo { get; set; } = DateTime.Now;
}
