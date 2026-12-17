using KhaoSatNhaTro.Api.Models.Entities;
using Microsoft.EntityFrameworkCore;

namespace KhaoSatNhaTro.Api.Data;

public class AppDbContext : DbContext
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options)
    {
    }

    public DbSet<User> Users => Set<User>();
    public DbSet<KhuVuc> KhuVucs => Set<KhuVuc>();
    public DbSet<NhaTro> NhaTros => Set<NhaTro>();
    public DbSet<PhongTro> PhongTros => Set<PhongTro>();
    public DbSet<PhieuKhaoSat> PhieuKhaoSats => Set<PhieuKhaoSat>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<User>()
            .HasIndex(u => u.MaCtv)
            .IsUnique();

        modelBuilder.Entity<KhuVuc>()
            .HasIndex(k => k.MaKhuVuc)
            .IsUnique();

        modelBuilder.Entity<NhaTro>()
            .HasIndex(n => n.MaNhaTro)
            .IsUnique();

        modelBuilder.Entity<PhieuKhaoSat>()
            .HasIndex(p => p.MaNhaTro)
            .IsUnique();
    }
}
