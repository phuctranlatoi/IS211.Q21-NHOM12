CREATE USER CGV_NORTH IDENTIFIED BY 123;
CREATE USER GiamDoc1  IDENTIFIED BY 123;
CREATE USER Admin_CGV1    IDENTIFIED BY 123;
CREATE USER Staff_CGV1    IDENTIFIED BY 123;

GRANT CONNECT, RESOURCE, DBA TO CGV_NORTH;
GRANT CONNECT, RESOURCE,CREATE SESSION, CREATE VIEW, CREATE DATABASE LINK, CREATE SYNONYM TO GiamDoc1, Admin1, Staff1;

ALTER SESSION SET CURRENT_SCHEMA = CGV_NORTH;

CREATE TABLE VUNG_MIEN (
    MaVung      NUMBER PRIMARY KEY, 
    TenVung     NVARCHAR2(50) NOT NULL
);

CREATE TABLE RAP (
    MaRap       NUMBER PRIMARY KEY, 
    TenRap      NVARCHAR2(100) NOT NULL, 
    DiaChi      NVARCHAR2(200), 
    MaVung      NUMBER, 
    CONSTRAINT  FK_RAP_VUNGMIEN_S1 FOREIGN KEY (MaVung) REFERENCES VUNG_MIEN(MaVung)
);

CREATE TABLE PHONG_CHIEU (
    MaPhong     NUMBER PRIMARY KEY,
    TenPhong    NVARCHAR2(50),
    LoaiPhong   NVARCHAR2(50), 
    MaRap       NUMBER,
    CONSTRAINT  FK_PHONG_RAP_S1 FOREIGN KEY (MaRap) REFERENCES RAP(MaRap)
);

CREATE TABLE PHIM (
    MaPhim      NUMBER PRIMARY KEY, 
    TenPhim     NVARCHAR2(200) NOT NULL, 
    DaoDien     NVARCHAR2(100), 
    NamSX       NUMBER, 
    ThoiLuong   NUMBER
);

CREATE TABLE NHAN_VIEN (
    MaNV        NUMBER PRIMARY KEY, 
    HoTen       NVARCHAR2(100) NOT NULL,
    GioiTinh    NVARCHAR2(10),
    NamSinh     NUMBER(4),
    MaRap       NUMBER, 
    ChucVu      NVARCHAR2(50),
    Luong       NUMBER(15),
    CONSTRAINT  FK_NV_RAP_S1 FOREIGN KEY (MaRap) REFERENCES RAP(MaRap)
);

CREATE TABLE KHACH_HANG (
    MaKH        NUMBER PRIMARY KEY, 
    HoTen       NVARCHAR2(100), 
    Email       NVARCHAR2(100), 
    DienThoai   NVARCHAR2(20)
);

CREATE TABLE SUAT_CHIEU (
    MaSuatChieu NUMBER PRIMARY KEY, 
    MaPhim      NUMBER, 
    MaPhong     NUMBER, 
    NgayChieu   DATE, 
    GioChieu    VARCHAR2(10),
    CONSTRAINT  FK_SC_PHIM_S1 FOREIGN KEY (MaPhim) REFERENCES PHIM(MaPhim),
    CONSTRAINT  FK_SC_PHONG_S1 FOREIGN KEY (MaPhong) REFERENCES PHONG_CHIEU(MaPhong)
);

CREATE TABLE VE_XEM_PHIM (
    MaVe        NUMBER PRIMARY KEY,
    MaSuatChieu NUMBER,
    MaKH        NUMBER,
    MaNV        NUMBER,
    NgayBan     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    SoGhe       VARCHAR2(10),
    GiaVe       NUMBER(10),
    CONSTRAINT  FK_VE_SC_S1 FOREIGN KEY (MaSuatChieu) REFERENCES SUAT_CHIEU(MaSuatChieu),
    CONSTRAINT  FK_VE_KH_S1 FOREIGN KEY (MaKH) REFERENCES KHACH_HANG(MaKH),
    CONSTRAINT  FK_VE_NV_S1 FOREIGN KEY (MaNV) REFERENCES NHAN_VIEN(MaNV)
);

SET SERVEROUTPUT ON;
DECLARE
    TYPE t_list IS TABLE OF NVARCHAR2(200);
    v_rap       t_list := t_list('CGV Vincom Bà Triệu', 'CGV Aeon Long Biên', 'CGV Royal City', 'CGV Lotte Center', 'CGV Hồ Gươm Plaza');
    v_phim      t_list := t_list('Mai', 'Lật Mặt 7', 'Đào Phở và Piano', 'Bố Già', 'Nhà Bà Nữ');
    v_ho        t_list := t_list('Nguyễn', 'Trần', 'Lê', 'Phạm', 'Hoàng', 'Phan', 'Vũ', 'Đặng');
    v_dem       t_list := t_list('Văn', 'Thị', 'Minh', 'Anh', 'Đình', 'Thanh', 'Hữu', 'Ngọc');
    v_ten       t_list := t_list('Hùng', 'Lan', 'Dũng', 'Mai', 'Tùng', 'Cường', 'Trang', 'Tuấn');
    v_chucvu    t_list := t_list('Quản lý', 'Trưởng ca', 'NV Bán vé', 'NV Kỹ thuật', 'NV Hậu cần');
    v_gio       t_list := t_list('09:00', '12:30', '15:00', '18:15', '20:45', '23:30');
    
    v_room_count NUMBER := 0;
BEGIN
    INSERT INTO VUNG_MIEN VALUES (1, 'Miền Bắc');
    
    FOR i IN 1..v_rap.COUNT LOOP 
        INSERT INTO RAP VALUES (i, v_rap(i), 'Hà Nội', 1);
        FOR j IN 1..8 LOOP
            v_room_count := v_room_count + 1;
            INSERT INTO PHONG_CHIEU VALUES (v_room_count, 'Phòng '||j, 'Standard', i);
        END LOOP;
    END LOOP;
    
    FOR i IN 1..v_phim.COUNT LOOP 
        INSERT INTO PHIM VALUES (i, v_phim(i), 'Đạo diễn '||i, 2024, 120); 
    END LOOP;
    
    FOR i IN 1..1000 LOOP 
        INSERT INTO KHACH_HANG VALUES (i, v_ho(TRUNC(DBMS_RANDOM.VALUE(1,9)))||' '||v_dem(TRUNC(DBMS_RANDOM.VALUE(1,9)))||' '||v_ten(TRUNC(DBMS_RANDOM.VALUE(1,9))), 'kh'||i||'@cgv.vn', '091'||i); 
    END LOOP;
    
    FOR i IN 1..500 LOOP 
        INSERT INTO NHAN_VIEN VALUES (
            i, v_ho(TRUNC(DBMS_RANDOM.VALUE(1,9)))||' '||v_dem(TRUNC(DBMS_RANDOM.VALUE(1,9)))||' '||v_ten(TRUNC(DBMS_RANDOM.VALUE(1,9))),
            CASE WHEN MOD(i, 2) = 0 THEN 'Nam' ELSE 'Nữ' END, TRUNC(DBMS_RANDOM.VALUE(1990, 2006)),
            TRUNC(DBMS_RANDOM.VALUE(1,6)), v_chucvu(TRUNC(DBMS_RANDOM.VALUE(1,6))), TRUNC(DBMS_RANDOM.VALUE(8, 25))*1000000
        ); 
    END LOOP;
    
    FOR i IN 1..2000 LOOP 
        INSERT INTO SUAT_CHIEU VALUES (
            i, TRUNC(DBMS_RANDOM.VALUE(1,6)), TRUNC(DBMS_RANDOM.VALUE(1, v_room_count + 1)), 
            SYSDATE + TRUNC(DBMS_RANDOM.VALUE(-7, 7)), v_gio(TRUNC(DBMS_RANDOM.VALUE(1, 7)))
        ); 
    END LOOP;

    FOR i IN 1..350000 LOOP
        INSERT INTO VE_XEM_PHIM (MaVe, MaSuatChieu, MaKH, MaNV, NgayBan, SoGhe, GiaVe)
        VALUES (i, TRUNC(DBMS_RANDOM.VALUE(1,2001)), TRUNC(DBMS_RANDOM.VALUE(1,1001)), TRUNC(DBMS_RANDOM.VALUE(1,501)), SYSDATE - DBMS_RANDOM.VALUE(0,30), 'A'||MOD(i,15), 110000);
        IF MOD(i, 10000) = 0 THEN COMMIT; END IF;
    END LOOP;
    COMMIT;
END;
/

-- 4. PHÂN QUYỀN
GRANT SELECT, INSERT, UPDATE, DELETE ON NHAN_VIEN TO GiamDoc1;
GRANT SELECT ON VE_XEM_PHIM TO GiamDoc1;
GRANT SELECT ON SUAT_CHIEU TO GiamDoc1;
GRANT SELECT ON VUNG_MIEN TO GiamDoc1;
GRANT SELECT ON PHIM TO GiamDoc1;
GRANT SELECT, INSERT, UPDATE, DELETE ON PHIM TO Admin1;
GRANT SELECT, INSERT, UPDATE, DELETE ON VE_XEM_PHIM TO Staff1;

SELECT * 
FROM PHIM
WHERE NAMSX = 2024;

SELECT MAKH, SUM(GIAVE) 
FROM VE_XEM_PHIM
GROUP BY MAKH
ORDER BY SUM(GIAVE) DESC
FETCH FIRST 3 ROWS ONLY;

SELECT * 
FROM VUNG_MIEN

CREATE PUBLIC DATABASE LINK link_to_north
CONNECT TO CGV_NORTH IDENTIFIED BY "123"
USING '(DESCRIPTION=
    (ADDRESS=(PROTOCOL=TCP)(HOST=100.104.52.125)(PORT=1521))
    (CONNECT_DATA=(SERVICE_NAME=orcl))
)';
CREATE PUBLIC DATABASE LINK link_to_south
CONNECT TO CGV_SOUTH IDENTIFIED BY "123"
USING '(DESCRIPTION=
    (ADDRESS=(PROTOCOL=TCP)(HOST=100.124.58.87)(PORT=1521))
    (CONNECT_DATA=(SERVICE_NAME=free))
)';

SELECT *
FROM PHIM@link_to_south;

CREATE PUBLIC DATABASE LINK link_to_central
CONNECT TO CGV_CENTRAL IDENTIFIED BY "123"
USING '(DESCRIPTION=
    (ADDRESS=(PROTOCOL=TCP)(HOST=100.71.117.119)(PORT=1521))
    (CONNECT_DATA=(SERVICE_NAME=orcl))
)';

select *
from phim
minus 
select *
from CGV_CENTRAL.Phim@link_to_central
where TenPhim like '%Mai%'

--Function tính tổng doanh thu của một phim trên toàn quốc trong khoảng thời gian nhất định
CREATE OR REPLACE FUNCTION get_total_revenue_by_movie(
  p_movie_name NVARCHAR2,
  p_start_date DATE,
  p_end_date   DATE
)
RETURN VARCHAR2
IS
  v_branch1_rev NUMBER := 0;
  v_branch2_rev NUMBER := 0;
  v_branch3_rev NUMBER := 0;
  v_total_rev   NUMBER := 0;
  v_formatted   VARCHAR2(100);
BEGIN
    -- 1. Tính doanh thu tại Chi nhánh 1 
    BEGIN
        SELECT NVL(SUM(ve.GIAVE), 0)
        INTO   v_branch1_rev
        FROM   CGV_NORTH.VE_XEM_PHIM ve
               JOIN CGV_NORTH.SUAT_CHIEU sc
                 ON ve.MASUATCHIEU = sc.MASUATCHIEU
               JOIN CGV_NORTH.PHIM p
                 ON sc.MAPHIM = p.MAPHIM
        WHERE  p.TENPHIM = p_movie_name
               AND ve.NGAYBAN BETWEEN p_start_date AND p_end_date;
    EXCEPTION
        WHEN OTHERS THEN
          v_branch1_rev := 0;
    END;

    -- 2. Tính doanh thu tại Chi nhánh 2 (Remote - Miền Nam)
    BEGIN
        SELECT NVL(SUM(ve2.GIAVE), 0)
        INTO   v_branch2_rev
        FROM   VE_XEM_PHIM@link_to_south ve2
               JOIN SUAT_CHIEU@link_to_south sc2
                 ON ve2.MASUATCHIEU = sc2.MASUATCHIEU
               JOIN PHIM@link_to_south p2
                 ON sc2.MAPHIM = p2.MAPHIM
        WHERE  p2.TENPHIM = p_movie_name
               AND ve2.NGAYBAN BETWEEN p_start_date AND p_end_date;
    EXCEPTION
        WHEN OTHERS THEN
          v_branch2_rev := 0;
    END;

    -- 3. Tính doanh thu tại Chi nhánh 3 (Remote - Miền Trung)
    BEGIN
        SELECT NVL(SUM(ve3.GIAVE), 0)
        INTO   v_branch3_rev
        FROM   VE_XEM_PHIM@link_to_central ve3
               JOIN SUAT_CHIEU@link_to_central sc3
                 ON ve3.MASUATCHIEU = sc3.MASUATCHIEU
               JOIN PHIM@link_to_central p3
                 ON sc3.MAPHIM = p3.MAPHIM
        WHERE  p3.TENPHIM = p_movie_name
               AND ve3.NGAYBAN BETWEEN p_start_date AND p_end_date;
    EXCEPTION
        WHEN OTHERS THEN
          v_branch3_rev := 0;
    END;

    v_total_rev := v_branch1_rev + v_branch2_rev + v_branch3_rev;

    v_formatted := TO_CHAR(v_total_rev, '999,999,999,999')
                   || ' VNĐ';

    RETURN v_formatted;
END;

/ 

-- Test function get_total_revenue_by_movie                
set serveroutput on
DECLARE
    v_name   NVARCHAR2(100) := 'Lật Mặt 7';
    v_start  DATE := TO_DATE('01-04-2026', 'DD-MM-YYYY');
    v_end    DATE := TO_DATE('01-05-2026', 'DD-MM-YYYY');
    v_result VARCHAR2(100);
BEGIN
    v_result := get_total_revenue_by_movie(v_name, v_start, v_end);

    DBMS_OUTPUT.PUT_LINE('Tổng doanh thu phim '''|| v_name|| ''' toàn quốc: '|| v_result);
END;
/ 


--Procedure điều chuyển nhân viên giữa các chi nhánh
CREATE OR REPLACE PROCEDURE DIEU_CHUYEN_NHAN_VIEN (
  p_manv        NUMBER,
  p_from_branch VARCHAR2,
  p_to_branch   VARCHAR2
)
AS
  v_sql     VARCHAR2(2000);
  v_link_to VARCHAR2(50);
  v_exists  NUMBER := 0;
  v_nv_data NHAN_VIEN%ROWTYPE;
BEGIN -- Xác định DB Link đích
    v_link_to := CASE p_to_branch
                   WHEN '1' THEN ''
                   WHEN '2' THEN '@link_to_south'
                   ELSE '@link_to_central'
                 END;

    -- Bước 1: Lấy thông tin nhân viên tại chi nhánh nguồn
    SELECT *
    INTO   v_nv_data
    FROM   NHAN_VIEN
    WHERE  MANV = p_manv;

    -- Bước 2: Thêm nhân viên vào chi nhánh đích
    v_sql := 'INSERT INTO NHAN_VIEN'
             || v_link_to
             || ' VALUES (:1, :2, :3, :4, :5, :6, :7)';

    EXECUTE IMMEDIATE v_sql
    USING v_nv_data.MANV, v_nv_data.HOTEN, v_nv_data.GIOITINH,
    v_nv_data.NAMSINH,
    v_nv_data.MARAP, v_nv_data.CHUCVU, v_nv_data.LUONG;

    -- Bước 3: Xóa nhân viên tại chi nhánh nguồn
    DELETE FROM NHAN_VIEN
    WHERE  MANV = p_manv;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('Đã điều chuyển nhân viên '
                         || v_nv_data.HOTEN
                         || ' sang Chi nhánh '
                         || p_to_branch);
EXCEPTION
  WHEN OTHERS THEN
             ROLLBACK;

             DBMS_OUTPUT.PUT_LINE('Lỗi điều chuyển: '
                                  || SQLERRM);
END;

/ 

--tìm thông tin nhân viên trước và sau khi điều chuyển
select MANV, Hoten, MaVung
from Nhan_Vien nv join rap r on nv.Marap=r.marap
where MaNV = 13805

select MANV, Hoten, MaVung
from CGV_SOUTH.Nhan_Vien@link_to_south nv join CGV_SOUTH.Rap@link_to_south r on nv.Marap=r.Marap 
where MaNV = 13805
--thực hiện điều chuyển nhân viên
BEGIN
    DIEU_CHUYEN_NHAN_VIEN(13805, '1', '2');
END;
/ 

--Trigger kiểm tra bán vé trên hệ thống phân tán
CREATE OR REPLACE TRIGGER KiemTra_BanVe_PhanTan
BEFORE INSERT OR UPDATE ON CGV_NORTH.VE_XEM_PHIM
FOR EACH ROW
DECLARE
    -- Biến kiểm tra ĐK1: Nhân viên đúng rạp
    v_marap_phong    NUMBER;
    v_marap_nhanvien NUMBER;
    -- Biến kiểm tra ĐK2: Trùng ghế trên 3 site
    v_trung_north    NUMBER := 0;
    v_trung_south    NUMBER := 0;
    v_trung_central  NUMBER := 0;
    v_tong_trung     NUMBER := 0;
    -- Biến kiểm tra ĐK3: Giá vé
    v_giave          NUMBER;
    -- Database links
    DBLINK_SOUTH CONSTANT VARCHAR2(50) := '@link_to_south';
    DBLINK_CENTRAL CONSTANT VARCHAR2(50) := '@link_to_central';
    v_sql            VARCHAR2(1000);
BEGIN
    -- ĐIỀU KIỆN 1: Nhân viên phải thuộc đúng rạp của suất chiếu
    -- Lấy MaRap từ suất chiếu → phòng chiếu 
    BEGIN
        SELECT pc.MaRap
        INTO   v_marap_phong
        FROM   CGV_NORTH.SUAT_CHIEU sc
               JOIN CGV_NORTH.PHONG_CHIEU pc
                 ON sc.MaPhong = pc.MaPhong
        WHERE  sc.MaSuatChieu = :NEW.MaSuatChieu;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
          RAISE_APPLICATION_ERROR(-20001, 'Suất chiếu MaSuatChieu='
                                          || :NEW.MaSuatChieu
                                          ||
          ' không tồn tại trong hệ thống CGV_NORTH.');
    END;

    -- Lấy MaRap của nhân viên bán vé (local)
    BEGIN
        SELECT MaRap
        INTO   v_marap_nhanvien
        FROM   CGV_NORTH.NHAN_VIEN
        WHERE  MaNV = :NEW.MaNV;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
          RAISE_APPLICATION_ERROR(-20002, 'Nhân viên MaNV='
                                          || :NEW.MaNV
                                          ||
          ' không tồn tại trong hệ thống CGV_NORTH.');
    END;

    -- Kiểm tra nhân viên có đúng rạp không
    IF v_marap_nhanvien <> v_marap_phong THEN
      RAISE_APPLICATION_ERROR(-20003,
      'Vi phạm ràng buộc [ĐK1]: Nhân viên MaNV='
      || :NEW.MaNV
      || ' thuộc Rạp='
      || v_marap_nhanvien
      || ' nhưng suất chiếu MaSuatChieu='
      || :NEW.MaSuatChieu
      || ' thuộc Rạp='
      || v_marap_phong
      ||
'. Nhân viên phải thuộc đúng rạp phụ trách suất chiếu đó.')
;
END IF;

DBMS_OUTPUT.PUT_LINE('[ĐK1 OK] NV='
                   || :NEW.MaNV
                   || ' đúng Rạp='
                   || v_marap_nhanvien);

-- ĐIỀU KIỆN 2: Không bán trùng ghế trên cả 3 site
-- Kiểm tra tại CGV_NORTH (local)
SELECT COUNT(*)
INTO   v_trung_north
FROM   CGV_NORTH.VE_XEM_PHIM
WHERE  MaSuatChieu = :NEW.MaSuatChieu
     AND SoGhe = :NEW.SoGhe
     AND MaVe <> NVL(:NEW.MaVe, -1);

-- Kiểm tra tại CGV_SOUTH (remote)
BEGIN
  v_sql := 'SELECT COUNT(*) FROM CGV_SOUTH.VE_XEM_PHIM'
           || DBLINK_SOUTH
           || ' WHERE MaSuatChieu = :1 AND SoGhe = :2';

  EXECUTE IMMEDIATE v_sql INTO v_trung_south
  USING :NEW.MaSuatChieu, :NEW.SoGhe;
EXCEPTION
  WHEN OTHERS THEN
DBMS_OUTPUT.PUT_LINE('[CẢNH BÁO] Không kết nối được CGV_SOUTH: '
                   || SQLERRM);

v_trung_south := 0;
END;

-- Kiểm tra tại CGV_CENTRAL (remote)
BEGIN
  v_sql := 'SELECT COUNT(*) FROM CGV_CENTRAL.VE_XEM_PHIM'
           || DBLINK_CENTRAL
           || ' WHERE MaSuatChieu = :1 AND SoGhe = :2';

  EXECUTE IMMEDIATE v_sql INTO v_trung_central
  USING :NEW.MaSuatChieu, :NEW.SoGhe;
EXCEPTION
  WHEN OTHERS THEN
DBMS_OUTPUT.PUT_LINE('[CẢNH BÁO] Không kết nối được CGV_CENTRAL: '
                   || SQLERRM);

v_trung_central := 0;
END;

v_tong_trung := v_trung_north + v_trung_south
              + v_trung_central;

IF v_tong_trung > 0 THEN
RAISE_APPLICATION_ERROR(-20004, 'Vi phạm ràng buộc [ĐK2]: Ghế '
                                || :NEW.SoGhe
                                || ' trong suất chiếu MaSuatChieu='
                                || :NEW.MaSuatChieu
                                ||
' đã được bán trên hệ thống phân tán.'
                                || ' (North='
                                || v_trung_north
                                || ', South='
                                || v_trung_south
                                || ', Central='
                                || v_trung_central
                                || ')'
                                ||
' Không thể bán trùng ghế trên toàn quốc.');
END IF;

DBMS_OUTPUT.PUT_LINE('[ĐK2 OK] Ghế='
                   || :NEW.SoGhe
                   || ' chưa bán ở bất kỳ site nào'
                   || ' (North='
                   || v_trung_north
                   || ', South='
                   || v_trung_south
                   || ', Central='
                   || v_trung_central
                   || ')');

-- ĐIỀU KIỆN 3: Giá vé phải hợp lệ (50.000 - 500.000 VNĐ)
v_giave := :NEW.GiaVe;

IF v_giave IS NULL
  OR v_giave < 50000
  OR v_giave > 500000 THEN
RAISE_APPLICATION_ERROR(-20005, 'Vi phạm ràng buộc [ĐK3]: Giá vé='
                                || NVL(TO_CHAR(v_giave), 'NULL')
                                ||
' không hợp lệ. Giá vé phải nằm trong khoảng [50.000, 500.000] VNĐ.'
);
END IF;

DBMS_OUTPUT.PUT_LINE('[ĐK3 OK] GiaVe='
                   || v_giave
                   || ' hợp lệ.');

DBMS_OUTPUT.PUT_LINE('>>> [THÀNH CÔNG] Vé MaVe='
                   || :NEW.MaVe
                   || ' | KH='
                   || :NEW.MaKH
                   || ' | NV='
                   || :NEW.MaNV
                   || ' | SuatChieu='
                   || :NEW.MaSuatChieu
                   || ' | Ghe='
                   || :NEW.SoGhe
                   || ' | Gia='
                   || :NEW.GiaVe
                   || ' da duoc xac thuc tren ca 3 site.');
EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('Lỗi trigger KiemTra_BanVe_PhanTan: '
                           || SQLERRM);

      RAISE;
END;

/ 

--Test trigger KiemTra_BanVe_PhanTan với các trường hợp khác nhau
SET SERVEROUTPUT ON;
INSERT INTO CGV_NORTH.VE_XEM_PHIM
    (MaVe, MaSuatChieu, MaKH, MaNV, NgayBan, SoGhe, GiaVe)
VALUES (999998, 1, 2, 1, CURRENT_TIMESTAMP, 'A20', 125000);
-- Kỳ vọng: INSERT thành công
-- Output: [ĐK1 OK] ... [ĐK2 OK] ... [ĐK3 OK] ... [THÀNH CÔNG]

select pc.marap, sc.masuatchieu, sc.maphim
from Phong_Chieu pc join suat_chieu sc on pc.maphong = sc.maphong
where masuatchieu=1

select manv, marap
from nhan_vien
where marap = 5


INSERT INTO CGV_NORTH.VE_XEM_PHIM
     (MaVe, MaSuatChieu, MaKH, MaNV, NgayBan, SoGhe, GiaVe)
VALUES (999999, 1, 3, 2, CURRENT_TIMESTAMP, 'A23', 110000); 

INSERT INTO CGV_NORTH.VE_XEM_PHIM
    (MaVe, MaSuatChieu, MaKH, MaNV, NgayBan, SoGhe, GiaVe)
VALUES (999993, 1, 3, 1, CURRENT_TIMESTAMP, 'A1', 110000);

INSERT INTO CGV_NORTH.VE_XEM_PHIM
    (MaVe, MaSuatChieu, MaKH, MaNV, NgayBan, SoGhe, GiaVe)
VALUES (999994, 1, 4, 1, CURRENT_TIMESTAMP, 'A5', 110000);

INSERT INTO CGV_NORTH.VE_XEM_PHIM
    (MaVe, MaSuatChieu, MaKH, MaNV, NgayBan, SoGhe, GiaVe)
VALUES (999995, 1, 5, 1, CURRENT_TIMESTAMP, 'B15', -5000);

INSERT INTO CGV_NORTH.VE_XEM_PHIM
    (MaVe, MaSuatChieu, MaKH, MaNV, NgayBan, SoGhe, GiaVe)
VALUES (999996, 1, 6, 1, CURRENT_TIMESTAMP, 'B20', 999999);

INSERT INTO CGV_NORTH.VE_XEM_PHIM
    (MaVe, MaSuatChieu, MaKH, MaNV, NgayBan, SoGhe, GiaVe)
VALUES (999997, 2, 7, 11, CURRENT_TIMESTAMP, 'A1', 110000);

-- Tìm ghế chưa bán trong suất chiếu 1
SELECT 'A' || LEVEL AS Ghechuaban
FROM DUAL
CONNECT BY LEVEL <= 50
MINUS
SELECT SoGhe
FROM CGV_SOUTH.VE_XEM_PHIM@link_to_south
WHERE MaSuatChieu = 2;


--Truy vấn trước tối ưu
SELECT /*+ GATHER_PLAN_STATISTICS */
r.TenRap, 
vm.TenVung, 
p.TenPhim, 
COUNT(v.MaVe) AS TongSoVe,
SUM(v.GiaVe)  AS TongDoanhThu
FROM   (SELECT *
        FROM   CGV_NORTH.VUNG_MIEN
        UNION ALL
        SELECT *
        FROM   CGV_CENTRAL.VUNG_MIEN@link_to_central) vm,

       (SELECT *
        FROM   CGV_NORTH.RAP
        UNION ALL
        SELECT *
        FROM   CGV_CENTRAL.RAP@link_to_central) r,

       (SELECT *
        FROM   CGV_NORTH.PHIM
        UNION ALL
        SELECT *
        FROM   CGV_CENTRAL.PHIM@link_to_central) p,

       (SELECT *
        FROM   CGV_NORTH.SUAT_CHIEU
        UNION ALL
        SELECT *
        FROM   CGV_CENTRAL.SUAT_CHIEU@link_to_central) sc,

       (SELECT *
        FROM   CGV_NORTH.VE_XEM_PHIM
        UNION ALL
        SELECT *
        FROM   CGV_CENTRAL.VE_XEM_PHIM@link_to_central) v,

       (SELECT *
        FROM   CGV_NORTH.PHONG_CHIEU
        UNION ALL
        SELECT *
        FROM   CGV_CENTRAL.PHONG_CHIEU@link_to_central) pc

WHERE  v.MaSuatChieu = sc.MaSuatChieu
       AND sc.MaPhong = pc.MaPhong
       AND pc.MaRap = r.MaRap
       AND r.MaVung = vm.MaVung
       AND sc.MaPhim = p.MaPhim
GROUP  BY r.TenRap,
          vm.TenVung,
          p.TenPhim
HAVING SUM(v.GiaVe) > 100000000
ORDER  BY TongDoanhThu DESC; 
/
--xem execution plan
SELECT *
FROM   TABLE(DBMS_XPLAN.display_cursor(format => 'ALLSTATS LAST')); 

ALTER SESSION SET STATISTICS_LEVEL = ALL;

ALTER SYSTEM FLUSH BUFFER_CACHE;
--Câu truy vấn sau tối ưu hơn với việc gom nhóm và join sớm hơn để giảm số lượng bản ghi cần xử lý ở các bước sau
SELECT /*+ GATHER_PLAN_STATISTICS */
    r_vm.TenRap, 
    r_vm.TenVung, 
    p.TenPhim, 
    COUNT(v_sc_final.MaVe) AS TongSoVe,
    SUM(v_sc_final.GiaVe) AS TongDoanhThu
FROM 
    (SELECT r.MaRap, r.TenRap, vm.TenVung
     FROM (
        SELECT MaRap, TenRap, MaVung FROM CGV_NORTH.RAP
        UNION ALL
        SELECT MaRap, TenRap, MaVung FROM CGV_SOUTH.RAP@link_to_south
        UNION ALL
        SELECT MaRap, TenRap, MaVung FROM CGV_CENTRAL.RAP@link_to_central
     ) r
     JOIN (
        SELECT MaVung, TenVung FROM CGV_NORTH.VUNG_MIEN
        UNION ALL
        SELECT MaVung, TenVung FROM CGV_SOUTH.VUNG_MIEN@link_to_south
        UNION ALL
        SELECT MaVung, TenVung FROM CGV_CENTRAL.VUNG_MIEN@link_to_central
     ) vm ON r.MaVung = vm.MaVung
    ) r_vm
JOIN 
    (SELECT v_sc_temp.MaVe, v_sc_temp.GiaVe, v_sc_temp.MaPhim, pc.MaRap
     FROM (
        SELECT v1.MaVe, v1.GiaVe, sc1.MaPhim, sc1.MaPhong
        FROM CGV_NORTH.VE_XEM_PHIM v1
        JOIN CGV_NORTH.SUAT_CHIEU sc1 ON v1.MaSuatChieu = sc1.MaSuatChieu
        UNION ALL
        SELECT v2.MaVe, v2.GiaVe, sc2.MaPhim, sc2.MaPhong
        FROM CGV_SOUTH.VE_XEM_PHIM@link_to_south v2
        JOIN CGV_SOUTH.SUAT_CHIEU@link_to_south sc2 ON v2.MaSuatChieu = sc2.MaSuatChieu
        UNION ALL
        SELECT v3.MaVe, v3.GiaVe, sc3.MaPhim, sc3.MaPhong
        FROM CGV_CENTRAL.VE_XEM_PHIM@link_to_central v3
        JOIN CGV_CENTRAL.SUAT_CHIEU@link_to_central sc3 ON v3.MaSuatChieu = sc3.MaSuatChieu
     ) v_sc_temp -- Sửa Alias ở đây cho rõ ràng
     JOIN (
        SELECT MaPhong, MaRap FROM CGV_NORTH.PHONG_CHIEU
        UNION ALL
        SELECT MaPhong, MaRap FROM CGV_SOUTH.PHONG_CHIEU@link_to_south
        UNION ALL
        SELECT MaPhong, MaRap FROM CGV_CENTRAL.PHONG_CHIEU@link_to_central
     ) pc ON v_sc_temp.MaPhong = pc.MaPhong
    ) v_sc_final ON r_vm.MaRap = v_sc_final.MaRap
JOIN 
    (SELECT MaPhim, TenPhim FROM CGV_NORTH.PHIM) p 
    ON v_sc_final.MaPhim = p.MaPhim
GROUP BY 
    r_vm.TenRap, 
    r_vm.TenVung, 
    p.TenPhim
HAVING 
    SUM(v_sc_final.GiaVe) > 100000000
ORDER BY 
    TongDoanhThu DESC;


--isolation level
SET AUTOCOMMIT ON;
--LOST UPDATE (READ COMMITED)
rollback
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT GIAVE FROM VE_XEM_PHIM WHERE MAVE = 100
UPDATE VE_XEM_PHIM SET GIAVE = 160.000 WHERE MAVE = 100
COMMIT;
--LOST UPDATE (SERIALIZATION)
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT GIAVE FROM VE_XEM_PHIM WHERE MAVE = 100;
UPDATE VE_XEM_PHIM SET GIAVE = 130.000 WHERE MAVE = 100;
--NON REPEATED READ (READ COMMITED)
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT LUONG FROM NHAN_VIEN WHERE MANV = 50;
COMMIT;
--NON REPEATABLE READ (SERIALIZATION)
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE
SELECT LUONG FROM NHAN_VIEN WHERE MANV = 50;
commit;
ROLLBACK;
--PHANTOM READ (COMMITED READ)
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT count(*)
FROM (
SELECT * FROM SUAT_CHIEU
UNION
SELECT * 
FROM SUAT_CHIEU@link_to_central)
--PHANTOM (SERIALIZATION)
ROLLBACK;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE
SELECT count(*)
FROM (
SELECT * FROM SUAT_CHIEU
UNION
SELECT * 
FROM SUAT_CHIEU@link_to_central)
commit;
--DEADLOCK (READCOMMITTED)
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
UPDATE NHAN_VIEN SET LUONG = 15000000 WHERE MANV = 1;
UPDATE NHAN_VIEN@link_to_central SET LUONG = 25000000 WHERE MANV = 2;
--DEADLOCK (SERIALIZATION)
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE
UPDATE NHAN_VIEN SET LUONG = 15000000 WHERE MANV = 1;
rollback


SET TIMING ON;


--Index
-- Tại Site Miền Bắc và Miền Trung
CREATE INDEX idx_ve_suatchieu ON VE_XEM_PHIM(MaSuatChieu);
CREATE INDEX idx_sc_phim_phong ON SUAT_CHIEU(MaPhim, MaPhong);
CREATE BITMAP INDEX idx_bit_mavung ON VUNG_MIEN(MaVung);
EXEC DBMS_STATS.GATHER_SCHEMA_STATS('CGV_NORTH');
SELECT /*+ GATHER_PLAN_STATISTICS */
r.TenRap, 
vm.TenVung, 
p.TenPhim, 
COUNT(v.MaVe) AS TongSoVe,
SUM(v.GiaVe)  AS TongDoanhThu
FROM   (SELECT *
        FROM   CGV_NORTH.VUNG_MIEN
        UNION ALL
        SELECT *
        FROM   CGV_CENTRAL.VUNG_MIEN@link_to_central) vm,

       (SELECT *
        FROM   CGV_NORTH.RAP
        UNION ALL
        SELECT *
        FROM   CGV_CENTRAL.RAP@link_to_central) r,

       (SELECT *
        FROM   CGV_NORTH.PHIM
        UNION ALL
        SELECT *
        FROM   CGV_CENTRAL.PHIM@link_to_central) p,

       (SELECT *
        FROM   CGV_NORTH.SUAT_CHIEU
        UNION ALL
        SELECT *
        FROM   CGV_CENTRAL.SUAT_CHIEU@link_to_central) sc,

       (SELECT *
        FROM   CGV_NORTH.VE_XEM_PHIM
        UNION ALL
        SELECT *
        FROM   CGV_CENTRAL.VE_XEM_PHIM@link_to_central) v,

       (SELECT *
        FROM   CGV_NORTH.PHONG_CHIEU
        UNION ALL
        SELECT *
        FROM   CGV_CENTRAL.PHONG_CHIEU@link_to_central) pc

WHERE  v.MaSuatChieu = sc.MaSuatChieu
       AND sc.MaPhong = pc.MaPhong
       AND pc.MaRap = r.MaRap
       AND r.MaVung = vm.MaVung
       AND sc.MaPhim = p.MaPhim
GROUP  BY r.TenRap,
          vm.TenVung,
          p.TenPhim
HAVING SUM(v.GiaVe) > 100000000
ORDER  BY TongDoanhThu DESC; 
/

ALTER SYSTEM FLUSH BUFFER_CACHE;
ALTER SYSTEM FLUSH SHARED_POOL;

SELECT /*+ GATHER_PLAN_STATISTICS */ 
    TenRap, TenVung, TenPhim, 
    SUM(SoVe) AS TongSoVe, 
    SUM(DoanhThu) AS TongDoanhThu
FROM (
    -- NHÁNH 1: Tối ưu hóa tại Site Miền Bắc (Sử dụng 3 Index cục bộ)
    SELECT r.TenRap, vm.TenVung, p.TenPhim, 
           COUNT(v.MaVe) AS SoVe, SUM(v.GiaVe) AS DoanhThu
    FROM VE_XEM_PHIM v
    JOIN SUAT_CHIEU sc  ON v.MaSuatChieu = sc.MaSuatChieu
    JOIN PHONG_CHIEU pc ON sc.MaPhong = pc.MaPhong
    JOIN RAP r          ON pc.MaRap = r.MaRap
    JOIN VUNG_MIEN vm   ON r.MaVung = vm.MaVung
    JOIN PHIM p         ON sc.MaPhim = p.MaPhim
    GROUP BY r.TenRap, vm.TenVung, p.TenPhim

    UNION ALL

    -- NHÁNH 2: Tối ưu hóa tại Site Miền Trung (Sử dụng 3 Index tại Remote)
    SELECT r2.TenRap, vm2.TenVung, p2.TenPhim, 
           COUNT(v2.MaVe) AS SoVe, SUM(v2.GiaVe) AS DoanhThu
    FROM VE_XEM_PHIM@link_to_central v2
    JOIN SUAT_CHIEU@link_to_central sc2  ON v2.MaSuatChieu = sc2.MaSuatChieu
    JOIN PHONG_CHIEU@link_to_central pc2 ON sc2.MaPhong = pc2.MaPhong
    JOIN RAP@link_to_central r2          ON pc2.MaRap = r2.MaRap
    JOIN VUNG_MIEN@link_to_central vm2   ON r2.MaVung = vm2.MaVung
    JOIN PHIM@link_to_central p2         ON sc2.MaPhim = p2.MaPhim
    GROUP BY r2.TenRap, vm2.TenVung, p2.TenPhim
)
GROUP BY TenRap, TenVung, TenPhim
HAVING SUM(DoanhThu) > 100000000
ORDER BY TongDoanhThu DESC;
commit
-- Chạy ngay sau khi câu query trên có kết quả
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(FORMAT=>'ALLSTATS LAST'));

(sELECT * FROM Local UNION ALL SELECT * FROM Remote) v

-- Chạy trên cả 2 Site (NORTH và CENTRAL)

CREATE INDEX idx_ve_suatchieu ON VE_XEM_PHIM(MaSuatChieu);
CREATE INDEX idx_sc_phim_phong ON SUAT_CHIEU(MaPhim, MaPhong);
CREATE BITMAP INDEX idx_vm_tenvung_bitmap ON VUNG_MIEN(TenVung);

-- Cập nhật lại thống kê cho Oracle
EXEC DBMS_STATS.GATHER_SCHEMA_STATS('CGV_NORTH');

ALTER SYSTEM FLUSH BUFFER_CACHE;
ALTER SYSTEM FLUSH SHARED_POOL;

SELECT /*+ GATHER_PLAN_STATISTICS */ 
    r.TenRap, 
    vm.TenVung, 
    p.TenPhim, 
    COUNT(v.MaVe) AS TongSoVe,
    SUM(v.GiaVe)  AS TongDoanhThu
FROM   (SELECT /*+ INDEX(VUNG_MIEN idx_vm_tenvung_bitmap) */ * FROM   CGV_NORTH.VUNG_MIEN
        UNION ALL
        SELECT /*+ INDEX(VUNG_MIEN idx_vm_tenvung_bitmap) */ * FROM   CGV_CENTRAL.VUNG_MIEN@link_to_central) vm,

       (SELECT * FROM   CGV_NORTH.RAP
        UNION ALL
        SELECT * FROM   CGV_CENTRAL.RAP@link_to_central) r,

       (SELECT * FROM   CGV_NORTH.PHIM
        UNION ALL
        SELECT * FROM   CGV_CENTRAL.PHIM@link_to_central) p,

       (SELECT /*+ INDEX(SUAT_CHIEU idx_sc_phim_phong) */ * FROM   CGV_NORTH.SUAT_CHIEU
        UNION ALL
        SELECT /*+ INDEX(SUAT_CHIEU idx_sc_phim_phong) */ * FROM   CGV_CENTRAL.SUAT_CHIEU@link_to_central) sc,

       (SELECT /*+ INDEX(VE_XEM_PHIM idx_ve_suatchieu) */ * FROM   CGV_NORTH.VE_XEM_PHIM
        UNION ALL
        SELECT /*+ INDEX(VE_XEM_PHIM idx_ve_suatchieu) */ * FROM   CGV_CENTRAL.VE_XEM_PHIM@link_to_central) v,

       (SELECT * FROM   CGV_NORTH.PHONG_CHIEU
        UNION ALL
        SELECT * FROM   CGV_CENTRAL.PHONG_CHIEU@link_to_central) pc

WHERE  v.MaSuatChieu = sc.MaSuatChieu
       AND sc.MaPhong = pc.MaPhong
       AND pc.MaRap = r.MaRap
       AND r.MaVung = vm.MaVung
       AND sc.MaPhim = p.MaPhim
GROUP  BY r.TenRap, vm.TenVung, p.TenPhim
HAVING SUM(v.GiaVe) > 100000000
ORDER  BY TongDoanhThu DESC;
/


SELECT kh.MaKH,
       kh.HoTen,
       SUM(v.GiaVe) AS TongDoanhThu
FROM KHACH_HANG kh
JOIN VE_XEM_PHIM v ON kh.MaKH = v.MaKH
WHERE kh.MaKH = 10
  AND v.NgayBan >= DATE '2026-04-01'
  AND v.NgayBan <  DATE '2026-05-01'
GROUP BY kh.MaKH, kh.HoTen;

EXPLAIN PLAN FOR
SELECT kh.MaKH,
       kh.HoTen,
       SUM(v.GiaVe) AS TongDoanhThu
FROM KHACH_HANG kh
JOIN VE_XEM_PHIM v ON kh.MaKH = v.MaKH
WHERE kh.MaKH = 10
  AND v.NgayBan >= DATE '2026-04-01'
  AND v.NgayBan <  DATE '2026-05-01'
GROUP BY kh.MaKH, kh.HoTen;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

SET TIMING ON;

CREATE INDEX IDX_VE_MAKH_NGAYBAN ON VE_XEM_PHIM(MaKH, NgayBan);


EXPLAIN PLAN FOR
SELECT kh.MaKH,
       kh.HoTen,
       SUM(v.GiaVe) AS TongDoanhThu
FROM KHACH_HANG kh
JOIN VE_XEM_PHIM v ON kh.MaKH = v.MaKH
WHERE kh.MaKH = 10
  AND v.NgayBan >= DATE '2026-04-01'
  AND v.NgayBan <  DATE '2026-05-01'
GROUP BY kh.MaKH, kh.HoTen;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);


SELECT sc.MaSuatChieu,
       sc.NgayChieu,
       sc.GioChieu,
       pc.MaPhong,
       pc.TenPhong,
       pc.LoaiPhong,
       COUNT(v.MaVe) AS SoLuongVe,
       SUM(v.GiaVe) AS TongDoanhThu,
       AVG(v.GiaVe) AS GiaVeTrungBinh
FROM VE_XEM_PHIM v
JOIN SUAT_CHIEU sc ON v.MaSuatChieu = sc.MaSuatChieu
JOIN PHONG_CHIEU pc ON sc.MaPhong = pc.MaPhong
WHERE v.MaSuatChieu BETWEEN 100 AND 300
  AND v.SoGhe LIKE 'A%'
  AND v.NgayBan >= DATE '2026-04-01'
  AND v.NgayBan <  DATE '2026-05-01'
  AND v.GiaVe >= 90000
GROUP BY sc.MaSuatChieu,
         sc.NgayChieu,
         sc.GioChieu,
         pc.MaPhong,
         pc.TenPhong,
         pc.LoaiPhong
HAVING COUNT(v.MaVe) >= 5
ORDER BY TongDoanhThu DESC;


EXPLAIN PLAN FOR
WITH VE_LOC AS (
    SELECT v.MaVe,
           v.MaSuatChieu,
           v.MaKH,
           v.MaNV,
           v.SoGhe,
           v.GiaVe,
           v.NgayBan
    FROM VE_XEM_PHIM v
    WHERE v.NgayBan >= DATE '2026-04-01'
      AND v.NgayBan <  DATE '2026-05-01'
      AND v.GiaVe >= 90000
      AND v.SoGhe LIKE 'A%'
),
DOANH_THU_SUAT AS (
    SELECT sc.MaSuatChieu,
           sc.NgayChieu,
           sc.GioChieu,
           pc.MaPhong,
           pc.TenPhong,
           pc.LoaiPhong,
           p.MaPhim,
           p.TenPhim,
           COUNT(vl.MaVe) AS SoLuongVe,
           SUM(vl.GiaVe) AS TongDoanhThu,
           AVG(vl.GiaVe) AS GiaVeTrungBinh
    FROM VE_LOC vl
    JOIN SUAT_CHIEU sc ON vl.MaSuatChieu = sc.MaSuatChieu
    JOIN PHONG_CHIEU pc ON sc.MaPhong = pc.MaPhong
    JOIN PHIM p ON sc.MaPhim = p.MaPhim
    WHERE sc.MaSuatChieu BETWEEN 100 AND 300
    GROUP BY sc.MaSuatChieu,
             sc.NgayChieu,
             sc.GioChieu,
             pc.MaPhong,
             pc.TenPhong,
             pc.LoaiPhong,
             p.MaPhim,
             p.TenPhim
    HAVING COUNT(vl.MaVe) >= 5
),
TRUNG_BINH_PHONG AS (
    SELECT MaPhong,
           AVG(TongDoanhThu) AS DoanhThuTrungBinhPhong
    FROM DOANH_THU_SUAT
    GROUP BY MaPhong
),
XEP_HANG AS (
    SELECT dts.MaSuatChieu,
           dts.NgayChieu,
           dts.GioChieu,
           dts.MaPhong,
           dts.TenPhong,
           dts.LoaiPhong,
           dts.MaPhim,
           dts.TenPhim,
           dts.SoLuongVe,
           dts.TongDoanhThu,
           dts.GiaVeTrungBinh,
           tbp.DoanhThuTrungBinhPhong,
           RANK() OVER (PARTITION BY dts.MaPhong ORDER BY dts.TongDoanhThu DESC) AS XepHangTrongPhong
    FROM DOANH_THU_SUAT dts
    JOIN TRUNG_BINH_PHONG tbp ON dts.MaPhong = tbp.MaPhong
    WHERE dts.TongDoanhThu > tbp.DoanhThuTrungBinhPhong
)
SELECT *
FROM XEP_HANG
WHERE XepHangTrongPhong <= 5
ORDER BY TongDoanhThu DESC;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

ALTER SYSTEM FLUSH SHARED_POOL;


CREATE INDEX IDX_VE_NGAY_GIA_GHE_SUAT ON VE_XEM_PHIM(NgayBan, GiaVe, SoGhe, MaSuatChieu);
CREATE INDEX IDX_SC_SUAT_PHONG_PHIM ON SUAT_CHIEU(MaSuatChieu, MaPhong, MaPhim);

EXPLAIN PLAN FOR
WITH VE_LOC AS (
    SELECT v.MaVe,
           v.MaSuatChieu,
           v.MaKH,
           v.MaNV,
           v.SoGhe,
           v.GiaVe,
           v.NgayBan
    FROM VE_XEM_PHIM v
    WHERE v.NgayBan >= DATE '2026-04-01'
      AND v.NgayBan <  DATE '2026-05-01'
      AND v.GiaVe >= 90000
      AND v.SoGhe LIKE 'A%'
),
DOANH_THU_SUAT AS (
    SELECT sc.MaSuatChieu,
           sc.NgayChieu,
           sc.GioChieu,
           pc.MaPhong,
           pc.TenPhong,
           pc.LoaiPhong,
           p.MaPhim,
           p.TenPhim,
           COUNT(vl.MaVe) AS SoLuongVe,
           SUM(vl.GiaVe) AS TongDoanhThu,
           AVG(vl.GiaVe) AS GiaVeTrungBinh
    FROM VE_LOC vl
    JOIN SUAT_CHIEU sc ON vl.MaSuatChieu = sc.MaSuatChieu
    JOIN PHONG_CHIEU pc ON sc.MaPhong = pc.MaPhong
    JOIN PHIM p ON sc.MaPhim = p.MaPhim
    WHERE sc.MaSuatChieu BETWEEN 100 AND 300
    GROUP BY sc.MaSuatChieu,
             sc.NgayChieu,
             sc.GioChieu,
             pc.MaPhong,
             pc.TenPhong,
             pc.LoaiPhong,
             p.MaPhim,
             p.TenPhim
    HAVING COUNT(vl.MaVe) >= 5
),
TRUNG_BINH_PHONG AS (
    SELECT MaPhong,
           AVG(TongDoanhThu) AS DoanhThuTrungBinhPhong
    FROM DOANH_THU_SUAT
    GROUP BY MaPhong
),
XEP_HANG AS (
    SELECT dts.MaSuatChieu,
           dts.NgayChieu,
           dts.GioChieu,
           dts.MaPhong,
           dts.TenPhong,
           dts.LoaiPhong,
           dts.MaPhim,
           dts.TenPhim,
           dts.SoLuongVe,
           dts.TongDoanhThu,
           dts.GiaVeTrungBinh,
           tbp.DoanhThuTrungBinhPhong,
           RANK() OVER (PARTITION BY dts.MaPhong ORDER BY dts.TongDoanhThu DESC) AS XepHangTrongPhong
    FROM DOANH_THU_SUAT dts
    JOIN TRUNG_BINH_PHONG tbp ON dts.MaPhong = tbp.MaPhong
    WHERE dts.TongDoanhThu > tbp.DoanhThuTrungBinhPhong
)
SELECT *
FROM XEP_HANG
WHERE XepHangTrongPhong <= 5
ORDER BY TongDoanhThu DESC;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);


CREATE MATERIALIZED VIEW MV_PHIM_FROM_SOUTH
BUILD IMMEDIATE
REFRESH COMPLETE ON DEMAND
AS
SELECT MaPhim,
       TenPhim,
       DaoDien,
       NamSX,
       ThoiLuong
FROM PHIM@link_to_south;

SELECT *
FROM MV_PHIM_FROM_SOUTH
WHERE MaPhim = 999;

BEGIN
  DBMS_MVIEW.REFRESH('MV_PHIM_FROM_SOUTH', 'C');
END;
/

select *
from CGV_NORTH.Phim

SELECT COUNT(*) FROM CGV_NORTH.PHIM;
SELECT COUNT(*) FROM CGV_NORTH.KHACH_HANG;
SELECT COUNT(*) FROM CGV_NORTH.VE_XEM_PHIM;

commit


INSERT INTO CGV_NORTH.VE_XEM_PHIM
     (MaVe, MaSuatChieu, MaKH, MaNV, NgayBan, SoGhe, GiaVe)
VALUES (999998, 1, 2, 1, CURRENT_TIMESTAMP, 'A20', 110000); 
-- Tìm ghế chưa bán trong suất chiếu 1
SELECT 'A' || LEVEL AS GheCanThu
FROM DUAL
CONNECT BY LEVEL <= 50
MINUS
SELECT SoGhe
FROM CGV_NORTH.VE_XEM_PHIM
WHERE MaSuatChieu = 1;




EXPLAIN PLAN FOR
SELECT kh.MaKH,
       kh.HoTen,
       SUM(v.GiaVe) AS TongDoanhThu
FROM KHACH_HANG kh
JOIN VE_XEM_PHIM v ON kh.MaKH = v.MaKH
WHERE kh.MaKH = 10
  AND v.NgayBan >= DATE '2026-04-01'
  AND v.NgayBan <  DATE '2026-05-01'
GROUP BY kh.MaKH, kh.HoTen;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);


CREATE INDEX IDX_VE_MAKH_NGAYBAN
ON VE_XEM_PHIM(MaKH, NgayBan);


CREATE MATERIALIZED VIEW MV_PHIM_FROM_SOUTH_FI
BUILD IMMEDIATE
REFRESH COMPLETE ON DEMAND
AS
SELECT MaPhim,
       TenPhim,
       DaoDien,
       NamSX,
       ThoiLuong
FROM PHIM@link_to_south;

SELECT *
FROM MV_PHIM_FROM_SOUTH_FI;

BEGIN
  DBMS_MVIEW.REFRESH('MV_PHIM_FROM_SOUTH_FI', 'C');
END;
/
