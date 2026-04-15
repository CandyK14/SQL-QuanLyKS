USE master;
GO

-- ======================================================================================
-- PHẦN 1: KHỞI TẠO DATABASE
-- ======================================================================================

IF EXISTS (SELECT * FROM sys.databases WHERE name = 'QL_KhachSan')
BEGIN
    ALTER DATABASE QL_KhachSan SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QL_KhachSan;
END
GO

CREATE DATABASE QL_KhachSan;
GO

USE QL_KhachSan;
GO

-- ======================================================================================
-- PHẦN 2: TẠO BẢNG 
-- ======================================================================================

CREATE TABLE KhachHang (
    MaKH INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    CMND VARCHAR(20) UNIQUE NOT NULL,
    SoDienThoai VARCHAR(15) UNIQUE NOT NULL,
    Email NVARCHAR(100) UNIQUE NOT NULL,
    DiaChi NVARCHAR(200),
    NgayDangKy DATE DEFAULT GETDATE(),
    MatKhau NVARCHAR(255) NOT NULL,
    TrangThaiTK NVARCHAR(20) DEFAULT N'Hoạt động' CHECK (TrangThaiTK IN (N'Hoạt động', N'Bị khóa')),
    CHECK (LEN(SoDienThoai) BETWEEN 9 AND 15),
    CHECK (LEN(HoTen) > 2)
);

CREATE TABLE LoaiPhong (
    MaLoaiPhong INT IDENTITY(1,1) PRIMARY KEY,
    TenLoaiPhong NVARCHAR(50) UNIQUE NOT NULL,
    MoTa NVARCHAR(500),
    GiaCoBan DECIMAL(18,2) CHECK (GiaCoBan > 0),
    SucChua INT DEFAULT 2,
    HinhAnh NVARCHAR(255)
);

CREATE TABLE Phong (
    MaPhong INT IDENTITY(1,1) PRIMARY KEY,
    SoPhong VARCHAR(10) UNIQUE NOT NULL,
    MaLoaiPhong INT NOT NULL,
    TrangThai NVARCHAR(50) DEFAULT N'Trống' CHECK (TrangThai IN (N'Trống', N'Đã đặt', N'Đang sử dụng', N'Bảo trì')),
    GhiChu NVARCHAR(200),
    FOREIGN KEY (MaLoaiPhong) REFERENCES LoaiPhong(MaLoaiPhong)
);

CREATE TABLE NhanVien (
    MaNV INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    ChucVu NVARCHAR(50),
    NgaySinh DATE CHECK (NgaySinh < GETDATE()),
    SoDienThoai VARCHAR(15) UNIQUE NOT NULL,
    Email NVARCHAR(100) UNIQUE NOT NULL,
    MatKhau NVARCHAR(255) NOT NULL,
    TrangThaiTK NVARCHAR(20) DEFAULT N'Hoạt động' CHECK (TrangThaiTK IN (N'Hoạt động', N'Bị khóa'))
);
GO

CREATE TABLE CaLamViec (
    MaCa INT IDENTITY(1,1) PRIMARY KEY,
    TenCa NVARCHAR(50) NOT NULL,
    GioBatDau TIME NOT NULL,
    GioKetThuc TIME NOT NULL
);
GO

CREATE TABLE PhanCong (
    MaPhanCong INT IDENTITY(1,1) PRIMARY KEY,
    MaNV INT NOT NULL,
    MaCa INT NOT NULL,
    NgayTruc DATE NOT NULL,
    GhiChu NVARCHAR(200),
    FOREIGN KEY (MaNV) REFERENCES NhanVien(MaNV),
    FOREIGN KEY (MaCa) REFERENCES CaLamViec(MaCa)
);
GO

CREATE TABLE DichVuAnUong (
    MaDV INT IDENTITY(1,1) PRIMARY KEY,
    TenDV NVARCHAR(100) UNIQUE NOT NULL,
    DonGia DECIMAL(18,2) CHECK (DonGia > 0),
    MoTa NVARCHAR(200),
    HinhAnh NVARCHAR(255)
);

CREATE TABLE DatPhong (
    MaDatPhong INT IDENTITY(1,1) PRIMARY KEY,
    MaKH INT NOT NULL,
    MaPhong INT NOT NULL,
    NgayDat DATE DEFAULT GETDATE(),
    NgayNhan DATE NOT NULL,
    NgayTra DATE NOT NULL,
    TrangThai NVARCHAR(50) DEFAULT N'Đã đặt' CHECK (TrangThai IN (N'Đã đặt', N'Đã hủy', N'Đang ở', N'Đã trả')),
    TongTienDuKien DECIMAL(18,2),
    FOREIGN KEY (MaKH) REFERENCES KhachHang(MaKH),
    FOREIGN KEY (MaPhong) REFERENCES Phong(MaPhong),
    CHECK (NgayNhan >= NgayDat), 
    CHECK (NgayTra > NgayNhan)
);

CREATE TABLE HoaDon (
    MaHD INT IDENTITY(1,1) PRIMARY KEY,
    MaDatPhong INT NOT NULL,
    MaNV INT,
    NgayLap DATE DEFAULT GETDATE(),
    TongTien DECIMAL(18,2) DEFAULT 0 CHECK (TongTien >= 0),
    PhuongThucTT NVARCHAR(50) DEFAULT N'Tiền mặt' CHECK (PhuongThucTT IN (N'Tiền mặt', N'Thẻ', N'Chuyển khoản')),
    TrangThaiTT NVARCHAR(50) DEFAULT N'Chưa thanh toán',
    GhiChu NVARCHAR(200),
    FOREIGN KEY (MaDatPhong) REFERENCES DatPhong(MaDatPhong),
    FOREIGN KEY (MaNV) REFERENCES NhanVien(MaNV)
);

CREATE TABLE ChiTietDichVuAnUong (
    MaCTDV INT IDENTITY(1,1) PRIMARY KEY,
    MaHD INT NOT NULL,
    MaDV INT NOT NULL,
    SoLuong INT DEFAULT 1 CHECK (SoLuong > 0),
    DonGia DECIMAL(18,2) NOT NULL,
    ThanhTien AS (SoLuong * DonGia),
    FOREIGN KEY (MaHD) REFERENCES HoaDon(MaHD),
    FOREIGN KEY (MaDV) REFERENCES DichVuAnUong(MaDV)
);

CREATE TABLE BaoTriPhong (
    MaBaoTri INT IDENTITY(1,1) PRIMARY KEY,
    MaPhong INT NOT NULL,
    NgayBaoTri DATE DEFAULT GETDATE(),
    MoTa NVARCHAR(200),
    TrangThai NVARCHAR(50) DEFAULT N'Đang xử lý' CHECK (TrangThai IN (N'Đang xử lý', N'Hoàn tất')),
    FOREIGN KEY (MaPhong) REFERENCES Phong(MaPhong)
);

CREATE TABLE PhanHoiKhachHang (
    MaPhanHoi INT IDENTITY(1,1) PRIMARY KEY,
    MaKH INT NOT NULL,
    NgayPhanHoi DATE DEFAULT GETDATE(),
    NoiDung NVARCHAR(500),
    DanhGia INT CHECK (DanhGia BETWEEN 1 AND 5),
    FOREIGN KEY (MaKH) REFERENCES KhachHang(MaKH)
);

CREATE TABLE LichSuHeThong (
    MaLog INT IDENTITY(1,1) PRIMARY KEY,
    NgayGio DATETIME DEFAULT GETDATE(),
    NguoiThucHien NVARCHAR(100), -- Lưu tên user login
    HanhDong NVARCHAR(50),      -- INSERT, UPDATE, DELETE
    BangAnhHuong NVARCHAR(50),
    NoiDungCu NVARCHAR(MAX),    -- Dữ liệu trước khi sửa
    NoiDungMoi NVARCHAR(MAX)    -- Dữ liệu sau khi sửa
);
GO

-- ======================================================================================
-- PHẦN 3: NHẬP DỮ LIỆU MẪU
-- ======================================================================================

INSERT INTO LoaiPhong (TenLoaiPhong, MoTa, GiaCoBan, SucChua, HinhAnh) VALUES
(N'Standard (STD)', N'Phòng tiêu chuẩn, diện tích 25m2.', 500000, 2, N'std.jpg'),
(N'Superior (SUP)', N'Phòng cao cấp hơn, hướng phố.', 800000, 2, N'sup.jpg'),
(N'Deluxe (DLX)', N'Phòng sang trọng, view đẹp.', 1200000, 2, N'dlx.jpg'),
(N'Suite (SUT)', N'Phòng thượng hạng, có bồn tắm.', 2500000, 4, N'sut.jpg');

INSERT INTO Phong (SoPhong, MaLoaiPhong, TrangThai) VALUES
('101', 1, N'Trống'), ('102', 1, N'Trống'), ('103', 1, N'Đang sử dụng'), ('104', 1, N'Trống'), ('105', 1, N'Bảo trì'),
('106', 1, N'Trống'), ('107', 1, N'Trống'), ('108', 1, N'Trống'), ('109', 1, N'Trống'), ('110', 1, N'Trống'),
('201', 2, N'Trống'), ('202', 2, N'Đã đặt'), ('203', 2, N'Trống'), ('204', 2, N'Trống'), ('205', 2, N'Đang sử dụng'),
('301', 3, N'Trống'), ('302', 3, N'Trống'), ('303', 3, N'Đang sử dụng'), ('304', 3, N'Trống'), ('305', 3, N'Trống'),
('401', 4, N'Trống'), ('402', 4, N'Đã đặt');

INSERT INTO KhachHang (HoTen, CMND, SoDienThoai, Email, DiaChi, MatKhau) VALUES
(N'Nguyễn Văn An', '079090123456', '0909123456', 'an.nguyen@gmail.com', N'TP.HCM', N'123456'),
(N'Trần Thị Bích', '079090123457', '0909123457', 'bich.tran@gmail.com', N'Hà Nội', N'123456'),
(N'Lê Hoàng Nam', '079090123458', '0909123458', 'nam.le@gmail.com', N'Đà Nẵng', N'123456'),
(N'Phạm Minh Tuấn', '079090123459', '0909123459', 'tuan.pham@gmail.com', N'Cần Thơ', N'123456'),
(N'Hoàng Thùy Linh', '079090123460', '0909123460', 'linh.hoang@gmail.com', N'Hải Phòng', N'123456');

INSERT INTO NhanVien (HoTen, ChucVu, NgaySinh, SoDienThoai, Email, MatKhau) VALUES
(N'Nguyễn Thị Lễ Tân', N'Lễ tân', '1995-05-10', '0912345678', 'letan@hotel.com', N'admin123'),
(N'Trần Quản Lý', N'Quản lý', '1985-08-20', '0912345679', 'manager@hotel.com', N'admin123');

INSERT INTO CaLamViec (TenCa, GioBatDau, GioKetThuc) VALUES 
(N'Ca Sáng', '06:00', '14:00'), (N'Ca Chiều', '14:00', '22:00'), (N'Ca Đêm', '22:00', '06:00');

INSERT INTO PhanCong (MaNV, MaCa, NgayTruc, GhiChu) VALUES 
(1, 1, GETDATE(), N'Trực quầy lễ tân'), (1, 2, GETDATE()+1, N'Đổi ca'), (2, 1, GETDATE(), N'Giám sát');

INSERT INTO DichVuAnUong (TenDV, DonGia, MoTa, HinhAnh) VALUES
(N'Buffet Sáng', 150000, N'Vé ăn sáng buffet.', N'buffet.jpg'), (N'Cơm Trưa', 50000, N'Cơm văn phòng.', N'comtrua.jpg'),
(N'Bia Tiger', 25000, N'Lon 330ml.', N'bia.jpg'), (N'Nước Suối', 10000, N'Chai 500ml.', N'nuocsuoi.jpg'),
(N'Giặt ủi', 30000, N'Tính theo Kg.', N'giatui.jpg'), (N'Thuê xe máy', 120000, N'Tính theo ngày.', N'thuexe.jpg');

INSERT INTO DatPhong (MaKH, MaPhong, NgayDat, NgayNhan, NgayTra, TrangThai, TongTienDuKien) VALUES
(1, 3, CAST(GETDATE() AS DATE), CAST(GETDATE() AS DATE), DATEADD(DAY, 3, CAST(GETDATE() AS DATE)), N'Đang ở', 1500000),
(2, 15, CAST(GETDATE() AS DATE), CAST(GETDATE() AS DATE), DATEADD(DAY, 2, CAST(GETDATE() AS DATE)), N'Đang ở', 1600000),
(3, 18, DATEADD(DAY, -1, CAST(GETDATE() AS DATE)), DATEADD(DAY, -1, CAST(GETDATE() AS DATE)), DATEADD(DAY, 2, CAST(GETDATE() AS DATE)), N'Đang ở', 3600000);

INSERT INTO DatPhong (MaKH, MaPhong, NgayNhan, NgayTra, TrangThai, TongTienDuKien) VALUES
(4, 12, DATEADD(DAY, 5, CAST(GETDATE() AS DATE)), DATEADD(DAY, 7, CAST(GETDATE() AS DATE)), N'Đã đặt', 1600000),
(5, 20, DATEADD(DAY, 1, CAST(GETDATE() AS DATE)), DATEADD(DAY, 4, CAST(GETDATE() AS DATE)), N'Đã đặt', 7500000);

INSERT INTO DatPhong (MaKH, MaPhong, NgayDat, NgayNhan, NgayTra, TrangThai, TongTienDuKien) VALUES
(1, 1, DATEADD(DAY, -10, CAST(GETDATE() AS DATE)), DATEADD(DAY, -10, CAST(GETDATE() AS DATE)), DATEADD(DAY, -8, CAST(GETDATE() AS DATE)), N'Đã trả', 1000000);

INSERT INTO HoaDon (MaDatPhong, MaNV, NgayLap, PhuongThucTT, TrangThaiTT) VALUES
(1, 1, CAST(GETDATE() AS DATE), N'Tiền mặt', N'Chưa thanh toán'),
(6, 1, DATEADD(DAY, -8, CAST(GETDATE() AS DATE)), N'Thẻ', N'Đã thanh toán');

INSERT INTO ChiTietDichVuAnUong (MaHD, MaDV, SoLuong, DonGia) VALUES
(1, 3, 2, 25000), (1, 4, 2, 10000), (1, 6, 1, 120000); 

INSERT INTO BaoTriPhong (MaPhong, MoTa, TrangThai) VALUES (5, N'Hỏng điều hòa, cần thay gas.', N'Đang xử lý');
GO

-- ======================================================================================
-- HÀM & VIEWS (FUNCTIONS & VIEWS)
-- ======================================================================================

--Hàm tính tổng tiền (Scalar)
CREATE FUNCTION fn_TinhTongTienHoaDon (@MaHD INT)
RETURNS DECIMAL(18, 2)
AS
BEGIN
    DECLARE @TongTien DECIMAL(18, 2) = 0;
    DECLARE @TienPhong DECIMAL(18, 2) = 0;
    DECLARE @TienDichVu DECIMAL(18, 2) = 0;
    DECLARE @MaDatPhong INT;
    DECLARE @SoNgayO INT;
    DECLARE @GiaCoBan DECIMAL(18, 2);

    SELECT @MaDatPhong = MaDatPhong FROM HoaDon WHERE MaHD = @MaHD;

    SELECT 
        @GiaCoBan = LP.GiaCoBan,
        @SoNgayO = DATEDIFF(day, DP.NgayNhan, DP.NgayTra)
    FROM DatPhong DP
    JOIN Phong P ON DP.MaPhong = P.MaPhong
    JOIN LoaiPhong LP ON P.MaLoaiPhong = LP.MaLoaiPhong
    WHERE DP.MaDatPhong = @MaDatPhong;

    IF @SoNgayO <= 0 SET @SoNgayO = 1;
    SET @TienPhong = ISNULL(@GiaCoBan, 0) * @SoNgayO;

    SELECT @TienDichVu = SUM(ThanhTien) FROM ChiTietDichVuAnUong WHERE MaHD = @MaHD;
    SET @TongTien = @TienPhong + ISNULL(@TienDichVu, 0);

    RETURN @TongTien;
END;
GO

-- Hàm thống kê doanh thu theo tháng 
CREATE FUNCTION fn_ThongKeDoanhThuThang(@Thang INT, @Nam INT)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        DAY(NgayLap) AS Ngay,
        COUNT(MaHD) AS SoLuongHoaDon,
        SUM(TongTien) AS TongDoanhThu
    FROM HoaDon
    WHERE MONTH(NgayLap) = @Thang AND YEAR(NgayLap) = @Nam 
          AND TrangThaiTT = N'Đã thanh toán'
    GROUP BY DAY(NgayLap)
);
GO

-- 4.3 VIEW Tổng hợp trạng thái phòng
CREATE VIEW v_TrangThaiPhongHienTai AS
SELECT 
    p.MaPhong,
    p.SoPhong,
    lp.TenLoaiPhong,
    lp.GiaCoBan,
    p.TrangThai AS TrangThaiPhong,
    kh.HoTen AS KhachDangO,
    dp.NgayTra AS DuKienTra
FROM Phong p
JOIN LoaiPhong lp ON p.MaLoaiPhong = lp.MaLoaiPhong

LEFT JOIN DatPhong dp ON p.MaPhong = dp.MaPhong 
    AND dp.TrangThai IN (N'Đang ở', N'Đã đặt') 
    AND dp.NgayTra >= CAST(GETDATE() AS DATE) 
LEFT JOIN KhachHang kh ON dp.MaKH = kh.MaKH;
GO
-- ======================================================================================
-- THỦ TỤC (STORED PROCEDURES)
-- ======================================================================================

CREATE PROCEDURE sp_KiemTraDangNhap
    @TaiKhoan VARCHAR(100), -- Có thể là Email hoặc SĐT
    @MatKhau NVARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaNV INT, @HoTen NVARCHAR(100), @ChucVu NVARCHAR(50);

    SELECT @MaNV = MaNV, @HoTen = HoTen, @ChucVu = ChucVu
    FROM NhanVien
    WHERE (Email = @TaiKhoan OR SoDienThoai = @TaiKhoan)
      AND MatKhau = @MatKhau 
      AND TrangThaiTK = N'Hoạt động';

    IF @MaNV IS NOT NULL
        SELECT 1 AS Code, N'Đăng nhập thành công' AS Message, @MaNV AS MaNV, @HoTen AS HoTen, @ChucVu AS ChucVu;
    ELSE
        SELECT 0 AS Code, N'Sai tài khoản hoặc mật khẩu' AS Message, NULL AS MaNV, NULL AS HoTen, NULL AS ChucVu;
END;
GO

-- Đặt Phòng
CREATE PROCEDURE sp_TaoDonDatPhong
    @MaKH INT,
    @MaPhong INT,
    @NgayNhan DATE,
    @NgayTra DATE
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON; 
    SET TRANSACTION ISOLATION LEVEL SERIALIZABLE; -- Mức cô lập cao nhất

    BEGIN TRY
        BEGIN TRANSACTION;
            
        IF @NgayNhan < CAST(GETDATE() AS DATE) OR @NgayTra <= @NgayNhan
        BEGIN
            THROW 50001, N'Ngày đặt phòng không hợp lệ!', 1;
        END

        IF EXISTS (
            SELECT 1 FROM DatPhong
            WHERE MaPhong = @MaPhong
              AND TrangThai IN (N'Đã đặt', N'Đang ở')
              AND (@NgayNhan < NgayTra AND @NgayTra > NgayNhan)
        )
        BEGIN
             THROW 50002, N'Phòng đã bị trùng lịch trong khoảng thời gian này!', 1;
        END;

        DECLARE @GiaPhong DECIMAL(18,2);
        SELECT @GiaPhong = lp.GiaCoBan 
        FROM Phong p JOIN LoaiPhong lp ON p.MaLoaiPhong = lp.MaLoaiPhong
        WHERE p.MaPhong = @MaPhong;

        DECLARE @NgayO INT = DATEDIFF(DAY, @NgayNhan, @NgayTra);
        IF @NgayO <= 0 SET @NgayO = 1;

        INSERT INTO DatPhong (MaKH, MaPhong, NgayNhan, NgayTra, TrangThai, TongTienDuKien)
        VALUES (@MaKH, @MaPhong, @NgayNhan, @NgayTra, N'Đã đặt', ISNULL(@GiaPhong, 0) * @NgayO);

        UPDATE Phong SET TrangThai = N'Đã đặt' WHERE MaPhong = @MaPhong;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- Tìm kiếm phòng nâng cao
CREATE PROCEDURE sp_TimKiemPhong
    @NgayDen DATE,
    @NgayDi DATE,
    @GiaMin DECIMAL(18,2) = NULL,
    @GiaMax DECIMAL(18,2) = NULL,
    @SucChua INT = NULL
AS
BEGIN
    
    SELECT P.MaPhong, P.SoPhong, LP.TenLoaiPhong, LP.GiaCoBan, LP.SucChua, LP.HinhAnh
    FROM Phong P
    JOIN LoaiPhong LP ON P.MaLoaiPhong = LP.MaLoaiPhong
    WHERE 
        (@GiaMin IS NULL OR LP.GiaCoBan >= @GiaMin)
    AND (@GiaMax IS NULL OR LP.GiaCoBan <= @GiaMax)
    AND (@SucChua IS NULL OR LP.SucChua >= @SucChua)
    AND NOT EXISTS (
        SELECT 1 FROM DatPhong DP
        WHERE DP.MaPhong = P.MaPhong
        AND DP.TrangThai IN (N'Đã đặt', N'Đang ở')
        AND (@NgayDen < DP.NgayTra AND @NgayDi > DP.NgayNhan)
    )
    AND P.TrangThai != N'Bảo trì'; 
END;
GO

-- Thủ tục Check-In 
CREATE PROCEDURE sp_CheckIn
    @MaDatPhong INT
AS
BEGIN
    BEGIN TRANSACTION;
    BEGIN TRY
        DECLARE @MaPhong INT;
        SELECT @MaPhong = MaPhong FROM DatPhong WHERE MaDatPhong = @MaDatPhong;

        UPDATE DatPhong SET TrangThai = N'Đang ở' WHERE MaDatPhong = @MaDatPhong;
        UPDATE Phong SET TrangThai = N'Đang sử dụng' WHERE MaPhong = @MaPhong;
        INSERT INTO HoaDon (MaDatPhong, NgayLap, TongTien, TrangThaiTT)
        VALUES (@MaDatPhong, GETDATE(), 0, N'Chưa thanh toán');

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Thủ tục Check-Out
CREATE PROCEDURE sp_CheckOut
    @MaHD INT,
    @PhuongThucTT NVARCHAR(50)
AS
BEGIN
    DECLARE @TongTien DECIMAL(18,2);
    SET @TongTien = dbo.fn_TinhTongTienHoaDon(@MaHD);

    UPDATE HoaDon 
    SET TongTien = @TongTien, 
        TrangThaiTT = N'Đã thanh toán',
        PhuongThucTT = @PhuongThucTT,
        NgayLap = GETDATE()
    WHERE MaHD = @MaHD;

    DECLARE @MaDatPhong INT;
    SELECT @MaDatPhong = MaDatPhong FROM HoaDon WHERE MaHD = @MaHD;

    UPDATE DatPhong SET TrangThai = N'Đã trả' WHERE MaDatPhong = @MaDatPhong;
    
    DECLARE @MaPhong INT;
    SELECT @MaPhong = MaPhong FROM DatPhong WHERE MaDatPhong = @MaDatPhong;
    
    UPDATE Phong SET TrangThai = N'Trống' WHERE MaPhong = @MaPhong;
END;
GO

-- Bảo trì hàng loạt
CREATE PROCEDURE sp_BaoTriHangLoatTheoLoaiPhong
    @MaLoaiPhong INT,
    @MoTaBaoTri NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaPhongHienTai INT;
    DECLARE cur_PhongCanBaoTri CURSOR FOR
        SELECT MaPhong FROM Phong
        WHERE MaLoaiPhong = @MaLoaiPhong AND TrangThai = N'Trống';

    OPEN cur_PhongCanBaoTri;
    FETCH NEXT FROM cur_PhongCanBaoTri INTO @MaPhongHienTai;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        UPDATE Phong SET TrangThai = N'Bảo trì' WHERE MaPhong = @MaPhongHienTai;
        INSERT INTO BaoTriPhong (MaPhong, MoTa, TrangThai) VALUES (@MaPhongHienTai, @MoTaBaoTri, N'Đang xử lý');
        FETCH NEXT FROM cur_PhongCanBaoTri INTO @MaPhongHienTai;
    END;

    CLOSE cur_PhongCanBaoTri;
    DEALLOCATE cur_PhongCanBaoTri;
END;
GO

-- ======================================================================================
-- TRIGGERS
-- ======================================================================================

CREATE TRIGGER trg_CapNhatTrangThaiPhong
ON DatPhong
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(TrangThai)
    BEGIN
        UPDATE P SET P.TrangThai = N'Đang sử dụng'
        FROM Phong P JOIN inserted i ON P.MaPhong = i.MaPhong
        WHERE i.TrangThai = N'Đang ở';

        UPDATE P SET P.TrangThai = N'Trống'
        FROM Phong P JOIN inserted i ON P.MaPhong = i.MaPhong
        WHERE i.TrangThai IN (N'Đã trả', N'Đã hủy');
    END
END;
GO

CREATE TRIGGER trg_TuDongCapNhatTongTien
ON ChiTietDichVuAnUong
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @DanhSachHD TABLE (MaHD INT);
    INSERT INTO @DanhSachHD (MaHD)
    SELECT DISTINCT MaHD FROM inserted WHERE MaHD IS NOT NULL
    UNION 
    SELECT DISTINCT MaHD FROM deleted WHERE MaHD IS NOT NULL;

    UPDATE H
    SET TongTien = dbo.fn_TinhTongTienHoaDon(H.MaHD)
    FROM HoaDon H
    JOIN @DanhSachHD T ON H.MaHD = T.MaHD;
END;
GO

CREATE TRIGGER trg_ChanXoaHoaDon
ON HoaDon
FOR DELETE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM deleted WHERE TrangThaiTT = N'Đã thanh toán')
    BEGIN
        RAISERROR(N'Không thể xóa hóa đơn đã thanh toán! Hãy dùng chức năng Hủy thay thế.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO


CREATE TRIGGER trg_TheoDoiGiaPhong
ON LoaiPhong
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Chỉ ghi log nếu Giá cơ bản bị thay đổi
    IF UPDATE(GiaCoBan)
    BEGIN
        INSERT INTO LichSuHeThong (NguoiThucHien, HanhDong, BangAnhHuong, NoiDungCu, NoiDungMoi)
        SELECT 
            SYSTEM_USER, -- Tên user SQL đang chạy
            'UPDATE GIÁ',
            'LoaiPhong',
            CAST(d.GiaCoBan AS NVARCHAR(50)), -- Giá cũ
            CAST(i.GiaCoBan AS NVARCHAR(50))  -- Giá mới
        FROM deleted d
        JOIN inserted i ON d.MaLoaiPhong = i.MaLoaiPhong;
    END
END;
GO

-- ======================================================================================
-- BACKUP & AUTOMATION
-- ======================================================================================

-- Full Backup 
CREATE OR ALTER PROCEDURE sp_SaoLuu_DayDu
    @DuongDanTuyChinh NVARCHAR(255) = NULL
AS
BEGIN
    DECLARE @TenFile NVARCHAR(255);
    DECLARE @ThuMucLuu NVARCHAR(255);
    DECLARE @ThoiGian NVARCHAR(50) = CONVERT(NVARCHAR(20), GETDATE(), 112) + '_' + REPLACE(CONVERT(NVARCHAR(20), GETDATE(), 108), ':', '');

    -- 1. Xác định đường dẫn
    IF @DuongDanTuyChinh IS NOT NULL
    BEGIN
        SET @ThuMucLuu = @DuongDanTuyChinh;
        IF RIGHT(@ThuMucLuu, 1) <> '\' SET @ThuMucLuu = @ThuMucLuu + '\';
    END
    ELSE
    BEGIN
        EXEC master.dbo.xp_instance_regread 
            N'HKEY_LOCAL_MACHINE', N'Software\Microsoft\Microsoft SQL Server\MSSQLServer', N'BackupDirectory', @ThuMucLuu OUTPUT;
        IF @ThuMucLuu IS NULL SET @ThuMucLuu = 'C:\';
        IF RIGHT(@ThuMucLuu, 1) <> '\' SET @ThuMucLuu = @ThuMucLuu + '\';
    END

    -- 2. Tự động tạo thư mục nếu chưa tồn tại
    -- Nếu chưa có thì tạo, có rồi thì thôi, không báo lỗi.
    EXEC master.dbo.xp_create_subdir @ThuMucLuu;

    -- 3. Tạo tên file và Backup
    SET @TenFile = @ThuMucLuu + 'QL_KhachSan_Full_' + @ThoiGian + '.bak';

    BACKUP DATABASE QL_KhachSan
    TO DISK = @TenFile
    WITH FORMAT, NAME = 'Full Backup Auto Create Folder';
    
    PRINT N'Đã Backup Full thành công tại: ' + @TenFile;
END;
GO

-- Diff Backup
CREATE OR ALTER PROCEDURE sp_SaoLuu_ChenhLech
    @DuongDanTuyChinh NVARCHAR(255) = NULL
AS
BEGIN
    DECLARE @TenFile NVARCHAR(255);
    DECLARE @ThuMucLuu NVARCHAR(255);
    DECLARE @ThoiGian NVARCHAR(50) = CONVERT(NVARCHAR(20), GETDATE(), 112) + '_' + REPLACE(CONVERT(NVARCHAR(20), GETDATE(), 108), ':', '');

    IF @DuongDanTuyChinh IS NOT NULL
    BEGIN
        SET @ThuMucLuu = @DuongDanTuyChinh;
        IF RIGHT(@ThuMucLuu, 1) <> '\' SET @ThuMucLuu = @ThuMucLuu + '\';
    END
    ELSE
    BEGIN
        EXEC master.dbo.xp_instance_regread 
            N'HKEY_LOCAL_MACHINE', N'Software\Microsoft\Microsoft SQL Server\MSSQLServer', N'BackupDirectory', @ThuMucLuu OUTPUT;
        IF @ThuMucLuu IS NULL SET @ThuMucLuu = 'C:\';
        IF RIGHT(@ThuMucLuu, 1) <> '\' SET @ThuMucLuu = @ThuMucLuu + '\';
    END

    -- Tự động tạo thư mục
    EXEC master.dbo.xp_create_subdir @ThuMucLuu;

    SET @TenFile = @ThuMucLuu + 'QL_KhachSan_Diff_' + @ThoiGian + '.bak';

    BACKUP DATABASE QL_KhachSan
    TO DISK = @TenFile
    WITH DIFFERENTIAL, NAME = 'Diff Backup Auto Create Folder';
    
    PRINT N'Đã Backup Diff thành công tại: ' + @TenFile;
END;
GO

-- Khôi phục
USE master;
GO
CREATE OR ALTER PROCEDURE sp_KhoiPhuc_TuFileFull
    @DuongDanFile NVARCHAR(255)
AS
BEGIN
    IF EXISTS (SELECT * FROM sys.databases WHERE name = 'QL_KhachSan')
    BEGIN
        ALTER DATABASE QL_KhachSan SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    END

    RESTORE DATABASE QL_KhachSan
    FROM DISK = @DuongDanFile
    WITH REPLACE, RECOVERY;

    ALTER DATABASE QL_KhachSan SET MULTI_USER;
    PRINT N'Khôi phục thành công!';
END;
GO

-- THIẾT LẬP JOB TỰ ĐỘNG (FULL, DIFF, CLEANUP)
USE msdb;
GO

-- Job 1: Full Backup (Chủ Nhật)
DECLARE @JobFull NVARCHAR(100) = 'Job_QLKS_Full_Weekly';
IF EXISTS (SELECT job_id FROM msdb.dbo.sysjobs WHERE name = @JobFull) EXEC sp_delete_job @job_name = @JobFull;

EXEC sp_add_job @job_name = @JobFull, @enabled = 1, @description = N'Sao lưu Full 00:00 CN';
EXEC sp_add_jobstep @job_name = @JobFull, @step_name = N'Run Full SP', 
    @command = N'EXEC QL_KhachSan.dbo.sp_SaoLuu_DayDu;', 
    @database_name = N'QL_KhachSan';
EXEC sp_add_schedule @schedule_name = N'Lich_CN', @freq_type = 8, @freq_interval = 1, 
    @freq_recurrence_factor = 1, @active_start_time = 000000;
EXEC sp_attach_schedule @job_name = @JobFull, @schedule_name = N'Lich_CN';
EXEC sp_add_jobserver @job_name = @JobFull, @server_name = N'(local)';

-- Job 2: Diff Backup (Hàng ngày trừ CN)
DECLARE @JobDiff NVARCHAR(100) = 'Job_QLKS_Diff_Daily';
IF EXISTS (SELECT job_id FROM msdb.dbo.sysjobs WHERE name = @JobDiff) EXEC sp_delete_job @job_name = @JobDiff;

EXEC sp_add_job @job_name = @JobDiff, @enabled = 1, @description = N'Sao lưu Diff 23:00 Hàng ngày';
EXEC sp_add_jobstep @job_name = @JobDiff, @step_name = N'Run Diff SP', 
    @command = N'EXEC QL_KhachSan.dbo.sp_SaoLuu_ChenhLech;', 
    @database_name = N'QL_KhachSan';
EXEC sp_add_schedule @schedule_name = N'Lich_Ngay', @freq_type = 8, 
    @freq_interval = 126, -- T2-T7
    @freq_recurrence_factor = 1, @active_start_time = 230000;
EXEC sp_attach_schedule @job_name = @JobDiff, @schedule_name = N'Lich_Ngay';
EXEC sp_add_jobserver @job_name = @JobDiff, @server_name = N'(local)';

-- Job 3: Auto Cleanup (Dọn dẹp đơn quá hạn & Update phòng bảo trì) - Chạy 02:00 sáng
DECLARE @JobClean NVARCHAR(100) = 'Job_QLKS_AutoClean';
IF EXISTS (SELECT job_id FROM msdb.dbo.sysjobs WHERE name = @JobClean) EXEC sp_delete_job @job_name = @JobClean;

EXEC sp_add_job @job_name = @JobClean, @enabled = 1, @description = N'Dọn dẹp Booking quá hạn';
EXEC sp_add_jobstep @job_name = @JobClean, @step_name = N'Huy Booking Qua Han', 
    @command = N'
        -- Hủy đơn quá hạn check-in
        UPDATE DatPhong SET TrangThai = N''Đã hủy'' 
        WHERE TrangThai = N''Đã đặt'' AND NgayNhan < CAST(GETDATE() - 1 AS DATE);
        
        -- Cập nhật lại phòng tương ứng về Trống
        UPDATE Phong SET TrangThai = N''Trống''
        WHERE MaPhong IN (SELECT MaPhong FROM DatPhong WHERE TrangThai = N''Đã hủy'' AND NgayNhan < CAST(GETDATE() - 1 AS DATE));
    ', 
    @database_name = N'QL_KhachSan';
EXEC sp_add_schedule @schedule_name = N'Lich_DonDep', @freq_type = 4, -- Hàng ngày
    @freq_interval = 1, @active_start_time = 020000; -- 2h sáng
EXEC sp_attach_schedule @job_name = @JobClean, @schedule_name = N'Lich_DonDep';
EXEC sp_add_jobserver @job_name = @JobClean, @server_name = N'(local)';
GO

-- ======================================================================================
-- PHÂN QUYỀN (SECURITY)
-- ======================================================================================
USE QL_KhachSan;
GO

CREATE ROLE role_LeTan;
CREATE ROLE role_QuanLy;
CREATE ROLE role_KeToan;

GRANT SELECT ON Phong TO role_LeTan;
GRANT SELECT ON LoaiPhong TO role_LeTan;
GRANT SELECT, INSERT, UPDATE ON DatPhong TO role_LeTan;
GRANT SELECT, INSERT, UPDATE ON KhachHang TO role_LeTan;
GRANT SELECT, INSERT, UPDATE ON HoaDon TO role_LeTan;
GRANT EXECUTE ON OBJECT::dbo.sp_TaoDonDatPhong TO role_LeTan;
GRANT EXECUTE ON OBJECT::dbo.sp_CheckIn TO role_LeTan;
GRANT EXECUTE ON OBJECT::dbo.sp_CheckOut TO role_LeTan;
GRANT EXECUTE ON OBJECT::dbo.sp_TimKiemPhong TO role_LeTan;
-- Cấp quyền cho Lễ tân chạy Login SP
GRANT EXECUTE ON OBJECT::dbo.sp_KiemTraDangNhap TO role_LeTan; 

GRANT SELECT, INSERT, UPDATE, DELETE ON HoaDon TO role_KeToan;
GRANT SELECT ON NhanVien TO role_KeToan;
GRANT SELECT ON LichSuHeThong TO role_QuanLy; -- Chỉ quản lý xem được Log
GRANT SELECT ON v_TrangThaiPhongHienTai TO role_LeTan; -- Cho phép xem View

GRANT CONTROL TO role_QuanLy;
GO

-- Tạo Login Mẫu
USE master;
GO
IF NOT EXISTS (SELECT name FROM sys.sql_logins WHERE name = 'login_LeTan')
    CREATE LOGIN login_LeTan WITH PASSWORD = N'LeTan@123', CHECK_POLICY = OFF;
GO

USE QL_KhachSan;
GO
IF NOT EXISTS (SELECT name FROM sys.database_principals WHERE name = 'user_LeTan')
    CREATE USER user_LeTan FOR LOGIN login_LeTan;
ALTER ROLE role_LeTan ADD MEMBER user_LeTan;
GO

