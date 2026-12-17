# KẾ HOẠCH XÂY DỰNG DỰ ÁN: APP KHẢO SÁT NHÀ TRỌ SINH VIÊN

> **Mục tiêu:** Xây dựng trọn vẹn hệ thống **Mobile App (Flutter/GetX + SQLite Offline) ↔ Backend REST API (C# ASP.NET Core hoặc Node.js) ↔ SQL Server** mô phỏng 1–1 kiến trúc dự án mẫu *Điều tra Biến động Dân số*.

---

## 1. Kiến trúc Tổng thể Hệ thống

```mermaid
flowchart TD
    subgraph Mobile["1. Frontend — Flutter Mobile App"]
        UI["Screens (GetView + Obx)"]
        CTRL["Controllers (BaseController + BaseDbProvider)"]
        SQLITE[("SQLite cục bộ (nha_tro.db)\nLàm việc Offline")]
        DIO["DioClient + ApiRepository\n(Check mạng + Bearer Token)"]
        UI <--> CTRL
        CTRL <--> SQLITE
        CTRL <--> DIO
    end

    subgraph Backend["2. Backend — REST API Server"]
        API["ASP.NET Core Web API (.NET 8)\nhoặc Node.js (Express)"]
    end

    subgraph DB["3. Database Chính"]
        SQLSERVER[("Microsoft SQL Server")]
    end

    DIO <-->|"HTTP / JSON\n(Login, Tải DS, Đồng bộ)"| API
    API <-->|"EF Core / mssql"| SQLSERVER
```

### Lựa chọn công nghệ Backend (chọn 1 trong 2)
* **Option A (Khuyên dùng khi xài SQL Server): C# — ASP.NET Core Web API (.NET 8)**
  * Kết nối **SQL Server** cực mượt qua *Entity Framework Core*, có sẵn **Swagger UI** để test API ngay mà không cần Postman.
* **Option B: Node.js (Express + TypeScript/JS)**
  * Nhẹ, khởi tạo nhanh, kết nối SQL Server qua thư viện `mssql` hoặc `Prisma`.

---

## 2. Thiết kế Cơ sở dữ liệu (SQL Server & SQLite)

> **Nguyên tắc:** Tên cột ở SQL Server, JSON API và SQLite đặt thống nhất (`camelCase` hoặc `snake_case`) để parse `fromJson`/`toJson` cực gọn.

### Script tạo 5 bảng cốt lõi trên SQL Server

```sql
CREATE DATABASE KhaoSatNhaTroDB;
GO
USE KhaoSatNhaTroDB;
GO

-- 1. Bảng Tài khoản Cộng tác viên (tương đương DTV)
CREATE TABLE Users (
    id INT IDENTITY(1,1) PRIMARY KEY,
    maCtv NVARCHAR(50) NOT NULL UNIQUE,
    matKhau NVARCHAR(255) NOT NULL,
    hoTen NVARCHAR(100),
    soDienThoai NVARCHAR(20),
    deviceId NVARCHAR(100) NULL -- Khóa thiết bị giống checkidmay
);

-- 2. Bảng Khu vực / Phường (tương đương DiaBan)
CREATE TABLE KhuVuc (
    id INT IDENTITY(1,1) PRIMARY KEY,
    maKhuVuc NVARCHAR(50) NOT NULL UNIQUE,
    tenKhuVuc NVARCHAR(150) NOT NULL,
    quanHuyen NVARCHAR(100),
    maCtvPhuTrach NVARCHAR(50)
);

-- 3. Bảng Nhà trọ (tương đương Ho)
CREATE TABLE NhaTro (
    id INT IDENTITY(1,1) PRIMARY KEY,
    maNhaTro NVARCHAR(50) NOT NULL UNIQUE,
    maKhuVuc NVARCHAR(50) NOT NULL,
    tenNhaTro NVARCHAR(150) NOT NULL,
    tenChuTro NVARCHAR(100),
    sdtChuTro NVARCHAR(20),
    diaChi NVARCHAR(255),
    trangThaiKs INT DEFAULT 0,   -- 0: Chưa KS, 1: Đang KS, 2: Hoàn thành, 3: Đóng cửa/Vắng chủ
    kinhDo FLOAT NULL,           -- GPS Longitude
    viDo FLOAT NULL,             -- GPS Latitude
    thoiGianKs INT DEFAULT 0,    -- Số giây khảo sát
    ghiChu NVARCHAR(500) NULL,
    ngayCapNhat DATETIME DEFAULT GETDATE()
);

-- 4. Bảng Phòng trọ / Người thuê (quan hệ 1-N với NhaTro, tương đương ThanhVienTT)
CREATE TABLE PhongTro (
    id INT IDENTITY(1,1) PRIMARY KEY,
    maNhaTro NVARCHAR(50) NOT NULL,
    soPhong NVARCHAR(20) NOT NULL,
    dienTich FLOAT,              -- m2
    giaPhong INT,                -- VNĐ/tháng
    soNguoiO INT DEFAULT 0,
    daCoNguoiThue BIT DEFAULT 0  -- 0: Trống, 1: Đã thuê
);

-- 5. Bảng Kết quả Phiếu Khảo sát (tương đương Answer)
CREATE TABLE PhieuKhaoSat (
    id INT IDENTITY(1,1) PRIMARY KEY,
    maNhaTro NVARCHAR(50) NOT NULL UNIQUE,
    maCtv NVARCHAR(50) NOT NULL,
    -- Section 1: Cơ sở vật chất
    loaiHinh INT,                -- 1: Dãy trọ, 2: Chung cư mini, 3: Ở chung chủ
    tongSoPhong INT,
    coBaiGiuXe BIT,              -- Logic nhảy câu: nếu 0 thì ẩn/xóa phiGuiXe
    phiGuiXe INT NULL,
    coPccc BIT,
    coCamera BIT,
    -- Section 2: Giá & Chi phí
    giaPhongThapNhat INT,
    giaPhongCaoNhat INT,
    giaDien INT,                 -- VNĐ/kWh
    giaNuoc INT,                 -- VNĐ/m3 hoặc VNĐ/người
    phiWifi INT NULL,
    tienCocThang INT,            -- Số tháng đặt cọc
    -- Section 3: Đánh giá chung
    mucDoAnNinh INT,             -- Thang 1 - 5
    danhGiaVeSinh INT,           -- Thang 1 - 5
    ngayDongBo DATETIME DEFAULT GETDATE()
);
```

*(Trên **SQLite** của điện thoại sẽ tạo 4 bảng tương ứng: `KHU_VUC`, `NHA_TRO`, `PHONG_TRO`, `PHIEU_KHAO_SAT`, thêm 2 cột cục bộ trên `NHA_TRO` là `isCompleted` và `isSync` để biết phiếu nào chưa đẩy lên server).*

---

## 3. Bộ Câu hỏi Khảo sát mẫu (3 Sections — có Skip Logic & Validation)

| Phần | Nội dung câu hỏi | Logic nghiệp vụ & Validation cần code |
| :--- | :--- | :--- |
| **Section 1** (`section_1`) | 1. Loại hình nhà trọ (Chọn 1)<br>2. Tổng số phòng (Nhập số)<br>3. Có bãi giữ xe không? (Có/Không)<br>4. Phí giữ xe/tháng (Nhập số)<br>5. Có bình chữa cháy PCCC không? (Có/Không)<br>6. Có camera an ninh không? (Có/Không) | • **Skip Logic:** Nếu Câu 3 = *Không* → ẩn Câu 4 và tự xóa `phiGuiXe = null`.<br>• **Validate:** `tongSoPhong > 0`. |
| **Section 2** (`section_2`) | 7. Giá phòng thấp nhất (VNĐ)<br>8. Giá phòng cao nhất (VNĐ)<br>9. Giá điện (VNĐ/kWh)<br>10. Giá nước (VNĐ)<br>11. Phí Wifi/tháng (VNĐ)<br>12. Số tháng đặt cọc (0, 1, 2...) | • **Validate chéo:** `giaPhongCaoNhat >= giaPhongThapNhat`.<br>• `giaDien > 0`, `giaNuoc > 0`.<br>• Cảnh báo nếu `giaDien > 5000` (bất thường). |
| **Section 3** (`section_3`) | 13. Danh sách phòng chi tiết (Thêm/Sửa/Xóa `PhongTro`)<br>14. Mức độ an ninh (1–5 sao)<br>15. Đánh giá vệ sinh (1–5 sao)<br>16. Ghi chú thực địa | • Số lượng phòng nhập ở DS không vượt quá `tongSoPhong` ở Section 1.<br>• Tự tính tỷ lệ phòng trống / đã thuê. |

---

## 4. Đặc tả REST API (4 Endpoints cốt lõi)

### 1. Đăng nhập: `POST /api/auth/login`
```json
// Request
{ "maCtv": "CTV01", "matKhau": "123456", "deviceId": "android-device-001" }

// Response (200 OK)
{
  "isSuccess": true,
  "message": "Đăng nhập thành công",
  "data": { "accessToken": "jwt_token_here", "maCtv": "CTV01", "hoTen": "Nguyễn Văn A" }
}
```

### 2. Tải danh sách Khu vực: `GET /api/khuvuc`
* Header: `Authorization: Bearer <token>`
* Response: Trả về mảng JSON các `KhuVuc` được phân công cho `maCtv`.

### 3. Tải danh sách Nhà trọ: `GET /api/nhatro`
* Header: `Authorization: Bearer <token>`
* Response: Trả về mảng JSON các `NhaTro` thuộc các khu vực của `maCtv`.

### 4. Đồng bộ Phiếu khảo sát: `POST /api/khaosat/sync`
```json
// Request (App gom từ SQLite gửi lên SQL Server)
{
  "nhaTro": {
    "maNhaTro": "NT001", "trangThaiKs": 2,
    "kinhDo": 106.660172, "viDo": 10.762622, "thoiGianKs": 320
  },
  "phieuKhaoSat": {
    "maNhaTro": "NT001", "maCtv": "CTV01", "loaiHinh": 1, "tongSoPhong": 12,
    "coBaiGiuXe": true, "phiGuiXe": 100000, "coPccc": true, "coCamera": true,
    "giaPhongThapNhat": 2000000, "giaPhongCaoNhat": 3500000,
    "giaDien": 3500, "giaNuoc": 20000, "phiWifi": 50000, "tienCocThang": 1,
    "mucDoAnNinh": 4, "danhGiaVeSinh": 4
  },
  "phongTros": [
    { "soPhong": "P101", "dienTich": 20, "giaPhong": 2500000, "soNguoiO": 2, "daCoNguoiThue": true }
  ]
}
```

---

## 5. Cấu trúc Frontend Flutter (`lib/`)

Tuân thủ 100% Skill `flutter-getx-offline-architecture`:

```text
lib/
├── main.dart, app_binding.dart, export.dart
├── api/          # api_constants.dart, dio_client.dart, api_provider.dart, api_repository.dart
├── database/     # database_helper.dart, providers/{khu_vuc, nha_tro, phong_tro, phieu_ks}_provider.dart
├── models/       # request/, response/, table/
├── routes/       # app_routes.dart, app_pages.dart
├── shared/       # constants/, extensions/, utils/ (StorageHelper, Validator, LocationProvider), widgets/
├── theme/        # theme_data.dart, dimension.dart
└── modules/
    ├── base/           # base_controller, base_provider (mixin), base_view, base_result_response
    ├── auth/           # login_binding, login_controller, login_screen
    ├── main/           # main_binding (gồm Home + Setting), main_controller, main_screen
    ├── home/           # home_controller, home_screen, init_data/dialog_init_data.dart
    ├── khu_vuc/        # khu_vuc_controller (kèm Binding), khu_vuc_screen
    ├── nha_tro/        # nha_tro_controller (kèm Binding), nha_tro_screen
    ├── nha_tro_status/ # xác nhận trạng thái nhà trọ & lấy GPS
    ├── question/       # question_binding, controller, screen + sections/{common, section_1, section_2, section_3}
    ├── send_data/      # gom phiếu isCompleted=1 & isSync=0 đẩy lên API
    └── setting/        # thông tin CTV, xóa DB cục bộ, đăng xuất
```

---

## 6. Lộ trình Triển khai (Checklist 5 Giai đoạn)

### Giai đoạn 1: Database SQL Server & Backend API (3–4 ngày)
- [ ] Chạy script tạo database `KhaoSatNhaTroDB` và thêm dữ liệu mẫu (1 user `CTV01`, 2 khu vực, 5 nhà trọ) trong **SQL Server**.
- [ ] Tạo project Backend (**ASP.NET Core Web API** hoặc **Node.js Express**), kết nối tới SQL Server.
- [ ] Viết 4 API: `POST /api/auth/login`, `GET /api/khuvuc`, `GET /api/nhatro`, `POST /api/khaosat/sync`.
- [ ] Test chạy thông cả 4 API trên Swagger / Postman.

### Giai đoạn 2: Khởi tạo Khung Flutter (2–3 ngày)
- [ ] Chạy `flutter create khao_sat_nha_tro`, cài dependencies (`get`, `dio`, `sqflite`, `shared_preferences`, `connectivity_plus`, `flutter_easyloading`, `geolocator`, `fl_chart`, `flutter_dotenv`).
- [ ] Dựng khung `theme/`, `shared/`, `modules/base/`, `routes/`, `api/`, `database/` theo đúng Skill `flutter-getx-offline-architecture`.
- [ ] Cấu hình `ApiConstants.baseUrl = 'http://10.0.2.2:<PORT>/'` (dành cho Android Emulator gọi localhost máy tính).

### Giai đoạn 3: Luồng Khởi động → Khu vực → Nhà trọ (4–5 ngày)
- [ ] Làm màn hình `Login` (gọi API login thật, lưu token vào `StorageHelper`).
- [ ] Làm `MainScreen` + `HomeScreen` (biểu đồ tiến độ `fl_chart`) + `DialogInitData` (gọi API tải Khu vực & Nhà trọ lưu vào SQLite).
- [ ] Làm `KhuVucScreen` (đếm số nhà trọ đã/chưa khảo sát từ SQLite) và `NhaTroScreen` (tìm kiếm + lọc trạng thái).
- [ ] Làm `NhaTroStatusScreen` (chọn trạng thái + bấm nút lấy tọa độ GPS bằng `geolocator`).

### Giai đoạn 4: Mô-đun Phiếu Khảo sát 3 Section (5–6 ngày)
- [ ] Dựng `QuestionScreen` + `QuestionController` điều phối chuyển qua lại 3 section.
- [ ] Làm `Section 1` (kèm Skip Logic bãi giữ xe), `Section 2` (kèm Validation giá phòng/điện/nước), `Section 3` (thêm/xóa `PhongTro` + đánh giá sao).
- [ ] Tự động lưu câu trả lời xuống SQLite sau mỗi bước, cập nhật `isCompleted = 1` và `trangThaiKs = 2` khi hoàn tất.

### Giai đoạn 5: Đồng bộ dữ liệu & Kiểm thử Offline (2–3 ngày)
- [ ] Làm `SendDataScreen`: liệt kê các nhà trọ `isCompleted == 1 && isSync == 0`, bấm gửi gọi `POST /api/khaosat/sync`.
- [ ] Cập nhật `isSync = 1` trong SQLite khi server trả về thành công.
- [ ] **Test thực tế:** Tắt WiFi trên máy ảo → vào phỏng vấn trọn 1 nhà trọ (lưu SQLite thành công) → bật lại WiFi → bấm Đồng bộ → mở SQL Server kiểm tra thấy đủ dữ liệu trong bảng `NhaTro`, `PhieuKhaoSat`, `PhongTro`!
