using KhaoSatNhaTro.Api.Data;
using KhaoSatNhaTro.Api.Models.Dtos;
using KhaoSatNhaTro.Api.Models.Entities;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace KhaoSatNhaTro.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/nhatro")]
public class NhaTroController : ControllerBase
{
    private readonly AppDbContext _db;

    public NhaTroController(AppDbContext db)
    {
        _db = db;
    }

    [HttpGet]
    public async Task<ActionResult<ApiResponse<List<NhaTro>>>> GetNhaTros([FromQuery] string? maKhuVuc = null)
    {
        var maCtv = User.FindFirst("maCtv")?.Value;
        var allowedKhuVucCodes = await _db.KhuVucs
            .AsNoTracking()
            .Where(k => string.IsNullOrWhiteSpace(maCtv) || k.MaCtvPhuTrach == maCtv || string.IsNullOrEmpty(k.MaCtvPhuTrach))
            .Select(k => k.MaKhuVuc)
            .ToListAsync();

        var query = _db.NhaTros
            .AsNoTracking()
            .Where(n => allowedKhuVucCodes.Contains(n.MaKhuVuc));

        if (!string.IsNullOrWhiteSpace(maKhuVuc))
        {
            query = query.Where(n => n.MaKhuVuc == maKhuVuc);
        }

        var list = await query.OrderByDescending(n => n.NgayCapNhat).ToListAsync();
        return Ok(ApiResponse<List<NhaTro>>.Ok(list, "Tải danh sách nhà trọ thành công"));
    }
}
