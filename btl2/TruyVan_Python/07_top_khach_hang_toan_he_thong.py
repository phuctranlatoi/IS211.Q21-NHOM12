from cgv_ket_noi_chung import print_table, rows_from_all_sites


SQL_CUSTOMERS_WITH_REVENUE = (
    "SELECT ID_KHACHHANG, NAME_KHACHHANG, REVENUE_KHACHHANG "
    "FROM (MATCH {class:KhachHang, as:kh}.out('MuaVe'){class:VeXemPhim, as:v} "
    "RETURN kh.MaKH AS ID_KHACHHANG, kh.HoTen AS NAME_KHACHHANG, "
    "SUM(v.GiaVe) AS REVENUE_KHACHHANG "
    "GROUP BY kh.MaKH, kh.HoTen) ORDER BY REVENUE_KHACHHANG DESC"
)


def main():
    threshold = 400000
    print(f"Đề bài: Tìm các khách hàng có doanh thu cao nhất toàn hệ thống. Từ {threshold:,} VNĐ trở lên được phân loại là Thanh vien tiem nang.")
    rows = rows_from_all_sites(SQL_CUSTOMERS_WITH_REVENUE)
    for row in rows:
        revenue = int(row.get("REVENUE_KHACHHANG") or 0)
        row["PHAN_LOAI"] = "Thanh vien tiem nang" if revenue >= threshold else "Vang lai"
    rows.sort(key=lambda row: int(row.get("REVENUE_KHACHHANG") or 0), reverse=True)
    print_table(
        "Câu 7 - TOP-N: Khách hàng có doanh thu cao nhất trên toàn hệ thống",
        rows,
        ["SITE", "ID_KHACHHANG", "NAME_KHACHHANG", "REVENUE_KHACHHANG", "PHAN_LOAI"],
        limit=20,
    )


if __name__ == "__main__":
    main()
