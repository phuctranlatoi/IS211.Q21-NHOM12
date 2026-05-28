from cgv_ket_noi_chung import movie_set_by_site, print_set_result


SQL_MOVIES_WITH_TICKETS = (
    "SELECT DISTINCT TEN_PHIM FROM ("
    "MATCH {class:Phim, as:p}.in('ChieuPhim'){class:SuatChieu, as:sc}"
    ".in('ThuocSuat'){class:VeXemPhim, as:v} "
    "RETURN p.TenPhim AS TEN_PHIM)"
)


def main():
    print("Đề bài: Lấy danh sách tất cả phim có phát sinh vé ở ít nhất một trong ba chi nhánh.")
    movie_sets = movie_set_by_site(SQL_MOVIES_WITH_TICKETS)
    result = set().union(*movie_sets.values())
    print_set_result("Câu 1 - UNION: Phim có bán vé ở ít nhất một chi nhánh", result)


if __name__ == "__main__":
    main()
