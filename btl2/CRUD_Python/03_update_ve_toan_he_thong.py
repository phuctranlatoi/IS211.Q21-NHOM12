from cgv_crud_common import orientdb_command, print_rows, query_ticket_all_sites
from cgv_crud_config import DEMO_TICKET, SITES


def main():
    ma_ve = DEMO_TICKET["MaVe"]
    so_ghe_moi = "Z04"
    gia_ve_moi = 150000

    print(f"UPDATE - Cập nhật vé {ma_ve} trên các chi nhánh nếu tồn tại")
    sql = f"UPDATE VeXemPhim SET SoGhe = '{so_ghe_moi}', GiaVe = {gia_ve_moi} WHERE MaVe = {ma_ve}"

    for site in SITES.values():
        try:
            orientdb_command(site, sql)
            print(f"OK - Da cap nhat tren {site['label']}")
        except RuntimeError as exc:
            print(f"BO QUA - {site['label']}: {str(exc).split(chr(10) + 'SQL:')[0]}")

    rows = query_ticket_all_sites(ma_ve)
    print_rows("Kết quả sau UPDATE", rows)


if __name__ == "__main__":
    main()
