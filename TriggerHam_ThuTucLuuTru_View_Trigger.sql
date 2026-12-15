USE QuanLyThuVien;
GO

-- ==========================================================
-- 1. VIEW: Tra cứu đầu sách và số lượng bản sao theo trạng thái
-- ==========================================================
CREATE VIEW VW_ThongTinDauSach AS
SELECT 
    ds.ma_dau_sach,
    ds.ten_sach,
    tl.ten_the_loai,
    nxb.ten_nxb,
    ds.nam_xb,
    ds.gia_bia,
    COUNT(bs.ma_vach) AS tong_ban_sao,
    SUM(CASE WHEN bs.trang_thai = N'Sẵn sàng' THEN 1 ELSE 0 END) AS so_ban_san_sang,
    SUM(CASE WHEN bs.trang_thai = N'Đang mượn' THEN 1 ELSE 0 END) AS so_ban_dang_muon,
    SUM(CASE WHEN bs.trang_thai IN (N'Hỏng', N'Mất', N'Đã thanh lý') THEN 1 ELSE 0 END) AS so_ban_hong_mat
FROM DAU_SACH ds
LEFT JOIN THE_LOAI tl ON ds.ma_the_loai = tl.ma_the_loai
LEFT JOIN NHA_XUAT_BAN nxb ON ds.ma_nxb = nxb.ma_nxb
LEFT JOIN BAN_SAO bs ON ds.ma_dau_sach = bs.ma_dau_sach
GROUP BY ds.ma_dau_sach, ds.ten_sach, tl.ten_the_loai, nxb.ten_nxb, ds.nam_xb, ds.gia_bia;
GO

-- ==========================================================
-- 2. FUNCTION: Tính tiền phạt quá hạn (2.000đ/ngày)
-- ==========================================================
CREATE FUNCTION FN_TinhTienPhatQuaHan (@han_tra DATE, @ngay_tra DATE)
RETURNS DECIMAL(12,0)
AS
BEGIN
    DECLARE @so_ngay_tre INT = DATEDIFF(DAY, @han_tra, @ngay_tra);
    DECLARE @don_gia DECIMAL(12,0);

    SELECT @don_gia = CAST(gia_tri AS DECIMAL(12,0))
    FROM THAM_SO_PHAN_MEM WHERE ten_tham_so = 'PHAT_QUA_HAN';

    IF @don_gia IS NULL SET @don_gia = 2000;
    IF @so_ngay_tre <= 0 RETURN 0;

    RETURN @so_ngay_tre * @don_gia;
END;
GO

-- ==========================================================
-- 3. STORED PROCEDURE: Kiểm tra điều kiện & Lập phiếu mượn
-- ==========================================================
CREATE PROCEDURE SP_LapPhieuMuon
    @ma_phieu VARCHAR(20),
    @ma_the VARCHAR(20),
    @ma_thu_thu VARCHAR(20),
    @ma_vach VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @trang_thai_the NVARCHAR(30);
    DECLARE @ma_ban_doc VARCHAR(20);
    DECLARE @dang_muon INT;
    DECLARE @no_vi_pham DECIMAL(12,0);
    DECLARE @trang_thai_sach NVARCHAR(30);
    DECLARE @so_ngay_muon INT;

    -- 1. Kiểm tra thẻ
    SELECT @trang_thai_the = trang_thai, @ma_ban_doc = ma_ban_doc
    FROM THE_THU_VIEN WHERE ma_the = @ma_the;

    IF @trang_thai_the IS NULL OR @trang_thai_the <> N'Đang hoạt động'
    BEGIN
        RAISERROR(N'Thẻ thư viện không tồn tại hoặc không ở trạng thái hoạt động.', 16, 1);
        RETURN;
    END

    -- 2. Kiểm tra nợ vi phạm chưa xử lý
    SELECT @no_vi_pham = ISNULL(SUM(vp.so_tien), 0)
    FROM VI_PHAM vp
    JOIN PHIEU_MUON pm ON vp.ma_phieu = pm.ma_phieu
    WHERE pm.ma_the = @ma_the AND vp.trang_thai = N'Chưa xử lý';

    IF @no_vi_pham > 0
    BEGIN
        RAISERROR(N'Bạn đọc còn khoản nợ vi phạm chưa thanh toán, bị chặn mượn mới.', 16, 1);
        RETURN;
    END

    -- 3. Kiểm tra giới hạn tối đa 3 cuốn đang mượn
    SELECT @dang_muon = COUNT(*)
    FROM CHI_TIET_PHIEU_MUON ct
    JOIN PHIEU_MUON pm ON ct.ma_phieu = pm.ma_phieu
    WHERE pm.ma_the = @ma_the AND ct.ngay_tra IS NULL;

    IF @dang_muon >= 3
    BEGIN
        RAISERROR(N'Bạn đọc đã mượn tối đa 3 bản sao chưa trả.', 16, 1);
        RETURN;
    END

    -- 4. Kiểm tra trạng thái bản sao
    SELECT @trang_thai_sach = trang_thai FROM BAN_SAO WHERE ma_vach = @ma_vach;
    IF @trang_thai_sach IS NULL OR @trang_thai_sach <> N'Sẵn sàng'
    BEGIN
        RAISERROR(N'Bản sao sách không ở trạng thái Sẵn sàng cho mượn.', 16, 1);
        RETURN;
    END

    -- 5. Tạo phiếu mượn & chi tiết mượn (hạn trả +15 ngày)
    SELECT @so_ngay_muon = CAST(gia_tri AS INT) FROM THAM_SO_PHAN_MEM WHERE ten_tham_so = 'SO_NGAY_MUON';
    IF @so_ngay_muon IS NULL SET @so_ngay_muon = 15;

    BEGIN TRANSACTION;
        IF NOT EXISTS (SELECT 1 FROM PHIEU_MUON WHERE ma_phieu = @ma_phieu)
        BEGIN
            INSERT INTO PHIEU_MUON (ma_phieu, ma_the, ma_thu_thu, ngay_muon, han_tra, trang_thai)
            VALUES (@ma_phieu, @ma_the, @ma_thu_thu, CAST(GETDATE() AS DATE), DATEADD(DAY, @so_ngay_muon, CAST(GETDATE() AS DATE)), N'Đang mượn');
        END

        INSERT INTO CHI_TIET_PHIEU_MUON (ma_phieu, ma_vach)
        VALUES (@ma_phieu, @ma_vach);
    COMMIT TRANSACTION;
END;
GO

-- ==========================================================
-- 4. TRIGGER: Tự động cập nhật trạng thái bản sao khi mượn/trả
-- ==========================================================
CREATE TRIGGER TRG_CapNhatTrangThaiBanSao
ON CHI_TIET_PHIEU_MUON
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Khi thêm chi tiết mượn -> chuyển bản sao sang 'Đang mượn'
    IF EXISTS (SELECT 1 FROM inserted WHERE ngay_tra IS NULL)
    BEGIN
        UPDATE BAN_SAO
        SET trang_thai = N'Đang mượn'
        WHERE ma_vach IN (SELECT ma_vach FROM inserted WHERE ngay_tra IS NULL);
    END

    -- Khi cập nhật ngay_tra -> nếu trả bình thường thì chuyển về 'Sẵn sàng'
    IF UPDATE(ngay_tra)
    BEGIN
        UPDATE bs
        SET bs.trang_thai = CASE 
            WHEN i.tinh_trang_tra IN (N'Hỏng', N'Mất') THEN i.tinh_trang_tra
            ELSE N'Sẵn sàng'
        END
        FROM BAN_SAO bs
        JOIN inserted i ON bs.ma_vach = i.ma_vach
        WHERE i.ngay_tra IS NOT NULL;

        -- Đóng phiếu mượn nếu tất cả bản sao trong phiếu đã được trả
        UPDATE pm
        SET pm.trang_thai = N'Đã trả đủ'
        FROM PHIEU_MUON pm
        WHERE pm.ma_phieu IN (SELECT DISTINCT ma_phieu FROM inserted)
          AND NOT EXISTS (
              SELECT 1 FROM CHI_TIET_PHIEU_MUON ct
              WHERE ct.ma_phieu = pm.ma_phieu AND ct.ngay_tra IS NULL
          );
    END
END;
GO