CREATE OR REPLACE SYNONYM VUNG_MIEN_S1 FOR CGV_NORTH.VUNG_MIEN@link_to_north;
CREATE OR REPLACE SYNONYM RAP_S1 FOR CGV_NORTH.RAP@link_to_north;
CREATE OR REPLACE SYNONYM PHONG_CHIEU_S1 FOR CGV_NORTH.PHONG_CHIEU@link_to_north;
CREATE OR REPLACE SYNONYM PHIM_S1 FOR CGV_NORTH.PHIM@link_to_north;
CREATE OR REPLACE SYNONYM NHAN_VIEN_S1 FOR CGV_NORTH.NHAN_VIEN@link_to_north;
CREATE OR REPLACE SYNONYM KHACH_HANG_S1 FOR CGV_NORTH.KHACH_HANG@link_to_north;
CREATE OR REPLACE SYNONYM SUAT_CHIEU_S1 FOR CGV_NORTH.SUAT_CHIEU@link_to_north;
CREATE OR REPLACE SYNONYM VE_XEM_PHIM_S1 FOR CGV_NORTH.VE_XEM_PHIM@link_to_north;

CREATE OR REPLACE SYNONYM VUNG_MIEN_S3 FOR CGV_CENTRAL.VUNG_MIEN@link_to_central;
CREATE OR REPLACE SYNONYM RAP_S3 FOR CGV_CENTRAL.RAP@link_to_central;
CREATE OR REPLACE SYNONYM PHONG_CHIEU_S3 FOR CGV_CENTRAL.PHONG_CHIEU@link_to_central;
CREATE OR REPLACE SYNONYM PHIM_S3 FOR CGV_CENTRAL.PHIM@link_to_central;
CREATE OR REPLACE SYNONYM NHAN_VIEN_S3 FOR CGV_CENTRAL.NHAN_VIEN@link_to_central;
CREATE OR REPLACE SYNONYM KHACH_HANG_S3 FOR CGV_CENTRAL.KHACH_HANG@link_to_central;
CREATE OR REPLACE SYNONYM SUAT_CHIEU_S3 FOR CGV_CENTRAL.SUAT_CHIEU@link_to_central;
CREATE OR REPLACE SYNONYM VE_XEM_PHIM_S3 FOR CGV_CENTRAL.VE_XEM_PHIM@link_to_central;

commit;

Select * from CGV_SOUTH.PHIM;



-- Chạy tại: Site 2 | Tài khoản: GiamDoc2
-- Quyền: SELECT + INSERT/UPDATE/DELETE NHAN_VIEN chỉ Site 2
--        Nhưng cần kéo dữ liệu Site 1, Site 3 để tính mức TB toàn quốc làm chuẩn so sánh
SELECT nv.ChucVu,
       COUNT(nv.MaNV)              AS SoNhanVien_S2,
       ROUND(AVG(nv.Luong), 0)     AS LuongTB_S2,
       luong_tq.LuongTB_ToanQuoc,
       CASE 
           WHEN ROUND(AVG(nv.Luong), 0) >= luong_tq.LuongTB_ToanQuoc 
           THEN 'Trên mức TB toàn quốc'
           ELSE 'Dưới mức TB toàn quốc'
       END AS DanhGia
FROM CGV_SOUTH.NHAN_VIEN nv
JOIN (
    -- Kéo lương từ cả 3 site để tính TB toàn quốc
    SELECT ChucVu, ROUND(AVG(Luong), 0) AS LuongTB_ToanQuoc
    FROM (
        SELECT ChucVu, Luong FROM NHAN_VIEN_S1      -- Site 1 qua link
        UNION ALL
        SELECT ChucVu, Luong FROM CGV_SOUTH.NHAN_VIEN -- Site 2 local
        UNION ALL
        SELECT ChucVu, Luong FROM NHAN_VIEN_S3      -- Site 3 qua link
    )
    GROUP BY ChucVu
) luong_tq ON nv.ChucVu = luong_tq.ChucVu
GROUP BY nv.ChucVu, luong_tq.LuongTB_ToanQuoc
ORDER BY LuongTB_S2 DESC;




