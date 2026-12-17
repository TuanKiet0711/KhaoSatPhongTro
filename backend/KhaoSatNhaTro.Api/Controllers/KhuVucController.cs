using KhaoSatNhaTro.Api.Data;
using KhaoSatNhaTro.Api.Models.Dtos;
using KhaoSatNhaTro.Api.Models.Entities;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace KhaoSatNhaTro.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/khuvuc")]
public class KhuVucController : ControllerBase
{
    private readonly AppDbContext _db;

    public KhuVucController(AppDbContext db)
    {
        _db = db;
    }

    [HttpGet]
    public async Task<ActionResult<ApiResponse<List<KhuVuc>>>> GetKhuVucs()
    {
        var maCtv = User.FindFirst("maCtv")?.Value;
        var query = _db.KhuVucs.AsNoTracking();

        if (!string.IsNullOrWhiteSpace(maCtv))
        {
            query = query.Where(k => k.MaCtvPhuTrach == maCtv || string.IsNullOrEmpty(k.MaCtvPhuTrach));
        }

        var list = await query.OrderBy(k => k.MaKhuVuc).ToListAsync();
        return Ok(ApiResponse<List<KhuVuc>>.Ok(list, "Tải danh sách khu vực thành công"));
    }

    [HttpPost]
    public async Task<ActionResult<ApiResponse<KhuVuc>>> CreateKhuVuc([FromBody] KhuVuc request)
    {
        if (string.IsNullOrWhiteSpace(request.TenKhuVuc))
        {
            return BadRequest(ApiResponse<KhuVuc>.Fail("Vui lòng nhập tên khu vực."));
        }

        var maCtv = User.FindFirst("maCtv")?.Value ?? request.MaCtvPhuTrach ?? "CTV01";
        var maKhuVuc = string.IsNullOrWhiteSpace(request.MaKhuVuc)
            ? $"KV{DateTimeOffset.UtcNow.ToUnixTimeMilliseconds() % 100000}"
            : request.MaKhuVuc.Trim();

        var existing = await _db.KhuVucs.FirstOrDefaultAsync(k => k.MaKhuVuc == maKhuVuc);
        if (existing != null)
        {
            existing.TenKhuVuc = request.TenKhuVuc.Trim();
            existing.QuanHuyen = request.QuanHuyen?.Trim();
            existing.TinhThanh = request.TinhThanh?.Trim();
            existing.MaCtvPhuTrach = maCtv;
            await _db.SaveChangesAsync();
            return Ok(ApiResponse<KhuVuc>.Ok(existing, "Cập nhật khu vực thành công"));
        }

        var entity = new KhuVuc
        {
            MaKhuVuc = maKhuVuc,
            TenKhuVuc = request.TenKhuVuc.Trim(),
            QuanHuyen = request.QuanHuyen?.Trim(),
            TinhThanh = string.IsNullOrWhiteSpace(request.TinhThanh) ? "TP. Hồ Chí Minh" : request.TinhThanh.Trim(),
            MaCtvPhuTrach = maCtv
        };

        _db.KhuVucs.Add(entity);
        await _db.SaveChangesAsync();

        return Ok(ApiResponse<KhuVuc>.Ok(entity, "Thêm khu vực thành công"));
    }
}
