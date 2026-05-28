from cgv_ket_noi_chung import movie_set_by_site, print_set_result


SQL_MOVIES_WITH_TICKETS = (
    "SELECT DISTINCT TEN_PHIM FROM ("
    "MATCH {class:Phim, as:p}.in('ChieuPhim'){class:SuatChieu, as:sc}"
    ".in('ThuocSuat'){class:VeXemPhim, as:v} "
    "RETURN p.TenPhim AS TEN_PHIM)"
)


def main():
    print("Đề bài: Tìm các phim chưa xuất hiện đồng đều ở cả ba chi nhánh.")
    movie_sets = movie_set_by_site(SQL_MOVIES_WITH_TICKETS)
    union_movies = set().union(*movie_sets.values())
    intersection_movies = set.intersection(*movie_sets.values())
    result = union_movies - intersection_movies
    print_set_result("Câu 5 - SYMMETRIC DIFFERENCE: Phim chưa đồng đều giữa ba chi nhánh", result)


if __name__ == "__main__":
    main()
