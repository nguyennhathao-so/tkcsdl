-- ============================================================
-- HỆ THỐNG QUẢN LÝ NHÀ HÀNG
-- Dựa trên lược đồ quan hệ đã chuẩn hóa (2NF/3NF)
-- MySQL 8.0+
-- ============================================================

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS CHI_TIET_HOA_DON, KHACH_DAT_MON, LAY_HANG_KHO, PHUC_VU,
                     HOA_DON, DON_HANG, SDT_KHACH_HANG, KHACH_HANG,
                     BAN, UU_DAI_MON_AN, MON_AN,
                     KHO, PHONG, SDT_NHAN_VIEN, SDT_CHI_NHANH,
                     NHAN_VIEN, CHI_NHANH;
SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- 1. CHI_NHANH
--    CHI_NHANH (MaChiNhanh, TenChiNhanh, DiaChi, MaQuanLy)
-- ============================================================
CREATE TABLE CHI_NHANH (
    MaChiNhanh  CHAR(5)       NOT NULL,
    TenChiNhanh NVARCHAR(40)  NOT NULL,
    DiaChi      NVARCHAR(100) NOT NULL,
    MaQuanLy    CHAR(5)       NULL,        -- FK → NHAN_VIEN, thêm sau
    PRIMARY KEY (MaChiNhanh)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 2. SDT_CHI_NHANH (đa trị)
--    SDT_CHI_NHANH (MaChiNhanh, SoDienThoai)
-- ============================================================
CREATE TABLE SDT_CHI_NHANH (
    MaChiNhanh  CHAR(5)  NOT NULL,
    SoDienThoai CHAR(11) NOT NULL,
    PRIMARY KEY (MaChiNhanh, SoDienThoai),
    FOREIGN KEY (MaChiNhanh) REFERENCES CHI_NHANH(MaChiNhanh)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 3. NHAN_VIEN
--    NHAN_VIEN (MaNhanVien, GioiTinh, CaLamViec, Luong, Thuong,
--               TongLuong, SoDinhDanh, GioVao, GioRa, ChucVu,
--               TrangThai, ChamCong, MaChiNhanhLamViec)
-- ============================================================
CREATE TABLE NHAN_VIEN (
    MaNhanVien       CHAR(5)       NOT NULL,
    HoTen            NVARCHAR(40)  NOT NULL,
    GioiTinh         CHAR(1)       NOT NULL COMMENT 'M: Nam, F: Nữ',
    SoDinhDanh       CHAR(14)      NOT NULL UNIQUE,
    ChucVu           NVARCHAR(20)  NOT NULL,
    CaLamViec        NVARCHAR(20)  NOT NULL COMMENT 'Sáng/Tối/Đêm',
    GioVao           TIME          NOT NULL,
    GioRa            TIME          NOT NULL,
    TrangThai        NVARCHAR(15)  NOT NULL DEFAULT N'Đang làm',
    ChamCong         NVARCHAR(20)  NULL      COMMENT 'Toàn thời gian/Bán thời gian',
    Luong            INT           NOT NULL,
    Thuong           INT           NULL      DEFAULT 0,
    TongLuong        INT           NULL      COMMENT 'Tự tính qua trigger: Luong + Thuong',
    DanhGiaThang     NVARCHAR(20)  NULL,
    NgayBatDau       DATE          NULL,
    MaChiNhanhLamViec CHAR(5)      NOT NULL, -- FK → CHI_NHANH
    PRIMARY KEY (MaNhanVien),
    FOREIGN KEY (MaChiNhanhLamViec) REFERENCES CHI_NHANH(MaChiNhanh)
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Trigger tự động tính TongLuong khi INSERT
CREATE TRIGGER trg_NV_Insert
BEFORE INSERT ON NHAN_VIEN
FOR EACH ROW
    SET NEW.TongLuong = NEW.Luong + IFNULL(NEW.Thuong, 0);

-- Trigger tự động cập nhật TongLuong khi UPDATE
CREATE TRIGGER trg_NV_Update
BEFORE UPDATE ON NHAN_VIEN
FOR EACH ROW
    SET NEW.TongLuong = NEW.Luong + IFNULL(NEW.Thuong, 0);

-- Thêm FK MaQuanLy vào CHI_NHANH sau khi có NHAN_VIEN
ALTER TABLE CHI_NHANH
    ADD CONSTRAINT FK_CN_QuanLy
    FOREIGN KEY (MaQuanLy) REFERENCES NHAN_VIEN(MaNhanVien)
    ON UPDATE CASCADE;

-- ============================================================
-- 4. SDT_NHAN_VIEN (đa trị)
--    SDT_NHAN_VIEN (MaNhanVien, SoDienThoai)
-- ============================================================
CREATE TABLE SDT_NHAN_VIEN (
    MaNhanVien  CHAR(5)  NOT NULL,
    SoDienThoai CHAR(11) NOT NULL,
    PRIMARY KEY (MaNhanVien, SoDienThoai),
    FOREIGN KEY (MaNhanVien) REFERENCES NHAN_VIEN(MaNhanVien)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 5. PHONG
--    PHONG (MaPhong, TenPhong, LoaiPhong, NoiDungPhong, MaChiNhanh)
-- ============================================================
CREATE TABLE PHONG (
    MaPhong     CHAR(5)       NOT NULL,
    TenPhong    NVARCHAR(50)  NOT NULL,
    LoaiPhong   NVARCHAR(50)  NOT NULL COMMENT 'Riêng tư/Sự kiện/Hội họp/Lounge...',
    NoiDungPhong NVARCHAR(200) NULL,
    MaChiNhanh  CHAR(5)       NULL,
    PRIMARY KEY (MaPhong),
    FOREIGN KEY (MaChiNhanh) REFERENCES CHI_NHANH(MaChiNhanh)
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 6. KHO
--    KHO (MaNguyenLieu, TenNguyenLieu, SoLuong, ChiPhi, DonViTinh, MaPhong)
-- ============================================================
CREATE TABLE KHO (
    MaNguyenLieu  INT            NOT NULL AUTO_INCREMENT,
    TenNguyenLieu NVARCHAR(100)  NOT NULL,
    SoLuong       INT            NOT NULL DEFAULT 0,
    ChiPhi        DECIMAL(12,2)  NULL,
    DonViTinh     NVARCHAR(20)   NULL COMMENT 'Kg/Lít/Cái...',
    MaPhong       CHAR(5)        NULL,
    PRIMARY KEY (MaNguyenLieu),
    FOREIGN KEY (MaPhong) REFERENCES PHONG(MaPhong)
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 7. MON_AN
--    MON_AN (MaMonAn, TenMonAn, Gia, KichCo, DanhMuc, MoTa)
-- ============================================================
CREATE TABLE MON_AN (
    MaMonAn  CHAR(5)        NOT NULL,
    TenMonAn NVARCHAR(50)   NOT NULL,
    Gia      DECIMAL(12,2)  NOT NULL,
    KichCo   NVARCHAR(20)   NULL COMMENT 'Nhỏ/Vừa/Lớn',
    DanhMuc  NVARCHAR(30)   NULL COMMENT 'Món chính/Khai vị/Tráng miệng/Đồ uống...',
    MoTa     NVARCHAR(255)  NULL,
    PRIMARY KEY (MaMonAn)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 8. UU_DAI_MON_AN (đa trị)
--    UU_DAI_MON_AN (MaMonAn, UuDai)
-- ============================================================
CREATE TABLE UU_DAI_MON_AN (
    MaMonAn CHAR(5)      NOT NULL,
    UuDai   NVARCHAR(50) NOT NULL,
    PRIMARY KEY (MaMonAn, UuDai),
    FOREIGN KEY (MaMonAn) REFERENCES MON_AN(MaMonAn)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 9. BAN
--    BAN (SoBan, Tang, SucChua, TrangThai, NoiDungBan, MaMonAn, MaNhanVien)
-- ============================================================
CREATE TABLE BAN (
    SoBan      INT           NOT NULL,
    Tang       INT           NOT NULL,
    SucChua    INT           NOT NULL,
    TrangThai  NVARCHAR(20)  NOT NULL DEFAULT N'Trống',
    NoiDungBan NVARCHAR(50)  NOT NULL,
    MaMonAn    CHAR(5)       NULL,  -- món đang gắn với bàn
    MaNhanVien CHAR(5)       NULL,  -- nhân viên phụ trách bàn
    PRIMARY KEY (SoBan),
    FOREIGN KEY (MaMonAn)    REFERENCES MON_AN(MaMonAn)    ON UPDATE CASCADE,
    FOREIGN KEY (MaNhanVien) REFERENCES NHAN_VIEN(MaNhanVien) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 10. KHACH_HANG
--     KHACH_HANG (MaKhachHang, TenKhachHang, Cemail, Duong, KhuVuc, SoBan)
-- ============================================================
CREATE TABLE KHACH_HANG (
    MaKhachHang  CHAR(5)      NOT NULL,
    TenKhachHang NVARCHAR(40) NOT NULL,
    Cemail       VARCHAR(50)  NULL,
    Duong        NVARCHAR(50) NULL,
    KhuVuc       NVARCHAR(50) NULL,
    SoBan        INT          NULL,   -- bàn khách đang ngồi (hiện tại)
    PRIMARY KEY (MaKhachHang),
    FOREIGN KEY (SoBan) REFERENCES BAN(SoBan) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 11. SDT_KHACH_HANG (đa trị)
--     SDT_KHACH_HANG (MaKhachHang, SoDienThoai)
-- ============================================================
CREATE TABLE SDT_KHACH_HANG (
    MaKhachHang CHAR(5)  NOT NULL,
    SoDienThoai CHAR(11) NOT NULL,
    PRIMARY KEY (MaKhachHang, SoDienThoai),
    FOREIGN KEY (MaKhachHang) REFERENCES KHACH_HANG(MaKhachHang)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 12. DON_HANG
--     DON_HANG (MaDonHang, LoaiDonHang, NgayGioDonHang, SoMonDaDat,
--               MaKhachHang, MaNhanVienTiepNhan)
-- ============================================================
CREATE TABLE DON_HANG (
    MaDonHang           INT           NOT NULL AUTO_INCREMENT,
    LoaiDonHang         NVARCHAR(20)  NOT NULL COMMENT 'Tại chỗ/Mang về/Giao hàng',
    NgayGioDonHang      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    SoMonDaDat          INT           NOT NULL DEFAULT 0,
    MaKhachHang         CHAR(5)       NOT NULL,
    MaNhanVienTiepNhan  CHAR(5)       NULL,
    PRIMARY KEY (MaDonHang),
    FOREIGN KEY (MaKhachHang)        REFERENCES KHACH_HANG(MaKhachHang) ON UPDATE CASCADE,
    FOREIGN KEY (MaNhanVienTiepNhan) REFERENCES NHAN_VIEN(MaNhanVien)   ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 13. HOA_DON
--     HOA_DON (MaHoaDon, TongGia, GiamGia, Thue, LoaiHoaDon,
--              MaKhachHang, MaNhanVienLap, SoBan)
-- ============================================================
CREATE TABLE HOA_DON (
    MaHoaDon      VARCHAR(9)    NOT NULL,
    LoaiHoaDon    NVARCHAR(30)  NOT NULL COMMENT 'Tại chỗ/Mang về/Giao hàng',
    NgayGioLap    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    DiaChiKhach   NVARCHAR(100) NULL,
    TongTienMon   DECIMAL(12,2) NOT NULL DEFAULT 0,
    GiamGia       DECIMAL(12,2) NULL     DEFAULT 0,
    Thue          DECIMAL(12,2) NOT NULL DEFAULT 0,
    PhiGiaoHang   DECIMAL(12,2) NULL     DEFAULT 0,
    TongGia       DECIMAL(12,2) NULL     COMMENT 'Snapshot: TongTienMon - GiamGia + Thue + PhiGiaoHang',
    SoBan         INT           NULL,
    MaKhachHang   CHAR(5)       NULL,
    MaNhanVienLap CHAR(5)       NULL,
    PRIMARY KEY (MaHoaDon),
    FOREIGN KEY (MaKhachHang)   REFERENCES KHACH_HANG(MaKhachHang) ON UPDATE CASCADE,
    FOREIGN KEY (MaNhanVienLap) REFERENCES NHAN_VIEN(MaNhanVien)   ON UPDATE CASCADE,
    FOREIGN KEY (SoBan)         REFERENCES BAN(SoBan)              ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Trigger tự động tính TongGia khi INSERT hóa đơn
CREATE TRIGGER trg_HD_Insert
BEFORE INSERT ON HOA_DON
FOR EACH ROW
    SET NEW.TongGia = NEW.TongTienMon
                    - IFNULL(NEW.GiamGia, 0)
                    + NEW.Thue
                    + IFNULL(NEW.PhiGiaoHang, 0);

-- Trigger tự động cập nhật TongGia khi UPDATE hóa đơn
CREATE TRIGGER trg_HD_Update
BEFORE UPDATE ON HOA_DON
FOR EACH ROW
    SET NEW.TongGia = NEW.TongTienMon
                    - IFNULL(NEW.GiamGia, 0)
                    + NEW.Thue
                    + IFNULL(NEW.PhiGiaoHang, 0);

-- ============================================================
-- 14. PHUC_VU (N-N: Nhân viên ↔ Khách hàng)
--     PHUC_VU (MaNhanVien, MaKhachHang)
-- ============================================================
CREATE TABLE PHUC_VU (
    MaNhanVien  CHAR(5) NOT NULL,
    MaKhachHang CHAR(5) NOT NULL,
    PRIMARY KEY (MaNhanVien, MaKhachHang),
    FOREIGN KEY (MaNhanVien)  REFERENCES NHAN_VIEN(MaNhanVien)   ON UPDATE CASCADE,
    FOREIGN KEY (MaKhachHang) REFERENCES KHACH_HANG(MaKhachHang) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 15. LAY_HANG_KHO (N-N: Nhân viên ↔ Kho)
--     LAY_HANG_KHO (MaNhanVien, MaNguyenLieu)
-- ============================================================
CREATE TABLE LAY_HANG_KHO (
    MaNhanVien   CHAR(5) NOT NULL,
    MaNguyenLieu INT     NOT NULL,
    PRIMARY KEY (MaNhanVien, MaNguyenLieu),
    FOREIGN KEY (MaNhanVien)   REFERENCES NHAN_VIEN(MaNhanVien) ON UPDATE CASCADE,
    FOREIGN KEY (MaNguyenLieu) REFERENCES KHO(MaNguyenLieu)     ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 16. KHACH_DAT_MON (N-N: Khách hàng ↔ Món ăn)
--     KHACH_DAT_MON (MaKhachHang, MaMonAn)
-- ============================================================
CREATE TABLE KHACH_DAT_MON (
    MaKhachHang CHAR(5) NOT NULL,
    MaMonAn     CHAR(5) NOT NULL,
    SoLuong     INT     NOT NULL DEFAULT 1,
    PRIMARY KEY (MaKhachHang, MaMonAn),
    FOREIGN KEY (MaKhachHang) REFERENCES KHACH_HANG(MaKhachHang) ON UPDATE CASCADE,
    FOREIGN KEY (MaMonAn)     REFERENCES MON_AN(MaMonAn)          ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 17. CHI_TIET_HOA_DON (N-N: Hóa đơn ↔ Món ăn)
--     CHI_TIET_HOA_DON (MaHoaDon, MaMonAn)
-- ============================================================
CREATE TABLE CHI_TIET_HOA_DON (
    MaHoaDon          VARCHAR(9)    NOT NULL,
    MaMonAn           CHAR(5)       NOT NULL,
    SoLuong           INT           NOT NULL DEFAULT 1,
    GiaTaiThoiDiemMua DECIMAL(12,2) NOT NULL COMMENT 'Snapshot giá món lúc thanh toán',
    PRIMARY KEY (MaHoaDon, MaMonAn),
    FOREIGN KEY (MaHoaDon) REFERENCES HOA_DON(MaHoaDon) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (MaMonAn)  REFERENCES MON_AN(MaMonAn)   ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- DỮ LIỆU MẪU
-- ============================================================

-- CHI_NHANH (chưa có MaQuanLy — nhân viên chưa tạo)
INSERT INTO CHI_NHANH (MaChiNhanh, TenChiNhanh, DiaChi) VALUES
    ('B001', N'Chi nhánh Quận 1',     N'123 Lê Lợi, Q.1, TP.HCM'),
    ('B002', N'Chi nhánh Quận 3',     N'456 Hai Bà Trưng, Q.3, TP.HCM'),
    ('B003', N'Chi nhánh Quận 5',     N'789 Nguyễn Trãi, Q.5, TP.HCM'),
    ('B004', N'Chi nhánh Quận 10',    N'321 Sư Vạn Hạnh, Q.10, TP.HCM'),
    ('B005', N'Chi nhánh Tân Bình',   N'987 Hoàng Văn Thụ, Tân Bình, TP.HCM'),
    ('B006', N'Chi nhánh Phú Nhuận',  N'654 Phan Xích Long, Phú Nhuận, TP.HCM'),
    ('B007', N'Chi nhánh Gò Vấp',     N'852 Nguyễn Kiệm, Gò Vấp, TP.HCM'),
    ('B008', N'Chi nhánh Bình Thạnh', N'369 Đinh Bộ Lĩnh, Bình Thạnh, TP.HCM'),
    ('B009', N'Chi nhánh Quận 7',     N'741 Nguyễn Thị Thập, Q.7, TP.HCM'),
    ('B010', N'Chi nhánh Quận 2',     N'258 Mai Chí Thọ, Q.2, TP.HCM');

-- SDT_CHI_NHANH
INSERT INTO SDT_CHI_NHANH VALUES
    ('B001','02838221001'),('B001','02838221002'),
    ('B002','02838331001'),
    ('B003','02838551001'),
    ('B004','02838101001'),
    ('B005','02838811001');

-- NHAN_VIEN
INSERT INTO NHAN_VIEN (MaNhanVien, HoTen, GioiTinh, SoDinhDanh, ChucVu, CaLamViec,
                       GioVao, GioRa, TrangThai, ChamCong, Luong, Thuong,
                       DanhGiaThang, NgayBatDau, MaChiNhanhLamViec) VALUES
    ('S001', N'Nguyễn Văn An',   'M', '12345678901234', N'Phục vụ', N'Sáng', '08:00','16:00', N'Đang làm', N'Toàn thời gian', 2000, 100,  N'Tốt',      '2022-01-01','B001'),
    ('S002', N'Trần Thị Bình',   'F', '98765432101234', N'Đầu bếp', N'Tối',  '14:00','22:00', N'Đang làm', N'Toàn thời gian', 3000, 200,  N'Xuất sắc', '2021-12-01','B001'),
    ('S003', N'Lê Hoàng Cường',  'M', '54321098701234', N'Pha chế', N'Đêm',  '19:00','23:00', N'Đang làm', N'Bán thời gian',  1500, NULL, N'Khá',      '2023-03-15','B002'),
    ('S004', N'Phạm Thu Dung',   'F', '45678901231234', N'Phục vụ', N'Sáng', '09:00','17:00', N'Đang làm', N'Toàn thời gian', 1800, 50,   N'Tốt',      '2022-06-10','B002'),
    ('S005', N'Võ Tấn Đạt',      'M', '65432109871234', N'Quản lý', N'Sáng', '08:00','18:00', N'Đang làm', N'Toàn thời gian', 5000, 500,  N'Xuất sắc', '2021-10-15','B003'),
    ('S006', N'Đặng Mai Hoa',    'F', '78901234561234', N'Tiếp tân',N'Tối',  '16:00','21:00', N'Đang làm', N'Bán thời gian',  1200, NULL, N'Tốt',      '2023-01-20','B003'),
    ('S007', N'Bùi Hữu Nghĩa',  'M', '21098765431234', N'Đầu bếp', N'Sáng', '07:00','15:00', N'Đang làm', N'Toàn thời gian', 3000, 200,  N'Xuất sắc', '2022-09-05','B004'),
    ('S008', N'Hồ Ngọc Linh',   'F', '90123456781234', N'Phục vụ', N'Tối',  '15:00','23:00', N'Đang làm', N'Toàn thời gian', 1800, 50,   N'Tốt',      '2023-05-10','B004'),
    ('S009', N'Đinh Tấn Phát',  'M', '54321098711234', N'Pha chế', N'Đêm',  '18:00','22:00', N'Đang làm', N'Bán thời gian',  1500, NULL, N'Khá',      '2022-02-15','B005'),
    ('S010', N'Ngô Thị Kiều',   'F', '45678901241234', N'Phục vụ', N'Sáng', '08:00','16:00', N'Đang làm', N'Toàn thời gian', 2000, 100,  N'Tốt',      '2023-08-10','B005');

-- Cập nhật quản lý cho chi nhánh
UPDATE CHI_NHANH SET MaQuanLy = 'S001' WHERE MaChiNhanh = 'B001';
UPDATE CHI_NHANH SET MaQuanLy = 'S003' WHERE MaChiNhanh = 'B002';
UPDATE CHI_NHANH SET MaQuanLy = 'S005' WHERE MaChiNhanh = 'B003';
UPDATE CHI_NHANH SET MaQuanLy = 'S007' WHERE MaChiNhanh = 'B004';
UPDATE CHI_NHANH SET MaQuanLy = 'S009' WHERE MaChiNhanh = 'B005';

-- SDT_NHAN_VIEN
INSERT INTO SDT_NHAN_VIEN VALUES
    ('S001','0901234561'),('S001','0912345672'),
    ('S002','0923456783'),
    ('S003','0934567894'),
    ('S004','0945678905'),
    ('S005','0956789016'),
    ('S006','0967890127'),
    ('S007','0978901238'),
    ('S008','0989012349'),
    ('S009','0990123450'),
    ('S010','0901234560');

-- PHONG
INSERT INTO PHONG (MaPhong, TenPhong, LoaiPhong, NoiDungPhong, MaChiNhanh) VALUES
    ('R001', N'Phòng ăn riêng 1', N'Riêng tư',   N'Phòng khép kín, tối đa 10 người', 'B001'),
    ('R002', N'Phòng ăn riêng 2', N'Riêng tư',   N'Phòng khép kín, tối đa 8 người',  'B001'),
    ('R003', N'Sảnh tiệc A',      N'Sự kiện',    N'Sảnh lớn, tối đa 100 người',      'B002'),
    ('R004', N'Sảnh tiệc B',      N'Sự kiện',    N'Sảnh vừa, tối đa 50 người',       'B002'),
    ('R005', N'Phòng hội nghị 1', N'Hội họp',    N'Màn hình chiếu, máy lạnh',        'B003'),
    ('R006', N'Phòng hội nghị 2', N'Hội họp',    N'Màn hình chiếu, wifi riêng',      'B003'),
    ('R007', N'Sân thượng',       N'Ngoài trời', N'View toàn cảnh thành phố',        'B004'),
    ('R008', N'Quầy Bar',         N'Lounge',     N'Bar cocktail, âm nhạc sống',      'B004'),
    ('R009', N'Phòng VIP',        N'Lounge',     N'Dịch vụ butler riêng',            'B005'),
    ('R010', N'Phòng giải trí',   N'Giải trí',   N'Billiard, karaoke mini',          'B005');

-- KHO
INSERT INTO KHO (MaNguyenLieu, TenNguyenLieu, SoLuong, ChiPhi, DonViTinh, MaPhong) VALUES
    (1,  N'Thịt bò',      50,  10.99, N'Kg',  'R001'),
    (2,  N'Cà chua',     100,   5.99, N'Kg',  'R001'),
    (3,  N'Bột mì',      200,   3.99, N'Kg',  'R002'),
    (4,  N'Ức gà',        30,   8.99, N'Kg',  'R002'),
    (5,  N'Sữa tươi',     80,   4.99, N'Lít', 'R003'),
    (6,  N'Trứng gà',    150,   2.99, N'Cái', 'R003'),
    (7,  N'Hành tây',     40,   7.99, N'Kg',  'R004'),
    (8,  N'Đường',        60,   3.49, N'Kg',  'R004'),
    (9,  N'Phô mai',     100,   1.99, N'Kg',  'R005'),
    (10, N'Khoai tây',    20,   6.99, N'Kg',  'R005');

-- MON_AN
INSERT INTO MON_AN (MaMonAn, TenMonAn, Gia, KichCo, DanhMuc, MoTa) VALUES
    ('MA001', N'Bánh mì Burger',   8.99,  N'Vừa', N'Món chính',   N'Bánh mì kẹp thịt bò với xà lách và cà chua'),
    ('MA002', N'Pizza Margherita', 12.99, N'Lớn', N'Món chính',   N'Pizza cổ điển với phô mai mozzarella tươi'),
    ('MA003', N'Salad',            6.99,  N'Nhỏ', N'Khai vị',     N'Rau trộn với cà chua bi, dưa chuột, sốt balsamic'),
    ('MA004', N'Mì Ý Pasta',       10.99, N'Vừa', N'Món chính',   N'Mì Ý với sốt marinara và thịt viên'),
    ('MA005', N'Súp cà chua',      5.99,  N'Nhỏ', N'Khai vị',     N'Súp cà chua kem với bánh mì bơ tỏi'),
    ('MA006', N'Bít tết',          19.99, N'Lớn', N'Món chính',   N'Bít tết sườn nướng kèm khoai tây nghiền'),
    ('MA007', N'Sushi',            14.99, N'Vừa', N'Món chính',   N'Sushi cuộn thập cẩm với cá tươi và bơ'),
    ('MA008', N'Khoai tây chiên',  3.99,  N'Vừa', N'Ăn kèm',      N'Khoai tây chiên giòn rụm với tương cà'),
    ('MA009', N'Kem',              4.99,  N'Nhỏ', N'Tráng miệng', N'Kem vani với sốt socola và kem tươi'),
    ('MA010', N'Cà phê',           2.99,  N'Vừa', N'Đồ uống',     N'Cà phê pha phin nguyên chất');

-- UU_DAI_MON_AN
INSERT INTO UU_DAI_MON_AN VALUES
    ('MA001', N'Giảm 10% thứ 3 hàng tuần'),
    ('MA002', N'Mua 2 tặng 1 cuối tuần'),
    ('MA006', N'Combo bít tết + đồ uống -15%'),
    ('MA010', N'Miễn phí refill');

-- BAN
INSERT INTO BAN (SoBan, Tang, SucChua, TrangThai, NoiDungBan) VALUES
    (1,  1, 4, N'Đang có khách', N'Bàn tiêu chuẩn'),
    (2,  1, 2, N'Trống',         N'Bàn ghế cao'),
    (3,  1, 6, N'Đang có khách', N'Ghế sofa'),
    (4,  2, 4, N'Trống',         N'Bàn tiêu chuẩn'),
    (5,  2, 2, N'Trống',         N'Bàn ghế cao'),
    (6,  2, 6, N'Đang có khách', N'Ghế sofa'),
    (7,  3, 4, N'Trống',         N'Bàn tiêu chuẩn'),
    (8,  3, 2, N'Trống',         N'Bàn ghế cao'),
    (9,  3, 6, N'Đang có khách', N'Ghế sofa'),
    (10, 4, 4, N'Trống',         N'Bàn tiêu chuẩn');

-- KHACH_HANG
INSERT INTO KHACH_HANG (MaKhachHang, TenKhachHang, Cemail, Duong, KhuVuc, SoBan) VALUES
    ('C001', N'Nguyễn Văn Một', 'mot@email.com',  N'Lê Lợi',             N'Quận 1', 1),
    ('C002', N'Trần Thị Hai',   'hai@email.com',  N'Hai Bà Trưng',       N'Quận 3', NULL),
    ('C003', N'Lê Hoàng Ba',    'ba@email.com',   N'Nguyễn Huệ',         N'Quận 1', 3),
    ('C004', N'Phạm Thu Tư',    'tu@email.com',   N'Trần Hưng Đạo',      N'Quận 5', NULL),
    ('C005', N'Võ Tấn Năm',     'nam@email.com',  N'Nam Kỳ Khởi Nghĩa',  N'Quận 3', 6),
    ('C006', N'Đặng Mai Sáu',   'sau@email.com',  N'Điện Biên Phủ',      N'Bình Thạnh', NULL),
    ('C007', N'Bùi Hữu Bảy',   'bay@email.com',  N'Võ Văn Tần',         N'Quận 3', NULL),
    ('C008', N'Hồ Ngọc Tám',   'tam@email.com',  N'Nguyễn Đình Chiểu',  N'Phú Nhuận', 9),
    ('C009', N'Đinh Tấn Chín',  'chin@email.com', N'Phan Đăng Lưu',      N'Phú Nhuận', NULL),
    ('C010', N'Ngô Thị Mười',  'muoi@email.com', N'Lê Hồng Phong',      N'Quận 5', NULL);

-- SDT_KHACH_HANG
INSERT INTO SDT_KHACH_HANG VALUES
    ('C001','0911111111'),
    ('C002','0922222222'),('C002','0933333333'),
    ('C003','0944444444'),
    ('C004','0955555555'),
    ('C005','0966666666'),
    ('C006','0977777777'),
    ('C007','0988888888'),
    ('C008','0999999999'),
    ('C009','0900000001'),
    ('C010','0911000002');

-- DON_HANG
INSERT INTO DON_HANG (MaDonHang, LoaiDonHang, NgayGioDonHang, SoMonDaDat, MaKhachHang, MaNhanVienTiepNhan) VALUES
    (1,  N'Tại chỗ',   '2023-01-01 18:30:00', 2, 'C001', 'S001'),
    (2,  N'Mang về',   '2023-01-02 20:15:00', 1, 'C002', 'S002'),
    (3,  N'Giao hàng', '2023-01-03 19:45:00', 3, 'C003', 'S003'),
    (4,  N'Tại chỗ',   '2023-01-04 12:00:00', 2, 'C004', 'S004'),
    (5,  N'Mang về',   '2023-01-05 17:30:00', 1, 'C005', 'S005'),
    (6,  N'Giao hàng', '2023-01-06 19:00:00', 4, 'C006', 'S006'),
    (7,  N'Tại chỗ',   '2023-01-07 20:45:00', 2, 'C007', 'S007'),
    (8,  N'Mang về',   '2023-01-08 18:15:00', 1, 'C008', 'S008'),
    (9,  N'Giao hàng', '2023-01-09 21:30:00', 3, 'C009', 'S009'),
    (10, N'Tại chỗ',   '2023-01-10 19:30:00', 2, 'C010', 'S010');

-- KHACH_DAT_MON
INSERT INTO KHACH_DAT_MON VALUES
    ('C001','MA001',1),('C001','MA010',2),
    ('C002','MA003',1),
    ('C003','MA006',1),('C003','MA008',1),('C003','MA009',1),
    ('C004','MA002',1),
    ('C005','MA007',2),
    ('C006','MA004',1),('C006','MA005',1),('C006','MA008',2),('C006','MA010',1),
    ('C007','MA001',1),('C007','MA009',1),
    ('C008','MA006',1),
    ('C009','MA003',1),('C009','MA007',1),('C009','MA010',2),
    ('C010','MA002',1),('C010','MA008',1);

-- HOA_DON (TongGia tự tính qua trigger)
INSERT INTO HOA_DON (MaHoaDon, LoaiHoaDon, NgayGioLap, DiaChiKhach,
                     TongTienMon, GiamGia, Thue, PhiGiaoHang, SoBan,
                     MaKhachHang, MaNhanVienLap) VALUES
    ('HD001', N'Tại chỗ',   '2023-01-01 19:00:00', N'123 Lê Lợi',           11.98, 0,    1.20, NULL, 1,    'C001','S001'),
    ('HD002', N'Mang về',   '2023-01-02 20:30:00', N'456 Hai Bà Trưng',     6.99,  0,    0.70, NULL, NULL, 'C002','S002'),
    ('HD003', N'Tại chỗ',   '2023-01-03 20:00:00', N'789 Nguyễn Huệ',       28.97, 2.00, 2.70, NULL, 3,    'C003','S003'),
    ('HD004', N'Giao hàng', '2023-01-04 12:30:00', N'321 Trần Hưng Đạo',    12.99, 0,    1.30, 5.00, NULL, 'C004','S004'),
    ('HD005', N'Tại chỗ',   '2023-01-05 18:00:00', N'987 Nam Kỳ Khởi Nghĩa',29.98, 0,    3.00, NULL, 6,    'C005','S005'),
    ('HD006', N'Giao hàng', '2023-01-06 19:15:00', N'654 Điện Biên Phủ',    32.96, 3.00, 3.00, 7.50, NULL, 'C006','S006'),
    ('HD007', N'Tại chỗ',   '2023-01-07 21:00:00', N'852 Võ Văn Tần',       13.98, 0,    1.40, NULL, NULL, 'C007','S007'),
    ('HD008', N'Mang về',   '2023-01-08 18:30:00', N'369 Nguyễn Đình Chiểu',19.99, 1.00, 1.90, NULL, NULL, 'C008','S008'),
    ('HD009', N'Giao hàng', '2023-01-09 22:00:00', N'741 Phan Đăng Lưu',    32.97, 0,    3.30, 7.50, NULL, 'C009','S009'),
    ('HD010', N'Tại chỗ',   '2023-01-10 20:00:00', N'987 Lê Hồng Phong',    16.98, 0,    1.70, NULL, NULL, 'C010','S010');

-- CHI_TIET_HOA_DON (GiaTaiThoiDiemMua = giá thực tế lúc mua)
INSERT INTO CHI_TIET_HOA_DON VALUES
    ('HD001','MA001',1, 8.99),('HD001','MA010',2, 2.99),
    ('HD002','MA003',1, 6.99),
    ('HD003','MA006',1,19.99),('HD003','MA008',1, 3.99),('HD003','MA009',1, 4.99),
    ('HD004','MA002',1,12.99),
    ('HD005','MA007',2,14.99),
    ('HD006','MA004',1,10.99),('HD006','MA005',1, 5.99),('HD006','MA008',2, 3.99),('HD006','MA010',1, 2.99),
    ('HD007','MA001',1, 8.99),('HD007','MA009',1, 4.99),
    ('HD008','MA006',1,19.99),
    ('HD009','MA003',1, 6.99),('HD009','MA007',1,14.99),('HD009','MA010',2, 2.99),
    ('HD010','MA002',1,12.99),('HD010','MA008',1, 3.99);

-- PHUC_VU
INSERT INTO PHUC_VU VALUES
    ('S001','C001'),('S001','C003'),
    ('S002','C002'),
    ('S003','C003'),('S003','C006'),
    ('S004','C004'),
    ('S005','C005'),
    ('S006','C006'),
    ('S007','C007'),
    ('S008','C008'),
    ('S009','C009'),
    ('S010','C010');

-- LAY_HANG_KHO
INSERT INTO LAY_HANG_KHO VALUES
    ('S002',1),('S002',2),('S002',7),
    ('S003',5),('S003',8),
    ('S007',3),('S007',4),('S007',9),
    ('S009',6),('S009',10);

-- ============================================================
-- KIỂM TRA
-- ============================================================
SELECT 'CHI_NHANH'       AS Bang, COUNT(*) AS SoBanGhi FROM CHI_NHANH
UNION ALL SELECT 'NHAN_VIEN',      COUNT(*) FROM NHAN_VIEN
UNION ALL SELECT 'PHONG',          COUNT(*) FROM PHONG
UNION ALL SELECT 'KHO',            COUNT(*) FROM KHO
UNION ALL SELECT 'MON_AN',         COUNT(*) FROM MON_AN
UNION ALL SELECT 'BAN',            COUNT(*) FROM BAN
UNION ALL SELECT 'KHACH_HANG',     COUNT(*) FROM KHACH_HANG
UNION ALL SELECT 'DON_HANG',       COUNT(*) FROM DON_HANG
UNION ALL SELECT 'HOA_DON',        COUNT(*) FROM HOA_DON
UNION ALL SELECT 'CHI_TIET_HOA_DON',COUNT(*) FROM CHI_TIET_HOA_DON
UNION ALL SELECT 'PHUC_VU',        COUNT(*) FROM PHUC_VU
UNION ALL SELECT 'LAY_HANG_KHO',   COUNT(*) FROM LAY_HANG_KHO
UNION ALL SELECT 'KHACH_DAT_MON',  COUNT(*) FROM KHACH_DAT_MON;
