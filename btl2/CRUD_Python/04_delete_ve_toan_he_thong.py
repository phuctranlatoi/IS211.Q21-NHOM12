from cgv_crud_common import orientdb_command, print_rows, query_ticket_all_sites
from cgv_crud_config import DEMO_TICKET, SITES


def main():
    ma_ve = DEMO_TICKET["MaVe"]

    print(f"DELETE - Xóa vé {ma_ve} trên toàn hệ thống nếu tồn tại")

    for site in SITES.values():
        try:
            orientdb_command(site, f"DELETE EDGE ThuocSuat WHERE out IN (SELECT FROM VeXemPhim WHERE MaVe = {ma_ve}) OR in IN (SELECT FROM VeXemPhim WHERE MaVe = {ma_ve})")
            orientdb_command(site, f"DELETE EDGE MuaVe WHERE out IN (SELECT FROM VeXemPhim WHERE MaVe = {ma_ve}) OR in IN (SELECT FROM VeXemPhim WHERE MaVe = {ma_ve})")
            orientdb_command(site, f"DELETE EDGE BanVe WHERE out IN (SELECT FROM VeXemPhim WHERE MaVe = {ma_ve}) OR in IN (SELECT FROM VeXemPhim WHERE MaVe = {ma_ve})")
            orientdb_command(site, f"DELETE VERTEX VeXemPhim WHERE MaVe = {ma_ve}")
            print(f"OK - Da xoa tren {site['label']}")
        except RuntimeError as exc:
            print(f"BO QUA - {site['label']}: {str(exc).split(chr(10) + 'SQL:')[0]}")

    rows = query_ticket_all_sites(ma_ve)
    print_rows("Kết quả sau DELETE", rows)


if __name__ == "__main__":
    main()
