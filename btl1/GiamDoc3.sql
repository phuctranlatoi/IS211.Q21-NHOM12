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

select *
from CGV_CENTRAL.VE_XEM_PHIM
union
select *
from VE_XEM_PHIM_S2

commit

-- Chạy tại: Site 3 | Tài khoản: GiamDoc3
-- Quyền: SELECT mọi bảng chỉ Site 3
--        Kéo VE_XEM_PHIM từ Site 1, Site 2 qua link để so sánh doanh thu các rạp 
SELECT KhuVuc, TenRap,
       COUNT(MaVe)  AS TongVeBan,
       SUM(GiaVe)   AS TongDoanhThu
FROM (
    -- Site 3 local
    SELECT 'Miền Trung (Site 3)' AS KhuVuc,
           r.TenRap, v.MaVe, v.GiaVe
    FROM CGV_CENTRAL.VE_XEM_PHIM v
    JOIN CGV_CENTRAL.SUAT_CHIEU  sc ON v.MaSuatChieu = sc.MaSuatChieu
    JOIN CGV_CENTRAL.PHONG_CHIEU pc ON sc.MaPhong    = pc.MaPhong
    JOIN CGV_CENTRAL.RAP         r  ON pc.MaRap      = r.MaRap
    UNION ALL
    -- Site 1 qua link để so sánh
    SELECT 'Miền Bắc (Site 1)' AS KhuVuc,
           r.TenRap, v.MaVe, v.GiaVe
    FROM VE_XEM_PHIM_S1 v
    JOIN SUAT_CHIEU_S1  sc ON v.MaSuatChieu = sc.MaSuatChieu
    JOIN PHONG_CHIEU_S1 pc ON sc.MaPhong    = pc.MaPhong
    JOIN RAP_S1         r  ON pc.MaRap      = r.MaRap
    UNION ALL
    -- Site 2 qua link để so sánh
    SELECT 'Miền Nam (Site 2)' AS KhuVuc,
           r.TenRap, v.MaVe, v.GiaVe
    FROM VE_XEM_PHIM_S2 v
    JOIN SUAT_CHIEU_S2  sc ON v.MaSuatChieu = sc.MaSuatChieu
    JOIN PHONG_CHIEU_S2 pc ON sc.MaPhong    = pc.MaPhong
    JOIN RAP_S2         r  ON pc.MaRap      = r.MaRap
)
GROUP BY KhuVuc, TenRap
HAVING SUM(GiaVe) > 500000000
ORDER BY TongDoanhThu DESC;