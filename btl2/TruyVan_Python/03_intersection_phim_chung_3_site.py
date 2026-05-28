from cgv_ket_noi_chung import movie_set_by_site, print_set_result


SQL_MOVIES_WITH_TICKETS = (
    "SELECT DISTINCT TEN_PHIM FROM ("
    "MATCH {class:Phim, as:p}.in('ChieuPhim'){class:SuatChieu, as:sc}"
    ".in('ThuocSuat'){class:VeXemPhim, as:v} "
    "RETURN p.TenPhim AS TEN_PHIM)"
)


def main():
    print("Đề bài: Tìm các phim có phát sinh vé đồng thời ở cả ba chi nhánh.")
    movie_sets = movie_set_by_site(SQL_MOVIES_WITH_TICKETS)
    result = set.intersection(*movie_sets.values())
    print_set_result("Câu 3 - INTERSECTION: Phim có bán vé ở cả ba chi nhánh", result)


if __name__ == "__main__":
    main()
