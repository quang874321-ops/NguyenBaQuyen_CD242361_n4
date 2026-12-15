USE QuanLyThuVien;
GO

-- 1. Tài khoản & Tham số
INSERT INTO TAI_KHOAN (ma_tk, ten_dang_nhap, mat_khau_hash, vai_tro) VALUES
('TK01', 'admin', 'hash_admin_123', N'Quản trị viên'),
('TK02', 'thuthu_ninh', 'hash_tt_123', N'Thủ thư'),
('TK03', 'bd_quyen', 'hash_bd_01', N'Bạn đọc'),
('TK04', 'bd_huy', 'hash_bd_02', N'Bạn đọc'),
('TK05', 'bd_chucninh', 'hash_bd_03', N'Bạn đọc');

INSERT INTO THAM_SO_PHAN_MEM (ten_tham_so, gia_tri, mo_ta, ma_tk_cap_nhat) VALUES
('SO_NGAY_MUON', '15', N'Số ngày mượn mặc định', 'TK01'),
('SO_SACH_TOI_DA', '3', N'Số bản sao tối đa được giữ cùng lúc', 'TK01'),
('SO_LAN_GIA_HAN', '2', N'Số lần gia hạn tối đa', 'TK01'),
('NGAY_GIA_HAN', '7', N'Số ngày cộng thêm mỗi lần gia hạn', 'TK01'),
('PHAT_QUA_HAN', '2000', N'Tiền phạt quá hạn mỗi ngày (VNĐ)', 'TK01'),
('LE_PHI_THE', '20000', N'Lệ phí cấp/gia hạn thẻ 1 năm (VNĐ)', 'TK01');

-- 2. Thủ thư & Bạn đọc
INSERT INTO THU_THU (ma_thu_thu, ma_tk, ho_ten, sdt, email) VALUES
('TT01', 'TK02', N'Nguyễn Duy Ninh', '0901112221', 'ninh.tt@hactech.edu.vn');

INSERT INTO BAN_DOC (ma_ban_doc, ma_tk, ho_ten, ngay_sinh, gioi_tinh, dia_chi, sdt, email) VALUES
('BD01', 'TK03', N'Nguyễn Bá Quyền', '2005-04-12', N'Nam', N'Hai Bà Trưng, Hà Nội', '0912345671', 'quyen.bd@gmail.com'),
('BD02', 'TK04', N'Vũ Quốc Huy', '2005-08-20', N'Nam', N'Hoàng Mai, Hà Nội', '0912345672', 'huy.bd@gmail.com'),
('BD03', 'TK05', N'Nguyễn Chúc Ninh', '2005-11-05', N'Nữ', N'Đống Đa, Hà Nội', '0912345673', 'chucninh.bd@gmail.com');

-- 3. Thẻ thư viện, Phiếu thu & Lịch sử cấp thẻ
INSERT INTO THE_THU_VIEN (ma_the, ma_ban_doc, trang_thai) VALUES
('TV01', 'BD01', N'Đang hoạt động'),
('TV02', 'BD02', N'Đang hoạt động'),
('TV03', 'BD03', N'Bị khóa');

INSERT INTO PHIEU_THU (ma_phieu_thu, ma_thu_thu, loai_thu, so_tien, ngay_thu, so_bien_nhan) VALUES
('PT01', 'TT01', N'Phí thẻ', 20000, '2026-09-01', 'BN2026001'),
('PT02', 'TT01', N'Phí thẻ', 20000, '2026-09-02', 'BN2026002'),
('PT03', 'TT01', N'Phí thẻ', 20000, '2026-09-03', 'BN2026003');

INSERT INTO LICH_SU_CAP_THE (ma_cap, ma_the, ma_thu_thu, ma_phieu_thu, loai, ngay_cap, ngay_het_han, phi_the) VALUES
('LSC01', 'TV01', 'TT01', 'PT01', N'Cấp mới', '2026-09-01', '2027-09-01', 20000),
('LSC02', 'TV02', 'TT01', 'PT02', N'Cấp mới', '2026-09-02', '2027-09-02', 20000),
('LSC03', 'TV03', 'TT01', 'PT03', N'Cấp mới', '2026-09-03', '2027-09-03', 20000);

-- 4. Thể loại, NXB, Tác giả, Đầu sách
INSERT INTO THE_LOAI VALUES
('TL01', N'Công nghệ thông tin'),
('TL02', N'Cơ sở dữ liệu'),
('TL03', N'Kỹ năng mềm');

INSERT INTO NHA_XUAT_BAN VALUES
('NXB01', N'NXB Bách Khoa Hà Nội', N'Số 1 Đại Cồ Việt, Hà Nội'),
('NXB02', N'NXB Thông tin và Truyền thông', N'18 Nguyễn Du, Hà Nội');

INSERT INTO TAC_GIA VALUES
('TG01', N'Phạm Hồng Cảnh'),
('TG02', N'Nguyễn Văn An'),
('TG03', N'Lê Minh Hoàng');

INSERT INTO DAU_SACH VALUES
('DS01', N'Phân tích và Thiết kế Hệ thống Thông tin', 'TL01', 'NXB01', 2025, 320, 85000, N'Giáo trình chuyên ngành CNTT'),
('DS02', N'Hệ quản trị Cơ sở dữ liệu SQL Server', 'TL02', 'NXB02', 2024, 280, 95000, N'Thực hành thiết kế và truy vấn CSDL'),
('DS03', N'Giải thuật và Lập trình', 'TL01', 'NXB01', 2023, 410, 110000, N'Tài liệu tham khảo nâng cao');

INSERT INTO DAU_SACH_TAC_GIA VALUES
('DS01', 'TG01'), ('DS02', 'TG02'), ('DS03', 'TG03');

-- 5. Nhập kho & Bản sao
INSERT INTO PHIEU_NHAP VALUES
('PN01', 'TT01', '2026-08-20', N'Nhập bổ sung đầu năm học');

INSERT INTO CHI_TIET_PHIEU_NHAP VALUES
('PN01', 'DS01', 3, 85000),
('PN01', 'DS02', 2, 95000),
('PN01', 'DS03', 2, 110000);

INSERT INTO BAN_SAO (ma_vach, ma_dau_sach, ma_phieu_nhap, gia_bia_nhap, tinh_trang, trang_thai, vi_tri_ke) VALUES
('MV001', 'DS01', 'PN01', 85000, N'Tốt', N'Đang mượn', N'Kệ A1'),
('MV002', 'DS01', 'PN01', 85000, N'Tốt', N'Sẵn sàng', N'Kệ A1'),
('MV003', 'DS01', 'PN01', 85000, N'Tốt', N'Sẵn sàng', N'Kệ A1'),
('MV004', 'DS02', 'PN01', 95000, N'Tốt', N'Đang mượn', N'Kệ A2'),
('MV005', 'DS02', 'PN01', 95000, N'Tốt', N'Sẵn sàng', N'Kệ A2'),
('MV006', 'DS03', 'PN01', 110000, N'Tốt', N'Chỉ đọc tại chỗ', N'Kệ B1'),
('MV007', 'DS03', 'PN01', 110000, N'Hỏng gáy', N'Hỏng', N'Kho xử lý');

INSERT INTO LICH_SU_TINH_TRANG VALUES
('LSTT01', 'MV007', 'TT01', N'Ghi nhận hư hỏng', N'Bong gáy sách khi kiểm kê', '2026-10-05');

-- 6. Mượn, Trả, Gia hạn, Vi phạm & Thông báo
INSERT INTO PHIEU_MUON (ma_phieu, ma_the, ma_thu_thu, ngay_muon, han_tra, trang_thai) VALUES
('PM01', 'TV01', 'TT01', '2026-12-05', '2026-12-20', N'Đang mượn'),
('PM02', 'TV02', 'TT01', '2026-11-10', '2026-11-25', N'Quá hạn');

INSERT INTO CHI_TIET_PHIEU_MUON (ma_phieu, ma_vach, ngay_tra, tinh_trang_tra) VALUES
('PM01', 'MV001', NULL, NULL),
('PM02', 'MV004', NULL, NULL);

INSERT INTO GIA_HAN (ma_gia_han, ma_phieu, ma_tk_thuc_hien, lan_thu, han_cu, han_moi, ngay_gia_han) VALUES
('GH01', 'PM01', 'TK03', 1, '2026-12-20', '2026-12-27', '2026-12-14');

UPDATE PHIEU_MUON SET han_tra = '2026-12-27' WHERE ma_phieu = 'PM01';

INSERT INTO VI_PHAM (ma_vi_pham, ma_phieu, ma_vach, ma_thu_thu, ma_phieu_thu, loai, so_ngay_tre, so_tien, hinh_thuc, trang_thai, ghi_chu) VALUES
('VP01', 'PM02', 'MV004', 'TT01', NULL, N'Trả quá hạn', 20, 40000, N'Nộp phạt tiền', N'Chưa xử lý', N'Quá hạn tính đến 15/12/2026');

INSERT INTO THONG_BAO (ma_tb, ma_ban_doc, ma_phieu, loai, noi_dung) VALUES
('TB01', 'BD02', 'PM02', N'Nhắc quá hạn', N'Bạn đọc Vũ Quốc Huy có sách MV004 quá hạn trả từ ngày 25/11/2026.');
GO