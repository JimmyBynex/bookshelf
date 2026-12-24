#!/usr/bin/env python3
"""Batch-fetch real Chinese book covers from Dangdang (with Open Library fallback) for all 50 books."""
import json
import re
import time
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BOOKS_PATH = ROOT / "data" / "books.json"
COVERS_DIR = ROOT / "assets" / "covers"
COVERS_DIR.mkdir(parents=True, exist_ok=True)

HEADERS = {
    "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0 Safari/537.36",
    "Accept-Language": "zh-CN,zh;q=0.9",
}

def fetch_url(url, timeout=12):
    req = urllib.request.Request(url, headers=HEADERS)
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return resp.read()

def search_dangdang(query):
    try:
        q_encoded = urllib.parse.quote(query.encode("gbk", errors="ignore"))
    except Exception:
        q_encoded = urllib.parse.quote(query)
    url = f"https://search.dangdang.com/?key={q_encoded}"
    html = fetch_url(url, timeout=12).decode("gbk", errors="ignore")

    # Parse product items from search result list (supports both single and double quotes)
    items = []
    for block in re.findall(r'<li[^>]*ddt-pit="\d+"[^>]*>(.*?)</li>', html, re.S)[:15]:
        pic_m = re.search(r'<a[^>]*class=["\']pic["\'][^>]*>(.*?)</a>', block, re.S)
        if not pic_m:
            continue
        pic_tag = pic_m.group(0)
        pid_m = re.search(r'product\.dangdang\.com/(\d+)\.html', pic_tag)
        title_m = re.search(r'title=["\']([^"\']+)["\']', pic_tag)
        img_m = re.search(r'data-original=["\']([^"\']+)["\']', pic_tag) or re.search(r'<img[^>]*src=["\']([^"\']+ddimg\.cn[^"\']+)["\']', pic_tag)
        if not (pid_m and img_m):
            continue
        pid = pid_m.group(1)
        title = title_m.group(1).strip() if title_m else ""
        img_url = img_m.group(1)
        if img_url.startswith("//"):
            img_url = "https:" + img_url
        hi_url = re.sub(r'_[bwxh]_', '_u_', img_url)
        items.append({"pid": pid, "title": title, "img": hi_url, "fallback_img": img_url})

    if not items:
        return None

    # Score items: prefer non-bundle single books whose title starts with or contains the core book name
    core = query.split()[0]
    def score(it):
        t = it["title"]
        s = 0
        if core in t[:12]:
            s += 20
        elif core in t:
            s += 10
        if any(bad in t for bad in ["套装", "全套", "任选", "全2册", "全3册", "全4册", "全5册", "全6册", "合集"]):
            s -= 15
        if "中信" in t or "正版" in t:
            s += 2
        return s

    items.sort(key=score, reverse=True)
    return items[0]

def download_cover(url, fallback_url, dest):
    for u in [url, fallback_url]:
        if not u:
            continue
        try:
            data = fetch_url(u, timeout=14)
            if len(data) > 4000 and data[:2] == b'\xff\xd8':
                dest.write_bytes(data)
                return True
        except Exception:
            continue
    return False

def download_openlibrary(isbn, dest):
    if not isbn:
        return False
    clean = isbn.replace("-", "").strip()
    url = f"https://covers.openlibrary.org/b/isbn/{clean}-L.jpg"
    try:
        data = fetch_url(url, timeout=14)
        if len(data) > 4000 and data[:2] == b'\xff\xd8':
            dest.write_bytes(data)
            return True
    except Exception:
        pass
    return False

def main():
    books = json.loads(BOOKS_PATH.read_text(encoding="utf-8"))
    ok = 0
    for b in books:
        if b["id"] == 2:
            b["front"] = "../assets/covers/feiduicheng_zh/front.jpg"
            b["spine"] = "../assets/covers/feiduicheng_zh/spine.jpg"
            b["back"] = "../assets/covers/feiduicheng_zh/back.jpg"
            ok += 1
            continue

        book_dir = COVERS_DIR / b["slug"]
        book_dir.mkdir(parents=True, exist_ok=True)
        raw_path = book_dir / "front_raw.jpg"

        if raw_path.exists() and raw_path.stat().st_size > 4000:
            b["front"] = f"../assets/covers/{b['slug']}/front.jpg"
            ok += 1
            continue

        found = False
        # Try primary Chinese Dangdang search, then simplified title-only search
        for q in [b["searchQuery"], b["title"]]:
            try:
                hit = search_dangdang(q)
                if hit and download_cover(hit["img"], hit["fallback_img"], raw_path):
                    found = True
                    b["dangdangPid"] = hit["pid"]
                    print(f"[DD #{b['id']:02d}] {b['title']} -> {hit['title'][:28]} ({raw_path.stat().st_size//1024}KB)")
                    break
            except Exception as e:
                print(f"DD err #{b['id']:02d} ({q}): {e}")
            time.sleep(0.2)

        # Fallback: Open Library high-res cover via original English ISBN
        if not found and download_openlibrary(b.get("enIsbn", ""), raw_path):
            found = True
            print(f"[OL #{b['id']:02d}] {b['title']} -> OpenLibrary ({raw_path.stat().st_size//1024}KB)")

        if found:
            b["front"] = f"../assets/covers/{b['slug']}/front.jpg"
            ok += 1
        else:
            print(f"[MISS #{b['id']:02d}] {b['title']}")
        time.sleep(0.25)

    BOOKS_PATH.write_text(json.dumps(books, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"Done! {ok}/50 covers fetched.")

if __name__ == "__main__":
    main()
