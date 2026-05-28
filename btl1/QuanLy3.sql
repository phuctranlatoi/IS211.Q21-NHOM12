CREATE OR REPLACE SYNONYM VUNG_MIEN_S2 FOR CGV_SOUTH.VUNG_MIEN@link_to_south;
CREATE OR REPLACE SYNONYM RAP_S2 FOR CGV_SOUTH.RAP@link_to_south;
CREATE OR REPLACE SYNONYM PHONG_CHIEU_S2 FOR CGV_SOUTH.PHONG_CHIEU@link_to_south;
CREATE OR REPLACE SYNONYM PHIM_S2 FOR CGV_SOUTH.PHIM@link_to_south;
CREATE OR REPLACE SYNONYM NHAN_VIEN_S2 FOR CGV_SOUTH.NHAN_VIEN@link_to_south;
CREATE OR REPLACE SYNONYM KHACH_HANG_S2 FOR CGV_SOUTH.KHACH_HANG@link_to_south;
CREATE OR REPLACE SYNONYM SUAT_CHIEU_S2 FOR CGV_SOUTH.SUAT_CHIEU@link_to_south;
CREATE OR REPLACE SYNONYM VE_XEM_PHIM_S2 FOR CGV_SOUTH.VE_XEM_PHIM@link_to_south;

CREATE OR REPLACE SYNONYM VUNG_MIEN_S1 FOR CGV_NORTH.VUNG_MIEN@link_to_north;
CREATE OR REPLACE SYNONYM RAP_S1 FOR CGV_NORTH.RAP@link_to_north;
CREATE OR REPLACE SYNONYM PHONG_CHIEU_S1 FOR CGV_NORTH.PHONG_CHIEU@link_to_north;
CREATE OR REPLACE SYNONYM PHIM_S1 FOR CGV_NORTH.PHIM@link_to_north;
CREATE OR REPLACE SYNONYM NHAN_VIEN_S1 FOR CGV_NORTH.NHAN_VIEN@link_to_north;
CREATE OR REPLACE SYNONYM KHACH_HANG_S1 FOR CGV_NORTH.KHACH_HANG@link_to_north;
CREATE OR REPLACE SYNONYM SUAT_CHIEU_S1 FOR CGV_NORTH.SUAT_CHIEU@link_to_north;
CREATE OR REPLACE SYNONYM VE_XEM_PHIM_S1 FOR CGV_NORTH.VE_XEM_PHIM@link_to_north;
-- Chạy tại: Site 3 | Tài khoản: Admin3 (QuanLyRap)
-- Quyền: Full PHONG/SUAT/VE local + SELECT PHONG/SUAT/VE site khác
-- Admin3 muốn biết khung giờ nào hiệu quả nhất để xếp lịch chiếu tối ưu
-- So sánh với Site 1, Site 2 để học hỏi kinh nghiệm từ các chi nhánh khác
SELECT GioChieu,
       SUM(CASE WHEN KhuVuc = 'Miền Trung' THEN SoVe ELSE 0 END) AS Ve_MienTrung,
       SUM(CASE WHEN KhuVuc = 'Miền Bắc'  THEN SoVe ELSE 0 END) AS Ve_MienBac,
       SUM(CASE WHEN KhuVuc = 'Miền Nam'  THEN SoVe ELSE 0 END) AS Ve_MienNam,
       SUM(SoVe) AS TongVe_ToanQuoc
FROM (
    -- Site 3 local
    SELECT sc.GioChieu, COUNT(v.MaVe) AS SoVe, 'Miền Trung' AS KhuVuc
    FROM CGV_CENTRAL.VE_XEM_PHIM v
    JOIN CGV_CENTRAL.SUAT_CHIEU sc ON v.MaSuatChieu = sc.MaSuatChieu
    GROUP BY sc.GioChieu
    UNION ALL
    -- Site 1 qua link
    SELECT sc.GioChieu, COUNT(v.MaVe) AS SoVe, 'Miền Bắc' AS KhuVuc
    FROM VE_XEM_PHIM_S1 v
    JOIN SUAT_CHIEU_S1 sc ON v.MaSuatChieu = sc.MaSuatChieu
    GROUP BY sc.GioChieu
    UNION ALL
    -- Site 2 qua link
    SELECT sc.GioChieu, COUNT(v.MaVe) AS SoVe, 'Miền Nam' AS KhuVuc
    FROM VE_XEM_PHIM_S2 v
    JOIN SUAT_CHIEU_S2 sc ON v.MaSuatChieu = sc.MaSuatChieu
    GROUP BY sc.GioChieu
)
GROUP BY GioChieu
HAVING SUM(SoVe) > 1000          -- Chỉ lấy khung giờ có lượng vé đáng kể
ORDER BY TongVe_ToanQuoc DESC;