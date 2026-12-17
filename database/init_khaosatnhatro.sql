-- =====================================================================
-- SCRIPT KHOI TAO DATABASE SQL SERVER: KhaoSatNhaTroDB
-- Du an: App Khao Sat Nha Tro Sinh Vien (Flutter GetX + ASP.NET Core)
-- =====================================================================

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'KhaoSatNhaTroDB')
BEGIN
    CREATE DATABASE KhaoSatNhaTroDB;
END
GO

USE KhaoSatNhaTroDB;
GO

-- 1. Bang Tai khoan Cong tac vien (Users)
IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Users (
        id INT IDENTITY(1,1) PRIMARY KEY,
        maCtv NVARCHAR(50) NOT NULL UNIQUE,
        matKhau NVARCHAR(255) NOT NULL,
        hoTen NVARCHAR(100) NULL,
        soDienThoai NVARCHAR(20) NULL,
        deviceId NVARCHAR(100) NULL
    );
END
GO

-- 2. Bang Khu vuc / Phuong (KhuVuc)
IF OBJECT_ID(N'dbo.KhuVuc', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.KhuVuc (
        id INT IDENTITY(1,1) PRIMARY KEY,
        maKhuVuc NVARCHAR(50) NOT NULL UNIQUE,
        tenKhuVuc NVARCHAR(150) NOT NULL,
        quanHuyen NVARCHAR(100) NULL,
        tinhThanh NVARCHAR(100) NULL,
        maCtvPhuTrach NVARCHAR(50) NULL
    );
END
GO

-- 3. Bang Nha tro (NhaTro)
IF OBJECT_ID(N'dbo.NhaTro', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.NhaTro (
        id INT IDENTITY(1,1) PRIMARY KEY,
        maNhaTro NVARCHAR(50) NOT NULL UNIQUE,
        maKhuVuc NVARCHAR(50) NOT NULL,
        tenNhaTro NVARCHAR(150) NOT NULL,
        tenChuTro NVARCHAR(100) NULL,
        sdtChuTro NVARCHAR(20) NULL,
        diaChi NVARCHAR(255) NULL,
        phuongXa NVARCHAR(100) NULL,
        tinhThanh NVARCHAR(100) NULL,
        trangThaiKs INT NOT NULL DEFAULT 0, -- 0: Chua KS, 1: Dang KS, 2: Hoan thanh, 3: Dong cua/Vang chu
        buocHienTai INT NOT NULL DEFAULT 1, -- 1..4 de phuc hoi ban nhap
        kinhDo FLOAT NULL,
        viDo FLOAT NULL,
        thoiGianKs INT NOT NULL DEFAULT 0,
        ghiChu NVARCHAR(500) NULL,
        ngayCapNhat DATETIME NOT NULL DEFAULT GETDATE()
    );
END
GO

-- 4. Bang Phong tro chi tiet (PhongTro - 1-N voi NhaTro)
IF OBJECT_ID(N'dbo.PhongTro', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PhongTro (
        id INT IDENTITY(1,1) PRIMARY KEY,
        maNhaTro NVARCHAR(50) NOT NULL,
        soPhong NVARCHAR(20) NOT NULL,
        dienTich FLOAT NULL,
        giaPhong INT NULL,
        soNguoiO INT NOT NULL DEFAULT 0,
        daCoNguoiThue BIT NOT NULL DEFAULT 0
    );
END
GO

-- 5. Bang Ket qua Phieu Khao sat (PhieuKhaoSat)
IF OBJECT_ID(N'dbo.PhieuKhaoSat', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PhieuKhaoSat (
        id INT IDENTITY(1,1) PRIMARY KEY,
        maNhaTro NVARCHAR(50) NOT NULL UNIQUE,
        maCtv NVARCHAR(50) NOT NULL,

        -- Section 1: Co so vat chat & Thong tin chung
        loaiHinh INT NULL,               -- 1: Day tro, 2: Chung cu mini, 3: O chung chu
        tongSoPhong INT NULL,
        soPhongTrong INT NULL,
        dienTichTrungBinh FLOAT NULL,
        soNguoiToiDa INT NULL,

        -- Section 2: Gia & Chi phi
        giaThueThang INT NULL,           -- Gia pho bien/thang (Figma)
        giaPhongThapNhat INT NULL,
        giaPhongCaoNhat INT NULL,
        giaDien INT NULL,                -- VND/kWh
        giaNuoc INT NULL,                -- VND/m3 hoac nguoi
        phiWifi INT NULL,
        tienCocThang INT NULL,

        -- Section 3: Tien nghi (Figma + Plan)
        coVeSinhRieng BIT NOT NULL DEFAULT 0,
        coBaiGiuXe BIT NOT NULL DEFAULT 0,
        phiGuiXe INT NULL,               -- Skip logic: null neu coBaiGiuXe = 0
        coWifi BIT NOT NULL DEFAULT 0,
        coMayLanh BIT NOT NULL DEFAULT 0,
        coBepRieng BIT NOT NULL DEFAULT 0,
        coPccc BIT NOT NULL DEFAULT 0,
        coCamera BIT NOT NULL DEFAULT 0,

        -- Danh gia chung
        mucDoAnNinh INT NULL,            -- 1..5
        danhGiaVeSinh INT NULL,          -- 1..5
        ngayDongBo DATETIME NOT NULL DEFAULT GETDATE()
    );
END
GO

-- =====================================================================
-- DU LIEU MAU (SEED DATA) - KHOP VOI THIET KE FIGMA VA KE HOACH
-- =====================================================================

IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE maCtv = N'CTV01')
BEGIN
    INSERT INTO dbo.Users (maCtv, matKhau, hoTen, soDienThoai, deviceId)
    VALUES
        (N'CTV01', N'123456', N'Nguyễn Văn An', N'0901234567', NULL),
        (N'CTV02', N'123456', N'Trần Thị Bình', N'0912345678', NULL);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.KhuVuc WHERE maKhuVuc = N'KV01')
BEGIN
    INSERT INTO dbo.KhuVuc (maKhuVuc, tenKhuVuc, quanHuyen, tinhThanh, maCtvPhuTrach)
    VALUES
        (N'KV01', N'Phường 17 - Gò Vấp', N'Gò Vấp', N'TP. Hồ Chí Minh', N'CTV01'),
        (N'KV02', N'Phường Linh Trung', N'TP. Thủ Đức', N'TP. Hồ Chí Minh', N'CTV01');
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.NhaTro WHERE maNhaTro = N'NT001')
BEGIN
    INSERT INTO dbo.NhaTro (maNhaTro, maKhuVuc, tenNhaTro, tenChuTro, sdtChuTro, diaChi, phuongXa, tinhThanh, trangThaiKs, buocHienTai, kinhDo, viDo, thoiGianKs, ghiChu)
    VALUES
        (N'NT001', N'KV01', N'Nhà trọ An Bình', N'Chú Bảy Bình', N'0909111222', N'25 Nguyễn Văn Lượng', N'Gò Vấp', N'TP. Hồ Chí Minh', 1, 2, 106.678912, 10.838421, 140, N'Đang khảo sát dở bước 2'),
        (N'NT002', N'KV01', N'Nhà trọ Minh Tâm', N'Cô Tâm', N'0909333444', N'112 Lê Đức Thọ', N'Gò Vấp', N'TP. Hồ Chí Minh', 2, 4, 106.674210, 10.841102, 260, N'Nhà trọ sạch sẽ, gần đại học'),
        (N'NT003', N'KV01', N'Nhà trọ Hoa Mai', N'Anh Hoàng', N'0909555666', N'48 Phan Văn Trị', N'Gò Vấp', N'TP. Hồ Chí Minh', 2, 4, 106.685120, 10.829540, 215, N'Có camera cổng ra vào'),
        (N'NT004', N'KV02', N'Nhà trọ Sinh Viên Xanh', N'Chị Lan', N'0909777888', N'88 Hoàng Diệu 2', N'Linh Trung', N'TP. Hồ Chí Minh', 0, 1, NULL, NULL, 0, NULL),
        (N'NT005', N'KV02', N'Ký túc xá Tư nhân Phú Mỹ', N'Ông Phú', N'0909999000', N'15 Kha Vạn Cân', N'Linh Trung', N'TP. Hồ Chí Minh', 0, 1, NULL, NULL, 0, NULL);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.PhieuKhaoSat WHERE maNhaTro = N'NT002')
BEGIN
    INSERT INTO dbo.PhieuKhaoSat (
        maNhaTro, maCtv, loaiHinh, tongSoPhong, soPhongTrong, dienTichTrungBinh, soNguoiToiDa,
        giaThueThang, giaPhongThapNhat, giaPhongCaoNhat, giaDien, giaNuoc, phiWifi, tienCocThang,
        coVeSinhRieng, coBaiGiuXe, phiGuiXe, coWifi, coMayLanh, coBepRieng, coPccc, coCamera,
        mucDoAnNinh, danhGiaVeSinh
    )
    VALUES
        (N'NT002', N'CTV01', 1, 14, 2, 20, 3, 2500000, 2200000, 2800000, 3500, 18000, 50000, 1, 1, 1, 100000, 1, 0, 0, 1, 1, 4, 5),
        (N'NT003', N'CTV01', 2, 10, 1, 22, 2, 3000000, 2800000, 3400000, 3800, 20000, 80000, 1, 1, 1, 120000, 1, 1, 1, 1, 1, 5, 4);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.PhongTro WHERE maNhaTro = N'NT002')
BEGIN
    INSERT INTO dbo.PhongTro (maNhaTro, soPhong, dienTich, giaPhong, soNguoiO, daCoNguoiThue)
    VALUES
        (N'NT002', N'P101', 20, 2500000, 2, 1),
        (N'NT002', N'P102', 20, 2500000, 0, 0),
        (N'NT003', N'P201', 22, 3000000, 2, 1);
END
GO
