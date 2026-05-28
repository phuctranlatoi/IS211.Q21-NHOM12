from cgv_ket_noi_chung import print_table, rows_from_all_sites


SQL_TICKETS_DETAIL = (
    "SELECT MA_VE, NGAY_BAN, SO_GHE, GIA_VE, TEN_PHIM "
    "FROM (MATCH {class:VeXemPhim, as:v}.out('ThuocSuat'){class:SuatChieu, as:sc}"
    ".out('ChieuPhim'){class:Phim, as:p} "
    "RETURN v.MaVe AS MA_VE, v.NgayBan AS NGAY_BAN, v.SoGhe AS SO_GHE, "
    "v.GiaVe AS GIA_VE, p.TenPhim AS TEN_PHIM)"
)


def main():
    print("Đề bài: Gộp toàn bộ vé bán ra từ ba chi nhánh, giữ nguyên từng bản ghi vé và thông tin site.")
    rows = rows_from_all_sites(SQL_TICKETS_DETAIL)
    rows.sort(key=lambda row: (row["SITE"], int(row.get("MA_VE") or 0)))
    print_table(
        "Câu 2 - UNION ALL: Gộp toàn bộ vé bán ra từ ba chi nhánh",
        rows,
        ["SITE", "MA_VE", "NGAY_BAN", "SO_GHE", "GIA_VE", "TEN_PHIM"],
        limit=40,
    )


if __name__ == "__main__":
    main()
