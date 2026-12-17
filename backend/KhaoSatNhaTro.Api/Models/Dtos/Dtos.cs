namespace KhaoSatNhaTro.Api.Models.Dtos;

public class ApiResponse<T>
{
    public bool IsSuccess { get; set; }
    public string Message { get; set; } = string.Empty;
    public T? Data { get; set; }

    public static ApiResponse<T> Ok(T data, string message = "Thành công") => new()
    {
        IsSuccess = true,
        Message = message,
        Data = data
    };

    public static ApiResponse<T> Fail(string message) => new()
    {
        IsSuccess = false,
        Message = message,
        Data = default
    };
}

public class LoginRequest
{
    public string MaCtv { get; set; } = string.Empty;
    public string MatKhau { get; set; } = string.Empty;
    public string? DeviceId { get; set; }
}

public class LoginData
{
    public string AccessToken { get; set; } = string.Empty;
    public string MaCtv { get; set; } = string.Empty;
    public string HoTen { get; set; } = string.Empty;
    public string? SoDienThoai { get; set; }
}

public class SyncKhaoSatRequest
{
    public NhaTroSyncDto NhaTro { get; set; } = new();
    public PhieuKhaoSatSyncDto PhieuKhaoSat { get; set; } = new();
    public List<PhongTroSyncDto> PhongTros { get; set; } = new();
}

public class NhaTroSyncDto
{
    public string MaNhaTro { get; set; } = string.Empty;
    public string? MaKhuVuc { get; set; }
    public string? TenNhaTro { get; set; }
    public string? TenChuTro { get; set; }
    public string? SdtChuTro { get; set; }
    public string? DiaChi { get; set; }
    public string? PhuongXa { get; set; }
    public string? TinhThanh { get; set; }
    public int TrangThaiKs { get; set; } = 2;
    public int BuocHienTai { get; set; } = 4;
    public double? KinhDo { get; set; }
    public double? ViDo { get; set; }
    public int ThoiGianKs { get; set; } = 0;
    public string? GhiChu { get; set; }
}

public class PhieuKhaoSatSyncDto
{
    public string MaNhaTro { get; set; } = string.Empty;
    public string? MaCtv { get; set; }
    public int? LoaiHinh { get; set; }
    public int? TongSoPhong { get; set; }
    public int? SoPhongTrong { get; set; }
    public double? DienTichTrungBinh { get; set; }
    public int? SoNguoiToiDa { get; set; }
    public int? GiaThueThang { get; set; }
    public int? GiaPhongThapNhat { get; set; }
    public int? GiaPhongCaoNhat { get; set; }
    public int? GiaDien { get; set; }
    public int? GiaNuoc { get; set; }
    public int? PhiWifi { get; set; }
    public int? TienCocThang { get; set; }
    public bool CoVeSinhRieng { get; set; }
    public bool CoBaiGiuXe { get; set; }
    public int? PhiGuiXe { get; set; }
    public bool CoWifi { get; set; }
    public bool CoMayLanh { get; set; }
    public bool CoBepRieng { get; set; }
    public bool CoPccc { get; set; }
    public bool CoCamera { get; set; }
    public int? MucDoAnNinh { get; set; }
    public int? DanhGiaVeSinh { get; set; }
}

public class PhongTroSyncDto
{
    public string SoPhong { get; set; } = string.Empty;
    public double? DienTich { get; set; }
    public int? GiaPhong { get; set; }
    public int SoNguoiO { get; set; } = 0;
    public bool DaCoNguoiThue { get; set; } = false;
}
