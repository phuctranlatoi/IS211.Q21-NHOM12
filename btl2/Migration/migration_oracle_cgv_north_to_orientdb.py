import argparse
import base64
import json
import sys
import urllib.error
import urllib.request

import oracledb


# ============================================================
# MIGRATION ORACLE CGV_NORTH -> ORIENTDB CGV_NORTH_fi
# ============================================================
# Cach dung nhanh tren Windows:
#   py -X utf8 migration_oracle_cgv_north_to_orientdb.py --oracle-dsn localhost:1521/free --orient-host localhost --orient-password 123456 --limit-ve 1000
#
# Neu muon chuyen toan bo VE_XEM_PHIM thi dung:
#   py -X utf8 migration_oracle_cgv_north_to_orientdb.py --oracle-dsn localhost:1521/free --orient-host localhost --orient-password 123456 --limit-ve 0


DEFAULT_ORACLE_USER = "CGV_NORTH"
DEFAULT_ORACLE_PASSWORD = "123"
DEFAULT_ORIENT_DB = "CGV_NORTH_MIGRATION"
DEFAULT_ORIENT_USER = "root"
DEFAULT_ORIENT_PORT = 2480


def parse_args():
    parser = argparse.ArgumentParser(description="Migration Oracle CGV_NORTH sang OrientDB CGV_NORTH_fi")
    parser.add_argument("--oracle-user", default=DEFAULT_ORACLE_USER)
    parser.add_argument("--oracle-password", default=DEFAULT_ORACLE_PASSWORD)
    parser.add_argument("--oracle-dsn", required=True, help="Vi du: localhost:1521/free hoac 100.x.x.x:1521/orcl")
    parser.add_argument("--orient-host", required=True, help="IP/host may OrientDB, vi du localhost hoac IP Tailscale")
    parser.add_argument("--orient-port", type=int, default=DEFAULT_ORIENT_PORT)
    parser.add_argument("--orient-db", default=DEFAULT_ORIENT_DB)
    parser.add_argument("--orient-user", default=DEFAULT_ORIENT_USER)
    parser.add_argument("--orient-password", required=True)
    parser.add_argument("--limit-ve", type=int, default=1000, help="So ve migrate de demo. Dat 0 de migrate toan bo.")
    parser.add_argument("--skip-edges", action="store_true", help="Chi nap vertex, khong tao edge.")
    return parser.parse_args()


def oracle_select(config, sql):
    connection = oracledb.connect(
        user=config["user"],
        password=config["password"],
        dsn=config["dsn"],
    )
    cursor = connection.cursor()
    cursor.execute(sql)
    columns = [column[0].upper() for column in cursor.description]
    rows = [dict(zip(columns, row)) for row in cursor.fetchall()]
    cursor.close()
    connection.close()
    return rows


def orient_sql(config, sql):
    url = f"http://{config['host']}:{config['port']}/command/{config['db']}/sql"
    token = base64.b64encode(f"{config['user']}:{config['password']}".encode("utf-8")).decode("ascii")
    request = urllib.request.Request(
        url,
        data=sql.encode("utf-8"),
        method="POST",
        headers={
            "Authorization": f"Basic {token}",
            "Content-Type": "text/plain; charset=utf-8",
            "Accept": "application/json",
        },
    )
    try:
        with urllib.request.urlopen(request, timeout=120) as response:
            return json.loads(response.read().decode("utf-8")).get("result", [])
    except urllib.error.HTTPError as exc:
        body = exc.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"OrientDB loi HTTP {exc.code}: {body}\nSQL: {sql}") from exc


def orient_value(value):
    if value is None:
        return "null"
    if isinstance(value, (int, float)):
        return str(value)
    text = str(value).replace("\\", "\\\\").replace("'", "\\'")
    return f"'{text}'"


def upsert_vertex(orient_config, class_name, key_name, key_value, values):
    assignments = ", ".join(f"{field} = {orient_value(value)}" for field, value in values.items())
    sql = f"UPDATE {class_name} SET {assignments} UPSERT WHERE {key_name} = {orient_value(key_value)}"
    orient_sql(orient_config, sql)


def delete_edges(orient_config, edge_class):
    orient_sql(orient_config, f"DELETE EDGE {edge_class}")


def create_edge(orient_config, edge_class, from_class, from_where, to_class, to_where):
    sql = (
        f"CREATE EDGE {edge_class} "
        f"FROM (SELECT FROM {from_class} WHERE {from_where}) "
        f"TO (SELECT FROM {to_class} WHERE {to_where})"
    )
    orient_sql(orient_config, sql)


def progress(name, index, total):
    if index == total or index % 500 == 0:
        print(f"  {name}: {index}/{total}")


def migrate_vung_mien(oracle_config, orient_config):
    rows = oracle_select(oracle_config, "SELECT MaVung, TenVung FROM VUNG_MIEN")
    print(f"Migrate VUNG_MIEN -> VungMien: {len(rows)} dong")
    for i, row in enumerate(rows, start=1):
        upsert_vertex(orient_config, "VungMien", "MaVung", row["MAVUNG"], {
            "MaVung": row["MAVUNG"],
            "TenVung": row["TENVUNG"],
        })
        progress("VungMien", i, len(rows))


def migrate_rap(oracle_config, orient_config):
    rows = oracle_select(oracle_config, "SELECT MaRap, TenRap, DiaChi, MaVung FROM RAP")
    print(f"Migrate RAP -> Rap: {len(rows)} dong")
    for i, row in enumerate(rows, start=1):
        upsert_vertex(orient_config, "Rap", "MaRap", row["MARAP"], {
            "MaRap": row["MARAP"],
            "TenRap": row["TENRAP"],
            "DiaChi": row["DIACHI"],
            "MaVung": row["MAVUNG"],
        })
        progress("Rap", i, len(rows))


def migrate_phong_chieu(oracle_config, orient_config):
    rows = oracle_select(oracle_config, "SELECT MaPhong, TenPhong, LoaiPhong, MaRap FROM PHONG_CHIEU")
    print(f"Migrate PHONG_CHIEU -> PhongChieu: {len(rows)} dong")
    for i, row in enumerate(rows, start=1):
        upsert_vertex(orient_config, "PhongChieu", "MaPhong", row["MAPHONG"], {
            "MaPhong": row["MAPHONG"],
            "TenPhong": row["TENPHONG"],
            "LoaiPhong": row["LOAIPHONG"],
            "MaRap": row["MARAP"],
        })
        progress("PhongChieu", i, len(rows))


def migrate_phim(oracle_config, orient_config):
    rows = oracle_select(oracle_config, "SELECT MaPhim, TenPhim, DaoDien, NamSX, ThoiLuong FROM PHIM")
    print(f"Migrate PHIM -> Phim: {len(rows)} dong")
    for i, row in enumerate(rows, start=1):
        upsert_vertex(orient_config, "Phim", "MaPhim", row["MAPHIM"], {
            "MaPhim": row["MAPHIM"],
            "TenPhim": row["TENPHIM"],
            "DaoDien": row["DAODIEN"],
            "NamSX": row["NAMSX"],
            "ThoiLuong": row["THOILUONG"],
        })
        progress("Phim", i, len(rows))


def migrate_nhan_vien(oracle_config, orient_config):
    rows = oracle_select(oracle_config, "SELECT MaNV, HoTen, GioiTinh, NamSinh, MaRap, ChucVu, Luong FROM NHAN_VIEN")
    print(f"Migrate NHAN_VIEN -> NhanVien: {len(rows)} dong")
    for i, row in enumerate(rows, start=1):
        upsert_vertex(orient_config, "NhanVien", "MaNV", row["MANV"], {
            "MaNV": row["MANV"],
            "HoTen": row["HOTEN"],
            "GioiTinh": row["GIOITINH"],
            "NamSinh": row["NAMSINH"],
            "MaRap": row["MARAP"],
            "ChucVu": row["CHUCVU"],
            "Luong": row["LUONG"],
        })
        progress("NhanVien", i, len(rows))


def migrate_khach_hang(oracle_config, orient_config):
    rows = oracle_select(oracle_config, "SELECT MaKH, HoTen, Email, DienThoai FROM KHACH_HANG")
    print(f"Migrate KHACH_HANG -> KhachHang: {len(rows)} dong")
    for i, row in enumerate(rows, start=1):
        upsert_vertex(orient_config, "KhachHang", "MaKH", row["MAKH"], {
            "MaKH": row["MAKH"],
            "HoTen": row["HOTEN"],
            "Email": row["EMAIL"],
            "DienThoai": row["DIENTHOAI"],
        })
        progress("KhachHang", i, len(rows))


def migrate_suat_chieu(oracle_config, orient_config):
    rows = oracle_select(oracle_config, """
        SELECT MaSuatChieu,
               MaPhim,
               MaPhong,
               TO_CHAR(NgayChieu, 'YYYY-MM-DD') AS NgayChieu,
               GioChieu
        FROM SUAT_CHIEU
    """)
    print(f"Migrate SUAT_CHIEU -> SuatChieu: {len(rows)} dong")
    for i, row in enumerate(rows, start=1):
        upsert_vertex(orient_config, "SuatChieu", "MaSuatChieu", row["MASUATCHIEU"], {
            "MaSuatChieu": row["MASUATCHIEU"],
            "MaPhim": row["MAPHIM"],
            "MaPhong": row["MAPHONG"],
            "NgayChieu": row["NGAYCHIEU"],
            "GioChieu": row["GIOCHIEU"],
        })
        progress("SuatChieu", i, len(rows))


def migrate_ve_xem_phim(oracle_config, orient_config, limit_ve):
    limit_clause = "" if limit_ve == 0 else f"FETCH FIRST {int(limit_ve)} ROWS ONLY"
    rows = oracle_select(oracle_config, f"""
        SELECT MaVe,
               MaSuatChieu,
               MaKH,
               MaNV,
               TO_CHAR(NgayBan, 'YYYY-MM-DD HH24:MI:SS') AS NgayBan,
               SoGhe,
               GiaVe
        FROM VE_XEM_PHIM
        ORDER BY MaVe
        {limit_clause}
    """)
    print(f"Migrate VE_XEM_PHIM -> VeXemPhim: {len(rows)} dong")
    for i, row in enumerate(rows, start=1):
        upsert_vertex(orient_config, "VeXemPhim", "MaVe", row["MAVE"], {
            "MaVe": row["MAVE"],
            "MaSuatChieu": row["MASUATCHIEU"],
            "MaKH": row["MAKH"],
            "MaNV": row["MANV"],
            "NgayBan": row["NGAYBAN"],
            "SoGhe": row["SOGHE"],
            "GiaVe": row["GIAVE"],
        })
        progress("VeXemPhim", i, len(rows))


def recreate_edges(oracle_config, orient_config, limit_ve):
    print("Xoa edge cu...")
    for edge in ["ThuocVung", "CoPhong", "LamViecTai", "ToChucSuat", "ChieuPhim", "ThuocSuat", "MuaVe", "BanVe"]:
        delete_edges(orient_config, edge)

    print("Tao edge ThuocVung...")
    for row in oracle_select(oracle_config, "SELECT MaRap, MaVung FROM RAP"):
        create_edge(orient_config, "ThuocVung", "Rap", f"MaRap = {row['MARAP']}", "VungMien", f"MaVung = {row['MAVUNG']}")

    print("Tao edge CoPhong...")
    for row in oracle_select(oracle_config, "SELECT MaPhong, MaRap FROM PHONG_CHIEU"):
        create_edge(orient_config, "CoPhong", "Rap", f"MaRap = {row['MARAP']}", "PhongChieu", f"MaPhong = {row['MAPHONG']}")

    print("Tao edge LamViecTai...")
    for row in oracle_select(oracle_config, "SELECT MaNV, MaRap FROM NHAN_VIEN"):
        create_edge(orient_config, "LamViecTai", "NhanVien", f"MaNV = {row['MANV']}", "Rap", f"MaRap = {row['MARAP']}")

    print("Tao edge ToChucSuat va ChieuPhim...")
    for row in oracle_select(oracle_config, "SELECT MaSuatChieu, MaPhong, MaPhim FROM SUAT_CHIEU"):
        create_edge(orient_config, "ToChucSuat", "PhongChieu", f"MaPhong = {row['MAPHONG']}", "SuatChieu", f"MaSuatChieu = {row['MASUATCHIEU']}")
        create_edge(orient_config, "ChieuPhim", "SuatChieu", f"MaSuatChieu = {row['MASUATCHIEU']}", "Phim", f"MaPhim = {row['MAPHIM']}")

    limit_clause = "" if limit_ve == 0 else f"FETCH FIRST {int(limit_ve)} ROWS ONLY"
    ticket_rows = oracle_select(oracle_config, f"""
        SELECT MaVe, MaSuatChieu, MaKH, MaNV
        FROM VE_XEM_PHIM
        ORDER BY MaVe
        {limit_clause}
    """)
    print(f"Tao edge cho VeXemPhim: {len(ticket_rows)} ve")
    for i, row in enumerate(ticket_rows, start=1):
        create_edge(orient_config, "ThuocSuat", "VeXemPhim", f"MaVe = {row['MAVE']}", "SuatChieu", f"MaSuatChieu = {row['MASUATCHIEU']}")
        create_edge(orient_config, "MuaVe", "KhachHang", f"MaKH = {row['MAKH']}", "VeXemPhim", f"MaVe = {row['MAVE']}")
        create_edge(orient_config, "BanVe", "NhanVien", f"MaNV = {row['MANV']}", "VeXemPhim", f"MaVe = {row['MAVE']}")
        progress("Edge VeXemPhim", i, len(ticket_rows))


def validate(orient_config):
    print("\nKiem tra ket qua migration:")
    checks = [
        "SELECT COUNT(*) AS total FROM VungMien",
        "SELECT COUNT(*) AS total FROM Rap",
        "SELECT COUNT(*) AS total FROM PhongChieu",
        "SELECT COUNT(*) AS total FROM Phim",
        "SELECT COUNT(*) AS total FROM NhanVien",
        "SELECT COUNT(*) AS total FROM KhachHang",
        "SELECT COUNT(*) AS total FROM SuatChieu",
        "SELECT COUNT(*) AS total FROM VeXemPhim",
        "SELECT COUNT(*) AS total FROM ThuocSuat",
        "SELECT COUNT(*) AS total FROM MuaVe",
        "SELECT COUNT(*) AS total FROM BanVe",
    ]
    for sql in checks:
        result = orient_sql(orient_config, sql)
        print(sql, "=>", result)


def main():
    args = parse_args()
    oracle_config = {
        "user": args.oracle_user,
        "password": args.oracle_password,
        "dsn": args.oracle_dsn,
    }
    orient_config = {
        "host": args.orient_host,
        "port": args.orient_port,
        "db": args.orient_db,
        "user": args.orient_user,
        "password": args.orient_password,
    }

    print("Bat dau migration Oracle CGV_NORTH -> OrientDB CGV_NORTH_fi")
    migrate_vung_mien(oracle_config, orient_config)
    migrate_rap(oracle_config, orient_config)
    migrate_phong_chieu(oracle_config, orient_config)
    migrate_phim(oracle_config, orient_config)
    migrate_nhan_vien(oracle_config, orient_config)
    migrate_khach_hang(oracle_config, orient_config)
    migrate_suat_chieu(oracle_config, orient_config)
    migrate_ve_xem_phim(oracle_config, orient_config, args.limit_ve)

    if not args.skip_edges:
        recreate_edges(oracle_config, orient_config, args.limit_ve)

    validate(orient_config)
    print("Hoan thanh migration.")


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print("LOI MIGRATION:", exc, file=sys.stderr)
        raise
