import base64
import json
import urllib.error
import urllib.request

from cgv_crud_config import SITES


def site_passwords(site):
    passwords = site.get("password_candidates") or [site["password"]]
    if site["password"] not in passwords:
        passwords = [site["password"]] + passwords
    return passwords


def orientdb_command(site, sql):
    url = f"http://{site['host']}:{site['port']}/command/{site['db']}/sql"
    last_unauthorized = None

    for password in site_passwords(site):
        token = base64.b64encode(f"{site['user']}:{password}".encode("utf-8")).decode("ascii")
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
            with urllib.request.urlopen(request, timeout=30) as response:
                return json.loads(response.read().decode("utf-8")).get("result", [])
        except urllib.error.HTTPError as exc:
            body = exc.read().decode("utf-8", errors="replace")
            if exc.code == 401:
                last_unauthorized = body
                continue
            raise RuntimeError(f"{site['label']} loi HTTP {exc.code}: {body}\nSQL: {sql}") from exc
        except urllib.error.URLError as exc:
            raise RuntimeError(f"Khong ket noi duoc {site['label']} tai {url}: {exc}") from exc

    tried = ", ".join(site_passwords(site))
    raise RuntimeError(
        f"{site['label']} loi HTTP 401: sai mat khau hoac user khong co quyen REST. "
        f"Da thu cac mat khau: {tried}. Phan hoi cuoi: {last_unauthorized}\nSQL: {sql}"
    )


def clean_record(record):
    return {
        key: value
        for key, value in record.items()
        if not key.startswith("@") and key not in {"in", "out"}
    }


def query_ticket_all_sites(ma_ve):
    sql = f"SELECT MaVe, MaSuatChieu, MaKH, MaNV, NgayBan, SoGhe, GiaVe FROM VeXemPhim WHERE MaVe = {ma_ve}"
    rows = []
    for site_code, site in SITES.items():
        try:
            result = orientdb_command(site, sql)
        except RuntimeError as exc:
            rows.append({
                "SITE": site_code,
                "CHI_NHANH": site["label"],
                "MaVe": ma_ve,
                "TRANG_THAI": "LOI_KET_NOI",
                "GHI_CHU": str(exc).split("\nSQL:")[0],
            })
            continue
        for row in result:
            clean = clean_record(row)
            clean["SITE"] = site_code
            clean["CHI_NHANH"] = site["label"]
            clean["TRANG_THAI"] = "TIM_THAY"
            clean["GHI_CHU"] = ""
            rows.append(clean)
    return rows


def delete_ticket_edges_and_vertex(site, ma_ve):
    orientdb_command(site, f"DELETE EDGE ThuocSuat WHERE out IN (SELECT FROM VeXemPhim WHERE MaVe = {ma_ve}) OR in IN (SELECT FROM VeXemPhim WHERE MaVe = {ma_ve})")
    orientdb_command(site, f"DELETE EDGE MuaVe WHERE out IN (SELECT FROM VeXemPhim WHERE MaVe = {ma_ve}) OR in IN (SELECT FROM VeXemPhim WHERE MaVe = {ma_ve})")
    orientdb_command(site, f"DELETE EDGE BanVe WHERE out IN (SELECT FROM VeXemPhim WHERE MaVe = {ma_ve}) OR in IN (SELECT FROM VeXemPhim WHERE MaVe = {ma_ve})")
    orientdb_command(site, f"DELETE VERTEX VeXemPhim WHERE MaVe = {ma_ve}")


def create_ticket_with_edges(site, ticket):
    delete_ticket_edges_and_vertex(site, ticket["MaVe"])
    orientdb_command(
        site,
        "CREATE VERTEX VeXemPhim SET "
        f"MaVe = {ticket['MaVe']}, "
        f"MaSuatChieu = {ticket['MaSuatChieu']}, "
        f"MaKH = {ticket['MaKH']}, "
        f"MaNV = {ticket['MaNV']}, "
        f"NgayBan = '{ticket['NgayBan']}', "
        f"SoGhe = '{ticket['SoGhe']}', "
        f"GiaVe = {ticket['GiaVe']}",
    )
    orientdb_command(site, f"CREATE EDGE ThuocSuat FROM (SELECT FROM VeXemPhim WHERE MaVe = {ticket['MaVe']}) TO (SELECT FROM SuatChieu WHERE MaSuatChieu = {ticket['MaSuatChieu']})")
    orientdb_command(site, f"CREATE EDGE MuaVe FROM (SELECT FROM KhachHang WHERE MaKH = {ticket['MaKH']}) TO (SELECT FROM VeXemPhim WHERE MaVe = {ticket['MaVe']})")
    orientdb_command(site, f"CREATE EDGE BanVe FROM (SELECT FROM NhanVien WHERE MaNV = {ticket['MaNV']}) TO (SELECT FROM VeXemPhim WHERE MaVe = {ticket['MaVe']})")


def query_demo_tickets_by_home_site(demo_tickets):
    rows = []
    for site_code, ticket in demo_tickets.items():
        for row in query_ticket_all_sites(ticket["MaVe"]):
            row["VE_DEMO_CUA_SITE"] = site_code
            rows.append(row)
    return rows


def print_rows(title, rows):
    print("\n" + "=" * 100)
    print(title)
    print("=" * 100)
    if not rows:
        print("Khong co du lieu.")
        return
    columns = ["SITE", "CHI_NHANH", "TRANG_THAI", "MaVe", "MaSuatChieu", "MaKH", "MaNV", "SoGhe", "GiaVe", "GHI_CHU"]
    widths = [max(len(col), *(len(str(row.get(col, ""))) for row in rows)) for col in columns]
    print(" | ".join(col.ljust(widths[index]) for index, col in enumerate(columns)))
    print("-+-".join("-" * width for width in widths))
    for row in rows:
        print(" | ".join(str(row.get(col, "")).ljust(widths[index]) for index, col in enumerate(columns)))
