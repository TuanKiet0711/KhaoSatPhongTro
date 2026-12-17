using KhaoSatNhaTro.Api.Data;
using KhaoSatNhaTro.Api.Models.Dtos;
using KhaoSatNhaTro.Api.Models.Entities;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace KhaoSatNhaTro.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/khaosat")]
public class KhaoSatController : ControllerBase
{
    private readonly AppDbContext _db;

    public KhaoSatController(AppDbContext db)
    {
        _db = db;
    }

    [HttpGet]
    public async Task<ActionResult<ApiResponse<List<PhieuKhaoSat>>>> GetPhieuKhaoSats()
    {
        var maCtv = User.FindFirst("maCtv")?.Value;
        var query = _db.PhieuKhaoSats.AsNoTracking();
        if (!string.IsNullOrWhiteSpace(maCtv))
        {
            query = query.Where(p => p.MaCtv == maCtv);
        }

        var list = await query.OrderByDescending(p => p.NgayDongBo).ToListAsync();
        return Ok(ApiResponse<List<PhieuKhaoSat>>.Ok(list, "Tải danh sách phiếu khảo sát thành công"));
    }

    [HttpPost("sync")]
    public async Task<ActionResult<ApiResponse<object>>> SyncKhaoSat([FromBody] SyncKhaoSatRequest request)
    {
        if (request.NhaTro == null || string.IsNullOrWhiteSpace(request.NhaTro.MaNhaTro))
        {
            return BadRequest(ApiResponse<object>.Fail("Thiếu mã nhà trọ (maNhaTro)."));
        }

        var maCtv = User.FindFirst("maCtv")?.Value ?? request.PhieuKhaoSat.MaCtv ?? "CTV01";
        var maNhaTro = request.NhaTro.MaNhaTro.Trim();

        // Cross-validation checks from plan
        if (request.PhieuKhaoSat.TongSoPhong.HasValue && request.PhieuKhaoSat.TongSoPhong.Value <= 0)
        {
            return BadRequest(ApiResponse<object>.Fail("Tổng số phòng phải lớn hơn 0."));
        }

        if (request.PhieuKhaoSat.GiaPhongThapNhat.HasValue
            && request.PhieuKhaoSat.GiaPhongCaoNhat.HasValue
            && request.PhieuKhaoSat.GiaPhongCaoNhat.Value < request.PhieuKhaoSat.GiaPhongThapNhat.Value)
        {
            return BadRequest(ApiResponse<object>.Fail("Giá phòng cao nhất phải lớn hơn hoặc bằng giá phòng thấp nhất."));
        }

        // Skip logic enforcement on backend
        var phiGuiXe = request.PhieuKhaoSat.CoBaiGiuXe ? request.PhieuKhaoSat.PhiGuiXe : null;

        using var tx = await _db.Database.BeginTransactionAsync();
        try
        {
            // 1. Upsert NhaTro
            var nhaTro = await _db.NhaTros.FirstOrDefaultAsync(n => n.MaNhaTro == maNhaTro);
            if (nhaTro == null)
            {
                nhaTro = new NhaTro
                {
                    MaNhaTro = maNhaTro,
                    MaKhuVuc = string.IsNullOrWhiteSpace(request.NhaTro.MaKhuVuc) ? "KV01" : request.NhaTro.MaKhuVuc!,
                    TenNhaTro = string.IsNullOrWhiteSpace(request.NhaTro.TenNhaTro) ? "Nhà trọ mới" : request.NhaTro.TenNhaTro!,
                    TenChuTro = request.NhaTro.TenChuTro,
                    SdtChuTro = request.NhaTro.SdtChuTro,
                    DiaChi = request.NhaTro.DiaChi,
                    PhuongXa = request.NhaTro.PhuongXa,
                    TinhThanh = request.NhaTro.TinhThanh,
                    TrangThaiKs = request.NhaTro.TrangThaiKs,
                    BuocHienTai = request.NhaTro.BuocHienTai,
                    KinhDo = request.NhaTro.KinhDo,
                    ViDo = request.NhaTro.ViDo,
                    ThoiGianKs = request.NhaTro.ThoiGianKs,
                    GhiChu = request.NhaTro.GhiChu,
                    NgayCapNhat = DateTime.Now
                };
                _db.NhaTros.Add(nhaTro);
            }
            else
            {
                if (!string.IsNullOrWhiteSpace(request.NhaTro.MaKhuVuc)) nhaTro.MaKhuVuc = request.NhaTro.MaKhuVuc!;
                if (!string.IsNullOrWhiteSpace(request.NhaTro.TenNhaTro)) nhaTro.TenNhaTro = request.NhaTro.TenNhaTro!;
                nhaTro.TenChuTro = request.NhaTro.TenChuTro ?? nhaTro.TenChuTro;
                nhaTro.SdtChuTro = request.NhaTro.SdtChuTro ?? nhaTro.SdtChuTro;
                nhaTro.DiaChi = request.NhaTro.DiaChi ?? nhaTro.DiaChi;
                nhaTro.PhuongXa = request.NhaTro.PhuongXa ?? nhaTro.PhuongXa;
                nhaTro.TinhThanh = request.NhaTro.TinhThanh ?? nhaTro.TinhThanh;
                nhaTro.TrangThaiKs = request.NhaTro.TrangThaiKs;
                nhaTro.BuocHienTai = request.NhaTro.BuocHienTai;
                nhaTro.KinhDo = request.NhaTro.KinhDo ?? nhaTro.KinhDo;
                nhaTro.ViDo = request.NhaTro.ViDo ?? nhaTro.ViDo;
                nhaTro.ThoiGianKs = request.NhaTro.ThoiGianKs;
                nhaTro.GhiChu = request.NhaTro.GhiChu ?? nhaTro.GhiChu;
                nhaTro.NgayCapNhat = DateTime.Now;
            }

            // 2. Upsert PhieuKhaoSat
            var phieu = await _db.PhieuKhaoSats.FirstOrDefaultAsync(p => p.MaNhaTro == maNhaTro);
            if (phieu == null)
            {
                phieu = new PhieuKhaoSat
                {
                    MaNhaTro = maNhaTro,
                    MaCtv = maCtv
                };
                _db.PhieuKhaoSats.Add(phieu);
            }

            phieu.MaCtv = maCtv;
            phieu.LoaiHinh = request.PhieuKhaoSat.LoaiHinh;
            phieu.TongSoPhong = request.PhieuKhaoSat.TongSoPhong;
            phieu.SoPhongTrong = request.PhieuKhaoSat.SoPhongTrong;
            phieu.DienTichTrungBinh = request.PhieuKhaoSat.DienTichTrungBinh;
            phieu.SoNguoiToiDa = request.PhieuKhaoSat.SoNguoiToiDa;
            phieu.GiaThueThang = request.PhieuKhaoSat.GiaThueThang;
            phieu.GiaPhongThapNhat = request.PhieuKhaoSat.GiaPhongThapNhat;
            phieu.GiaPhongCaoNhat = request.PhieuKhaoSat.GiaPhongCaoNhat;
            phieu.GiaDien = request.PhieuKhaoSat.GiaDien;
            phieu.GiaNuoc = request.PhieuKhaoSat.GiaNuoc;
            phieu.PhiWifi = request.PhieuKhaoSat.CoWifi ? request.PhieuKhaoSat.PhiWifi : null;
            phieu.TienCocThang = request.PhieuKhaoSat.TienCocThang;
            phieu.CoVeSinhRieng = request.PhieuKhaoSat.CoVeSinhRieng;
            phieu.CoBaiGiuXe = request.PhieuKhaoSat.CoBaiGiuXe;
            phieu.PhiGuiXe = phiGuiXe;
            phieu.CoWifi = request.PhieuKhaoSat.CoWifi;
            phieu.CoMayLanh = request.PhieuKhaoSat.CoMayLanh;
            phieu.CoBepRieng = request.PhieuKhaoSat.CoBepRieng;
            phieu.CoPccc = request.PhieuKhaoSat.CoPccc;
            phieu.CoCamera = request.PhieuKhaoSat.CoCamera;
            phieu.MucDoAnNinh = request.PhieuKhaoSat.MucDoAnNinh;
            phieu.DanhGiaVeSinh = request.PhieuKhaoSat.DanhGiaVeSinh;
            phieu.NgayDongBo = DateTime.Now;

            // 3. Replace PhongTros for this NhaTro
            var existingRooms = await _db.PhongTros.Where(r => r.MaNhaTro == maNhaTro).ToListAsync();
            if (existingRooms.Count > 0)
            {
                _db.PhongTros.RemoveRange(existingRooms);
            }

            if (request.PhongTros != null && request.PhongTros.Count > 0)
            {
                var newRooms = request.PhongTros.Select(r => new PhongTro
                {
                    MaNhaTro = maNhaTro,
                    SoPhong = r.SoPhong,
                    DienTich = r.DienTich,
                    GiaPhong = r.GiaPhong,
                    SoNguoiO = r.SoNguoiO,
                    DaCoNguoiThue = r.DaCoNguoiThue
                });
                _db.PhongTros.AddRange(newRooms);
            }

            await _db.SaveChangesAsync();
            await tx.CommitAsync();

            return Ok(ApiResponse<object>.Ok(new
            {
                maNhaTro,
                syncedAt = phieu.NgayDongBo,
                roomCount = request.PhongTros?.Count ?? 0
            }, "Đồng bộ phiếu khảo sát thành công"));
        }
        catch (Exception ex)
        {
            await tx.RollbackAsync();
            return StatusCode(StatusCodes.Status500InternalServerError,
                ApiResponse<object>.Fail($"Lỗi đồng bộ dữ liệu: {ex.Message}"));
        }
    }
}
