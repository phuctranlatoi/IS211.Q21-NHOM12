from collections import defaultdict

from cgv_ket_noi_chung import print_table, rows_from_all_sites


SQL_REVENUE_BY_MOVIE = (
    "SELECT TEN_PHIM, SUM(GIA_VE) AS DOANH_THU, COUNT(*) AS SO_VE "
    "FROM (MATCH {class:Phim, as:p}.in('ChieuPhim'){class:SuatChieu, as:sc}"
    ".in('ThuocSuat'){class:VeXemPhim, as:v} "
    "RETURN p.TenPhim AS TEN_PHIM, v.GiaVe AS GIA_VE) "
    "GROUP BY TEN_PHIM ORDER BY DOANH_THU DESC"
)


def main():
    print("Đề bài: Tổng hợp doanh thu theo phim trên cả ba chi nhánh bằng MATCH trên mô hình đồ thị.")
    rows = rows_from_all_sites(SQL_REVENUE_BY_MOVIE)
    aggregate = defaultdict(lambda: {"TEN_PHIM": "", "SO_VE": 0, "DOANH_THU": 0, "SO_CHI_NHANH": 0})
    seen_site = set()

    for row in rows:
        movie = row["TEN_PHIM"]
        aggregate[movie]["TEN_PHIM"] = movie
        aggregate[movie]["SO_VE"] += int(row.get("SO_VE") or 0)
        aggregate[movie]["DOANH_THU"] += int(row.get("DOANH_THU") or 0)
        marker = (movie, row["SITE"])
        if marker not in seen_site:
            aggregate[movie]["SO_CHI_NHANH"] += 1
            seen_site.add(marker)

    result = sorted(aggregate.values(), key=lambda row: row["DOANH_THU"], reverse=True)
    print_table(
        "Câu 8 - JOIN/MATCH + AGGREGATE: Top phim theo doanh thu toàn hệ thống",
        result,
        ["TEN_PHIM", "SO_VE", "DOANH_THU", "SO_CHI_NHANH"],
    )


if __name__ == "__main__":
    main()
