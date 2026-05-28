SITES = {
    "MIEN_BAC": {
        "label": "Chi nhanh Mien Bac",
        "host": "localhost",
        "port": 2480,
        "db": "CGV_NORTH_FI",
        "user": "root",
        "password": "123456",
        "password_candidates": ["123456", "1234"],
    },
    "MIEN_NAM": {
        "label": "Chi nhanh Mien Nam",
        "host": "100.124.58.87",
        "port": 2480,
        "db": "CGV_SOUTH_fi",
        "user": "root",
        "password": "1234",
        "password_candidates": ["1234", "123456"],
    },
    "MIEN_TRUNG": {
        "label": "Chi nhanh Mien Trung",
        "host": "100.71.117.119",
        "port": 2480,
        "db": "CGV_CENTRAL_FI",
        "user": "root",
        "password": "123456",
        "password_candidates": ["123456", "1234"],
    },
}


# Moi chi nhanh co mot ve demo rieng de the hien CRUD phan tan tren 3 site.
DEMO_TICKETS = {
    "MIEN_BAC": {
        "MaVe": 99101,
        "MaSuatChieu": 101,
        "MaKH": 101,
        "MaNV": 103,
        "NgayBan": "2026-05-20 08:00:00",
        "SoGhe": "Z11",
        "GiaVe": 120000,
    },
    "MIEN_NAM": {
        "MaVe": 99201,
        "MaSuatChieu": 101,
        "MaKH": 101,
        "MaNV": 103,
        "NgayBan": "2026-05-20 10:00:00",
        "SoGhe": "Z21",
        "GiaVe": 130000,
    },
    "MIEN_TRUNG": {
        "MaVe": 99301,
        "MaSuatChieu": 101,
        "MaKH": 101,
        "MaNV": 103,
        "NgayBan": "2026-05-20 12:00:00",
        "SoGhe": "Z31",
        "GiaVe": 110000,
    },
}

# Giu lai de cac file cu khong bi loi import.
DEMO_SITE = "MIEN_NAM"
DEMO_TICKET = DEMO_TICKETS[DEMO_SITE]
