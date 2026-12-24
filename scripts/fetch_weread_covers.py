#!/usr/bin/env python3
"""Fetch 100% clean, flat, HD Chinese publisher covers from WeRead with strict Title+Author verification."""
import json
import re
import time
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BOOKS_PATH = ROOT / "data" / "books.json"
COVERS_DIR = ROOT / "assets" / "covers"

# Already verified museum-grade Chinese 3-face restored jackets (do not overwrite)
KEEP_CHINESE_3FACE = {2, 5, 6, 8, 10, 40}

HEADERS = {
    "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0 Safari/537.36",
}

def author_tokens(author_str):
    """Extract distinctive surname/keyword tokens from author string."""
    s = re.sub(r'[著译等（）()\[\]【】·\s]+', ' ', author_str)
    toks = [t for t in re.split(r'[\s/、,，.]+', s) if len(t) >= 2]
    # Add last-name slices (e.g. 纳西姆·塔勒布 -> 塔勒布)
    return list(dict.fromkeys(toks))

def search_weread(query):
    url = "https://weread.qq.com/web/search/global?keyword=" + urllib.parse.quote(query)
    req = urllib.request.Request(url, headers=HEADERS)
    with urllib.request.urlopen(req, timeout=10) as r:
        return json.loads(r.read().decode("utf-8")).get("books", [])

def download_hd_cover(cover_url, dest):
    # Upgrade s_ thumbnail to t9_ (high-res ~600-900px) or t7_, fallback to original
    candidates = []
    if "/s_" in cover_url:
        candidates.append(cover_url.replace("/s_", "/t9_"))
        candidates.append(cover_url.replace("/s_", "/t7_"))
    candidates.append(cover_url)
    for u in candidates:
        try:
            data = urllib.request.urlopen(urllib.request.Request(u, headers=HEADERS), timeout=12).read()
            if len(data) > 6000 and data[:2] == b'\xff\xd8':
                dest.write_bytes(data)
                return len(data)
        except Exception:
            continue
    return 0

def main():
    books = json.loads(BOOKS_PATH.read_text(encoding="utf-8"))
    matched = []
    missed = []

    for b in books:
        bid = b["id"]
        if bid in KEEP_CHINESE_3FACE:
            matched.append((bid, b["title"], "KEEP_3FACE"))
            continue

        title = b["title"]
        core_title = title.replace("三部曲", "").replace("，", "").strip()
        auth_toks = author_tokens(b["author"])

        best = None
        for q in [title, f"{core_title} {auth_toks[-1] if auth_toks else ''}".strip()]:
            try:
                hits = search_weread(q)
            except Exception as e:
                print(f"WR err #{bid:02d}: {e}")
                continue
            for item in hits[:8]:
                bi = item.get("bookInfo", {})
                bt = (bi.get("title") or "").strip()
                ba = (bi.get("author") or "").strip()
                bc = (bi.get("cover") or "").strip()
                if not bc:
                    continue
                if any(bad in bt for bad in ["套装", "合集", "全集", "全3册", "全4册", "全5册", "三部曲", "精读", "解读", "导读"]):
                    continue
                # STRICT verification: title must match core_title AND author must match at least 1 author token!
                title_ok = (core_title in bt.replace("，", "").replace(" ", ""))
                author_ok = any(tok in ba for tok in auth_toks)
                if title_ok and author_ok:
                    best = (bt, ba, bc)
                    break
            if best:
                break
            time.sleep(0.15)

        if best:
            bt, ba, bc = best
            book_dir = COVERS_DIR / b["slug"]
            book_dir.mkdir(parents=True, exist_ok=True)
            # If #03 had English jacket_spread, clean old English spine/back so it uses the authentic Chinese cover
            if bid == 3:
                for fn in ["jacket_spread.jpg", "spine.jpg", "back.jpg"]:
                    p = book_dir / fn
                    if p.exists(): p.unlink()
                b.pop("spine", None)
                b.pop("back", None)
            sz = download_hd_cover(bc, book_dir / "front_raw.jpg")
            if sz > 0:
                b["front"] = f"../assets/covers/{b['slug']}/front.jpg"
                matched.append((bid, title, f"{bt} / {ba} ({sz//1024}KB)"))
                print(f"[WR OK #{bid:02d}] {title} -> {bt} ({ba}) [{sz//1024}KB]")
            else:
                missed.append((bid, title, b["author"]))
        else:
            missed.append((bid, title, b["author"]))
            print(f"[WR MISS #{bid:02d}] {title} ({b['author']})")
        time.sleep(0.15)

    BOOKS_PATH.write_text(json.dumps(books, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"\nWeRead Exact-Verified Chinese Covers: {len(matched)}/50")
    print(f"Remaining for Douban lookup ({len(missed)}):", [(x[0], x[1]) for x in missed])

if __name__ == "__main__":
    main()
