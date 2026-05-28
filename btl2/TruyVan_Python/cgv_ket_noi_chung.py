import base64
import json
import urllib.error
import urllib.request


# Sửa IP Tailscale, tên database, user và password đúng với 3 máy trước khi chạy.
# Port 2480 là cổng HTTP/REST API mặc định của OrientDB.
SITES = [
    {
        "site": "MIEN_BAC",
        "label": "Chi nhánh Miền Bắc",
        "host": "localhost",
        "port": 2480,
        "db": "CGV_NORTH_FI",
        "user": "root",
        "password": "123456",
    },
    {
        "site": "MIEN_NAM",
        "label": "Chi nhánh Miền Nam",
        "host": "100.124.58.87",
        "port": 2480,
        "db": "CGV_SOUTH_fi",
        "user": "root",
        "password": "1234",
    },
    {
        "site": "MIEN_TRUNG",
        "label": "Chi nhánh Miền Trung",
        "host": "100.71.117.119",
        "port": 2480,
        "db": "CGV_CENTRAL_FI",
        "user": "root",
        "password": "123456",
    },
]


def orientdb_command(site, sql):
    url = f"http://{site['host']}:{site['port']}/command/{site['db']}/sql"
    token = base64.b64encode(f"{site['user']}:{site['password']}".encode("utf-8")).decode("ascii")
    request = urllib.request.Request(
        url,
        data=sql.encode("utf-8"),
        method="POST",
        headers={
            "Authorization": f"Basic {token}",
            "Content-Type": "text/plain; charset=utf-8",
            "Accept": "application/json",
        },
    )
    try:
        with urllib.request.urlopen(request, timeout=20) as response:
            return json.loads(response.read().decode("utf-8")).get("result", [])
    except urllib.error.HTTPError as exc:
        body = exc.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"{site['label']} trả lỗi HTTP {exc.code}: {body}") from exc
    except urllib.error.URLError as exc:
        raise RuntimeError(f"Không kết nối được {site['label']} tại {url}: {exc}") from exc


def clean_record(record):
    return {
        key: value
        for key, value in record.items()
        if not key.startswith("@") and key not in {"in", "out"}
    }


def rows_from_site(site, sql):
    rows = []
    for row in orientdb_command(site, sql):
        clean = clean_record(row)
        clean["SITE"] = site["site"]
        clean["CHI_NHANH"] = site["label"]
        rows.append(clean)
    return rows


def rows_from_all_sites(sql):
    rows = []
    for site in SITES:
        rows.extend(rows_from_site(site, sql))
    return rows


def movie_set_by_site(sql_movies):
    result = {}
    for site in SITES:
        rows = orientdb_command(site, sql_movies)
        result[site["site"]] = {row.get("TEN_PHIM") for row in rows if row.get("TEN_PHIM")}
    return result


def print_set_result(title, values):
    print("\n" + "=" * 110)
    print(title)
    print("=" * 110)
    if not values:
        print("Không có dữ liệu.")
        return
    for index, value in enumerate(sorted(values), start=1):
        print(f"{index}. {value}")


def print_table(title, rows, columns, limit=None):
    print("\n" + "=" * 110)
    print(title)
    print("=" * 110)
    if limit is not None:
        rows = rows[:limit]
    if not rows:
        print("Không có dữ liệu.")
        return
    widths = [max(len(column), *(len(str(row.get(column, ""))) for row in rows)) for column in columns]
    print(" | ".join(column.ljust(widths[index]) for index, column in enumerate(columns)))
    print("-+-".join("-" * width for width in widths))
    for row in rows:
        print(" | ".join(str(row.get(column, "")).ljust(widths[index]) for index, column in enumerate(columns)))
