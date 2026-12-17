using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using KhaoSatNhaTro.Api.Data;
using KhaoSatNhaTro.Api.Models.Dtos;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;

namespace KhaoSatNhaTro.Api.Controllers;

[ApiController]
[Route("api/auth")]
public class AuthController : ControllerBase
{
    private readonly AppDbContext _db;
    private readonly IConfiguration _config;

    public AuthController(AppDbContext db, IConfiguration config)
    {
        _db = db;
        _config = config;
    }

    [HttpPost("login")]
    public async Task<ActionResult<ApiResponse<LoginData>>> Login([FromBody] LoginRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.MaCtv) || string.IsNullOrWhiteSpace(request.MatKhau))
        {
            return BadRequest(ApiResponse<LoginData>.Fail("Vui lòng nhập đầy đủ mã CTV và mật khẩu."));
        }

        var maCtv = request.MaCtv.Trim();
        var user = await _db.Users.FirstOrDefaultAsync(u => u.MaCtv == maCtv && u.MatKhau == request.MatKhau);
        if (user == null)
        {
            return Unauthorized(ApiResponse<LoginData>.Fail("Sai mã CTV hoặc mật khẩu."));
        }

        // Device lock check (tuong duong checkidmay)
        if (!string.IsNullOrWhiteSpace(request.DeviceId))
        {
            if (string.IsNullOrWhiteSpace(user.DeviceId))
            {
                user.DeviceId = request.DeviceId.Trim();
                await _db.SaveChangesAsync();
            }
            else if (!string.Equals(user.DeviceId, request.DeviceId.Trim(), StringComparison.OrdinalIgnoreCase))
            {
                return StatusCode(StatusCodes.Status403Forbidden,
                    ApiResponse<LoginData>.Fail("Tài khoản đã được gắn với thiết bị khác. Liên hệ quản trị viên để mở khóa."));
            }
        }

        var token = GenerateJwtToken(user.MaCtv, user.HoTen ?? user.MaCtv);
        return Ok(ApiResponse<LoginData>.Ok(new LoginData
        {
            AccessToken = token,
            MaCtv = user.MaCtv,
            HoTen = user.HoTen ?? user.MaCtv,
            SoDienThoai = user.SoDienThoai
        }, "Đăng nhập thành công"));
    }

    private string GenerateJwtToken(string maCtv, string hoTen)
    {
        var jwtKey = _config["Jwt:Key"] ?? "KhaoSatNhaTroSinhVienSuperSecretJwtKey2026!@#";
        var issuer = _config["Jwt:Issuer"] ?? "KhaoSatNhaTro.Api";
        var audience = _config["Jwt:Audience"] ?? "KhaoSatNhaTro.Mobile";
        var expireHours = int.TryParse(_config["Jwt:ExpireHours"], out var h) ? h : 168;

        var claims = new[]
        {
            new Claim(ClaimTypes.NameIdentifier, maCtv),
            new Claim("maCtv", maCtv),
            new Claim(ClaimTypes.Name, hoTen)
        };

        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtKey));
        var creds = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

        var token = new JwtSecurityToken(
            issuer: issuer,
            audience: audience,
            claims: claims,
            expires: DateTime.UtcNow.AddHours(expireHours),
            signingCredentials: creds);

        return new JwtSecurityTokenHandler().WriteToken(token);
    }
}
