from cgv_crud_common import orientdb_command, print_rows, query_ticket_all_sites
from cgv_crud_config import DEMO_SITE, DEMO_TICKET, SITES


def main():
    site = SITES[DEMO_SITE]
    v = DEMO_TICKET

    print(f"CREATE - Thêm vé {v['MaVe']} vào {site['label']}")

    orientdb_command(site, f"DELETE EDGE ThuocSuat WHERE out IN (SELECT FROM VeXemPhim WHERE MaVe = {v['MaVe']}) OR in IN (SELECT FROM VeXemPhim WHERE MaVe = {v['MaVe']})")
    orientdb_command(site, f"DELETE EDGE MuaVe WHERE out IN (SELECT FROM VeXemPhim WHERE MaVe = {v['MaVe']}) OR in IN (SELECT FROM VeXemPhim WHERE MaVe = {v['MaVe']})")
    orientdb_command(site, f"DELETE EDGE BanVe WHERE out IN (SELECT FROM VeXemPhim WHERE MaVe = {v['MaVe']}) OR in IN (SELECT FROM VeXemPhim WHERE MaVe = {v['MaVe']})")
    orientdb_command(site, f"DELETE VERTEX VeXemPhim WHERE MaVe = {v['MaVe']}")

    orientdb_command(
        site,
        "CREATE VERTEX VeXemPhim SET "
        f"MaVe = {v['MaVe']}, "
        f"MaSuatChieu = {v['MaSuatChieu']}, "
        f"MaKH = {v['MaKH']}, "
        f"MaNV = {v['MaNV']}, "
        f"NgayBan = '{v['NgayBan']}', "
        f"SoGhe = '{v['SoGhe']}', "
        f"GiaVe = {v['GiaVe']}",
    )
    orientdb_command(site, f"CREATE EDGE ThuocSuat FROM (SELECT FROM VeXemPhim WHERE MaVe = {v['MaVe']}) TO (SELECT FROM SuatChieu WHERE MaSuatChieu = {v['MaSuatChieu']})")
    orientdb_command(site, f"CREATE EDGE MuaVe FROM (SELECT FROM KhachHang WHERE MaKH = {v['MaKH']}) TO (SELECT FROM VeXemPhim WHERE MaVe = {v['MaVe']})")
    orientdb_command(site, f"CREATE EDGE BanVe FROM (SELECT FROM NhanVien WHERE MaNV = {v['MaNV']}) TO (SELECT FROM VeXemPhim WHERE MaVe = {v['MaVe']})")

    rows = query_ticket_all_sites(v["MaVe"])
    print_rows("Kết quả sau CREATE", rows)


if __name__ == "__main__":
    main()
