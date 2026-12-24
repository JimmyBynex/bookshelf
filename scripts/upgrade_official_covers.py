#!/usr/bin/env python3
"""Upgrade third-party Dangdang covers (which often have promo banners) to clean 8-digit self-operated official covers."""
import json
import re
import time
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BOOKS_PATH = ROOT / "data" / "books.json"
COVERS_DIR = ROOT / "assets" / "covers"
HEADERS = {
    "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0 Safari/537.36",
    "Accept-Language": "zh-CN,zh;q=0.9",
}

def fetch(url, timeout=12):
    req = urllib.request.Request(url, headers=HEADERS)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read()

def find_official_dangdang(query, core_title):
    q_enc = urllib.parse.quote(query.encode("gbk", errors="ignore"))
    html = fetch(f"https://search.dangdang.com/?key={q_enc}").decode("gbk", errors="ignore")
    cands = []
    for block in re.findall(r'<li[^>]*ddt-pit="\d+"[^>]*>(.*?)</li>', html, re.S)[:30]:
        pic_m = re.search(r'<a[^>]*class=["\']pic["\'][^>]*>(.*?)</a>', block, re.S)
        if not pic_m:
            continue
        pic = pic_m.group(0)
        pid_m = re.search(r'product\.dangdang\.com/(\d+)\.html', pic)
        title_m = re.search(r'title=["\']([^"\']+)["\']', pic)
        img_m = re.search(r'data-original=["\']([^"\']+)["\']', pic) or re.search(r'<img[^>]*src=["\']([^"\']+ddimg\.cn[^"\']+)["\']', pic)
        if not (pid_m and img_m):
            continue
        pid = pid_m.group(1)
        title = title_m.group(1).strip() if title_m else ""
        # Strictly prefer 8-digit official Dangdang self-operated book IDs (clean publisher covers, zero promo watermarks!)
        if len(pid) > 9:
            continue
        if any(b in title for b in ["套装", "全套", "任选", "全2册", "全3册", "全4册", "全5册", "全6册", "合集"]):
            continue
        # Must match at least 2 chars of the core title
        short = core_title.replace("，", "").replace(" ", "")[:4]
        if short[:2] not in title:
            continue
        u = img_m.group(1)
        if u.startswith("//"):
            u = "https:" + u
        hi = re.sub(r'_[bwxh]_', '_u_', u)
        score = (20 if short in title[:12] else 10) + (5 if len(pid) == 8 else 0)
        cands.append((score, pid, title, hi, u))

    cands.sort(key=lambda x: x[0], reverse=True)
    for _, pid, title, hi, u in cands[:3]:
        for url in [hi, u]:
            try:
                d = fetch(url)
                if len(d) > 4000 and d[:2] == b'\xff\xd8':
                    return pid, title, d
            except Exception:
                continue
    return None

def main():
    books = json.loads(BOOKS_PATH.read_text(encoding="utf-8"))
    upgraded = 0
    for b in books:
        if b["id"] == 2:
            continue
        pid = str(b.get("dangdangPid") or "")
        # Already an 8-digit official self-operated Dangdang ID? Skip!
        if pid and len(pid) <= 8:
            continue

        hit = None
        for q in [b["title"], b["searchQuery"]]:
            try:
                hit = find_official_dangdang(q, b["title"])
                if hit:
                    break
            except Exception:
                pass
            time.sleep(0.15)

        if hit:
            new_pid, title, data = hit
            dest = COVERS_DIR / b["slug"] / "front_raw.jpg"
            dest.write_bytes(data)
            b["dangdangPid"] = new_pid
            upgraded += 1
            print(f"[OFFICIAL #{b['id']:02d}] {b['title']} -> PID {new_pid} ({len(data)//1024}KB) {title[:26]}")
        else:
            print(f"[KEEP #{b['id']:02d}] {b['title']} (pid={pid or 'OL'})")
        time.sleep(0.2)

    BOOKS_PATH.write_text(json.dumps(books, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"Upgraded {upgraded} covers to clean 8-digit official self-operated editions!")

if __name__ == "__main__":
    main()
