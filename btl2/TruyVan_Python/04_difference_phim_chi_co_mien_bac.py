from cgv_ket_noi_chung import movie_set_by_site, print_set_result


SQL_MOVIES_WITH_TICKETS = (
    "SELECT DISTINCT TEN_PHIM FROM ("
    "MATCH {class:Phim, as:p}.in('ChieuPhim'){class:SuatChieu, as:sc}"
    ".in('ThuocSuat'){class:VeXemPhim, as:v} "
    "RETURN p.TenPhim AS TEN_PHIM)"
)


def main():
    print("Đề bài: Tìm các phim chỉ có phát sinh vé tại Miền Bắc, không xuất hiện ở Miền Nam và Miền Trung.")
    movie_sets = movie_set_by_site(SQL_MOVIES_WITH_TICKETS)
    result = movie_sets["MIEN_BAC"] - movie_sets["MIEN_NAM"] - movie_sets["MIEN_TRUNG"]
    print_set_result("Câu 4 - DIFFERENCE/EXCEPT: Phim chỉ phát sinh vé ở Miền Bắc", result)


if __name__ == "__main__":
    main()
