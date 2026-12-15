CREATE DATABASE QuanLyThuVien;
GO
USE QuanLyThuVien;
GO

-- 1. Tài khoản & Tham số
CREATE TABLE TAI_KHOAN (
    ma_tk VARCHAR(20) PRIMARY KEY,
    ten_dang_nhap VARCHAR(50) NOT NULL UNIQUE,
    mat_khau_hash VARCHAR(255) NOT NULL,
    vai_tro NVARCHAR(30) NOT NULL CHECK (vai_tro IN (N'Bạn đọc', N'Thủ thư', N'Quản trị viên')),
    bi_khoa BIT NOT NULL DEFAULT 0,
    ngay_tao DATETIME NOT NULL DEFAULT GETDATE()
);

CREATE TABLE THAM_SO_PHAN_MEM (
    ten_tham_so VARCHAR(50) PRIMARY KEY,
    gia_tri NVARCHAR(100) NOT NULL,
    mo_ta NVARCHAR(255),
    ma_tk_cap_nhat VARCHAR(20) NULL,
    ngay_cap_nhat DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_ThamSo_TaiKhoan FOREIGN KEY (ma_tk_cap_nhat) REFERENCES TAI_KHOAN(ma_tk)
);

-- 2. Bạn đọc, Thủ thư & Thẻ thư viện
CREATE TABLE BAN_DOC (
    ma_ban_doc VARCHAR(20) PRIMARY KEY,
    ma_tk VARCHAR(20) UNIQUE NULL,
    ho_ten NVARCHAR(100) NOT NULL,
    ngay_sinh DATE,
    gioi_tinh NVARCHAR(10),
    dia_chi NVARCHAR(255),
    sdt VARCHAR(15) UNIQUE,
    email VARCHAR(100) UNIQUE,
    CONSTRAINT FK_BanDoc_TaiKhoan FOREIGN KEY (ma_tk) REFERENCES TAI_KHOAN(ma_tk)
);

CREATE TABLE THU_THU (
    ma_thu_thu VARCHAR(20) PRIMARY KEY,
    ma_tk VARCHAR(20) UNIQUE NOT NULL,
    ho_ten NVARCHAR(100) NOT NULL,
    sdt VARCHAR(15),
    email VARCHAR(100),
    CONSTRAINT FK_ThuThu_TaiKhoan FOREIGN KEY (ma_tk) REFERENCES TAI_KHOAN(ma_tk)
);

CREATE TABLE THE_THU_VIEN (
    ma_the VARCHAR(20) PRIMARY KEY,
    ma_ban_doc VARCHAR(20) UNIQUE NOT NULL,
    trang_thai NVARCHAR(30) NOT NULL DEFAULT N'Chờ xác nhận' 
        CHECK (trang_thai IN (N'Chờ xác nhận', N'Đang hoạt động', N'Hết hạn', N'Bị khóa', N'Ngừng sử dụng')),
    CONSTRAINT FK_The_BanDoc FOREIGN KEY (ma_ban_doc) REFERENCES BAN_DOC(ma_ban_doc)
);

CREATE TABLE PHIEU_THU (
    ma_phieu_thu VARCHAR(20) PRIMARY KEY,
    ma_thu_thu VARCHAR(20) NOT NULL,
    loai_thu NVARCHAR(50) NOT NULL CHECK (loai_thu IN (N'Phí thẻ', N'Phạt quá hạn', N'Bồi thường sách', N'Khác')),
    so_tien DECIMAL(12,0) NOT NULL CHECK (so_tien >= 0),
    ngay_thu DATETIME NOT NULL DEFAULT GETDATE(),
    so_bien_nhan VARCHAR(30) UNIQUE,
    CONSTRAINT FK_PhieuThu_ThuThu FOREIGN KEY (ma_thu_thu) REFERENCES THU_THU(ma_thu_thu)
);

CREATE TABLE LICH_SU_CAP_THE (
    ma_cap VARCHAR(20) PRIMARY KEY,
    ma_the VARCHAR(20) NOT NULL,
    ma_thu_thu VARCHAR(20) NOT NULL,
    ma_phieu_thu VARCHAR(20) NULL,
    loai NVARCHAR(30) NOT NULL CHECK (loai IN (N'Cấp mới', N'Gia hạn')),
    ngay_cap DATE NOT NULL,
    ngay_het_han DATE NOT NULL,
    phi_the DECIMAL(12,0) NOT NULL DEFAULT 20000,
    CONSTRAINT FK_LSThe_The FOREIGN KEY (ma_the) REFERENCES THE_THU_VIEN(ma_the),
    CONSTRAINT FK_LSThe_ThuThu FOREIGN KEY (ma_thu_thu) REFERENCES THU_THU(ma_thu_thu),
    CONSTRAINT FK_LSThe_PhieuThu FOREIGN KEY (ma_phieu_thu) REFERENCES PHIEU_THU(ma_phieu_thu)
);

-- 3. Danh mục Sách & Kho
CREATE TABLE THE_LOAI (
    ma_the_loai VARCHAR(20) PRIMARY KEY,
    ten_the_loai NVARCHAR(100) NOT NULL
);

CREATE TABLE NHA_XUAT_BAN (
    ma_nxb VARCHAR(20) PRIMARY KEY,
    ten_nxb NVARCHAR(150) NOT NULL,
    dia_chi NVARCHAR(255)
);

CREATE TABLE TAC_GIA (
    ma_tac_gia VARCHAR(20) PRIMARY KEY,
    ten_tac_gia NVARCHAR(100) NOT NULL
);

CREATE TABLE DAU_SACH (
    ma_dau_sach VARCHAR(20) PRIMARY KEY,
    ten_sach NVARCHAR(200) NOT NULL,
    ma_the_loai VARCHAR(20) NOT NULL,
    ma_nxb VARCHAR(20) NOT NULL,
    nam_xb INT,
    so_trang INT,
    gia_bia DECIMAL(12,0) NOT NULL CHECK (gia_bia >= 0),
    mo_ta NVARCHAR(MAX),
    CONSTRAINT FK_DauSach_TheLoai FOREIGN KEY (ma_the_loai) REFERENCES THE_LOAI(ma_the_loai),
    CONSTRAINT FK_DauSach_NXB FOREIGN KEY (ma_nxb) REFERENCES NHA_XUAT_BAN(ma_nxb)
);

CREATE TABLE DAU_SACH_TAC_GIA (
    ma_dau_sach VARCHAR(20),
    ma_tac_gia VARCHAR(20),
    PRIMARY KEY (ma_dau_sach, ma_tac_gia),
    CONSTRAINT FK_DSTG_DauSach FOREIGN KEY (ma_dau_sach) REFERENCES DAU_SACH(ma_dau_sach),
    CONSTRAINT FK_DSTG_TacGia FOREIGN KEY (ma_tac_gia) REFERENCES TAC_GIA(ma_tac_gia)
);

CREATE TABLE PHIEU_NHAP (
    ma_phieu_nhap VARCHAR(20) PRIMARY KEY,
    ma_thu_thu VARCHAR(20) NOT NULL,
    ngay_nhap DATETIME NOT NULL DEFAULT GETDATE(),
    ghi_chu NVARCHAR(255),
    CONSTRAINT FK_PhieuNhap_ThuThu FOREIGN KEY (ma_thu_thu) REFERENCES THU_THU(ma_thu_thu)
);

CREATE TABLE CHI_TIET_PHIEU_NHAP (
    ma_phieu_nhap VARCHAR(20),
    ma_dau_sach VARCHAR(20),
    so_luong INT NOT NULL CHECK (so_luong > 0),
    gia_bia_nhap DECIMAL(12,0) NOT NULL CHECK (gia_bia_nhap >= 0),
    PRIMARY KEY (ma_phieu_nhap, ma_dau_sach),
    CONSTRAINT FK_CTPN_PhieuNhap FOREIGN KEY (ma_phieu_nhap) REFERENCES PHIEU_NHAP(ma_phieu_nhap),
    CONSTRAINT FK_CTPN_DauSach FOREIGN KEY (ma_dau_sach) REFERENCES DAU_SACH(ma_dau_sach)
);

CREATE TABLE BAN_SAO (
    ma_vach VARCHAR(30) PRIMARY KEY,
    ma_dau_sach VARCHAR(20) NOT NULL,
    ma_phieu_nhap VARCHAR(20) NOT NULL,
    gia_bia_nhap DECIMAL(12,0) NOT NULL,
    tinh_trang NVARCHAR(50) NOT NULL DEFAULT N'Tốt',
    trang_thai NVARCHAR(30) NOT NULL DEFAULT N'Sẵn sàng'
        CHECK (trang_thai IN (N'Sẵn sàng', N'Đang mượn', N'Chỉ đọc tại chỗ', N'Chờ xử lý', N'Hỏng', N'Mất', N'Đã thanh lý')),
    vi_tri_ke NVARCHAR(50),
    CONSTRAINT FK_BanSao_DauSach FOREIGN KEY (ma_dau_sach) REFERENCES DAU_SACH(ma_dau_sach),
    CONSTRAINT FK_BanSao_PhieuNhap FOREIGN KEY (ma_phieu_nhap) REFERENCES PHIEU_NHAP(ma_phieu_nhap)
);

CREATE TABLE LICH_SU_TINH_TRANG (
    ma_ghi_nhan VARCHAR(20) PRIMARY KEY,
    ma_vach VARCHAR(30) NOT NULL,
    ma_thu_thu VARCHAR(20) NOT NULL,
    loai NVARCHAR(50) NOT NULL,
    ghi_chu NVARCHAR(255),
    ngay_ghi DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_LSTT_BanSao FOREIGN KEY (ma_vach) REFERENCES BAN_SAO(ma_vach),
    CONSTRAINT FK_LSTT_ThuThu FOREIGN KEY (ma_thu_thu) REFERENCES THU_THU(ma_thu_thu)
);

-- 4. Mượn, Trả, Gia hạn, Vi phạm & Thông báo
CREATE TABLE PHIEU_MUON (
    ma_phieu VARCHAR(20) PRIMARY KEY,
    ma_the VARCHAR(20) NOT NULL,
    ma_thu_thu VARCHAR(20) NOT NULL,
    ngay_muon DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    han_tra DATE NOT NULL,
    trang_thai NVARCHAR(30) NOT NULL DEFAULT N'Đang mượn' CHECK (trang_thai IN (N'Đang mượn', N'Đã trả đủ', N'Quá hạn')),
    CONSTRAINT FK_PhieuMuon_The FOREIGN KEY (ma_the) REFERENCES THE_THU_VIEN(ma_the),
    CONSTRAINT FK_PhieuMuon_ThuThu FOREIGN KEY (ma_thu_thu) REFERENCES THU_THU(ma_thu_thu)
);

CREATE TABLE CHI_TIET_PHIEU_MUON (
    ma_phieu VARCHAR(20),
    ma_vach VARCHAR(30),
    ngay_tra DATE NULL,
    tinh_trang_tra NVARCHAR(50) NULL,
    PRIMARY KEY (ma_phieu, ma_vach),
    CONSTRAINT FK_CTPM_PhieuMuon FOREIGN KEY (ma_phieu) REFERENCES PHIEU_MUON(ma_phieu),
    CONSTRAINT FK_CTPM_BanSao FOREIGN KEY (ma_vach) REFERENCES BAN_SAO(ma_vach)
);

CREATE TABLE GIA_HAN (
    ma_gia_han VARCHAR(20) PRIMARY KEY,
    ma_phieu VARCHAR(20) NOT NULL,
    ma_tk_thuc_hien VARCHAR(20) NOT NULL,
    lan_thu INT NOT NULL CHECK (lan_thu BETWEEN 1 AND 2),
    han_cu DATE NOT NULL,
    han_moi DATE NOT NULL,
    ngay_gia_han DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_GiaHan_PhieuMuon FOREIGN KEY (ma_phieu) REFERENCES PHIEU_MUON(ma_phieu),
    CONSTRAINT FK_GiaHan_TaiKhoan FOREIGN KEY (ma_tk_thuc_hien) REFERENCES TAI_KHOAN(ma_tk)
);

CREATE TABLE VI_PHAM (
    ma_vi_pham VARCHAR(20) PRIMARY KEY,
    ma_phieu VARCHAR(20) NOT NULL,
    ma_vach VARCHAR(30) NOT NULL,
    ma_thu_thu VARCHAR(20) NOT NULL,
    ma_phieu_thu VARCHAR(20) NULL,
    loai NVARCHAR(50) NOT NULL CHECK (loai IN (N'Trả quá hạn', N'Làm hỏng sách', N'Làm mất sách')),
    so_ngay_tre INT DEFAULT 0,
    so_tien DECIMAL(12,0) NOT NULL CHECK (so_tien >= 0),
    hinh_thuc NVARCHAR(50) NOT NULL CHECK (hinh_thuc IN (N'Nộp phạt tiền', N'Bồi thường tiền', N'Đền sách mới')),
    trang_thai NVARCHAR(30) NOT NULL DEFAULT N'Chưa xử lý' CHECK (trang_thai IN (N'Chưa xử lý', N'Đã thanh toán')),
    ghi_chu NVARCHAR(255),
    ngay_xu_ly DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_ViPham_PhieuMuon FOREIGN KEY (ma_phieu) REFERENCES PHIEU_MUON(ma_phieu),
    CONSTRAINT FK_ViPham_BanSao FOREIGN KEY (ma_vach) REFERENCES BAN_SAO(ma_vach),
    CONSTRAINT FK_ViPham_ThuThu FOREIGN KEY (ma_thu_thu) REFERENCES THU_THU(ma_thu_thu),
    CONSTRAINT FK_ViPham_PhieuThu FOREIGN KEY (ma_phieu_thu) REFERENCES PHIEU_THU(ma_phieu_thu)
);

CREATE TABLE THONG_BAO (
    ma_tb VARCHAR(20) PRIMARY KEY,
    ma_ban_doc VARCHAR(20) NOT NULL,
    ma_phieu VARCHAR(20) NULL,
    loai NVARCHAR(50) NOT NULL,
    noi_dung NVARCHAR(MAX) NOT NULL,
    ngay_gui DATETIME NOT NULL DEFAULT GETDATE(),
    da_doc BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_ThongBao_BanDoc FOREIGN KEY (ma_ban_doc) REFERENCES BAN_DOC(ma_ban_doc),
    CONSTRAINT FK_ThongBao_PhieuMuon FOREIGN KEY (ma_phieu) REFERENCES PHIEU_MUON(ma_phieu)
);
GO