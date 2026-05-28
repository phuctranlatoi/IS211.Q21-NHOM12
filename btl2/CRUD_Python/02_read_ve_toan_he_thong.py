from cgv_crud_common import print_rows, query_ticket_all_sites
from cgv_crud_config import DEMO_TICKET


def main():
    ma_ve = DEMO_TICKET["MaVe"]
    rows = query_ticket_all_sites(ma_ve)
    print_rows(f"READ - Tìm vé {ma_ve} trên cả ba chi nhánh", rows)


if __name__ == "__main__":
    main()
