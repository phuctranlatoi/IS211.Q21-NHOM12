from cgv_ket_noi_chung import print_table, rows_from_all_sites


SQL_REVENUE_BY_SITE = "SELECT COUNT(*) AS SO_VE, SUM(GiaVe) AS DOANH_THU FROM VeXemPhim"


def main():
    print("Đề bài: Thống kê tổng số vé và tổng doanh thu của từng chi nhánh, sau đó tính tổng doanh thu toàn hệ thống.")
    rows = rows_from_all_sites(SQL_REVENUE_BY_SITE)
    total_ticket = sum(int(row.get("SO_VE") or 0) for row in rows)
    total_revenue = sum(int(row.get("DOANH_THU") or 0) for row in rows)
    rows.append(
        {
            "SITE": "TOAN_HE_THONG",
            "CHI_NHANH": "Toàn hệ thống",
            "SO_VE": total_ticket,
            "DOANH_THU": total_revenue,
        }
    )
    print_table(
        "Câu 6 - GROUP BY/TỔNG HỢP: Doanh thu từng chi nhánh và toàn hệ thống",
        rows,
        ["SITE", "CHI_NHANH", "SO_VE", "DOANH_THU"],
    )


if __name__ == "__main__":
    main()
