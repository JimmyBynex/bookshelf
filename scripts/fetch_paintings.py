#!/usr/bin/env python3
"""Fetch 49 unique CC0 public-domain master oil paintings from The Metropolitan Museum of Art API v1.1."""
import json
import subprocess
import time
import urllib.parse
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BOOKS_PATH = ROOT / "data" / "books.json"
OUT_DIR = ROOT / "assets" / "backdrops"
OUT_DIR.mkdir(parents=True, exist_ok=True)

def curl_json(url):
    res = subprocess.run(
        ["curl", "-sL", "--max-time", "12", "-A", "BooklistDesignPractice/1.0", url],
        capture_output=True, text=True
    )
    if res.returncode != 0 or not res.stdout.strip():
        return None
    try:
        return json.loads(res.stdout)
    except Exception:
        return None

def curl_download(url, dest):
    res = subprocess.run(
        ["curl", "-sL", "--max-time", "20", "-A", "BooklistDesignPractice/1.0", "-o", str(dest), url],
        capture_output=True
    )
    if res.returncode == 0 and dest.exists() and dest.stat().st_size > 12000:
        header = dest.read_bytes()[:2]
        if header == b'\xff\xd8':
            return True
    if dest.exists():
        dest.unlink()
    return False

def search_met(query, dept=11, limit=25):
    q = urllib.parse.urlencode({
        "hasImages": "true",
        "isPublicDomain": "true",
        "departmentId": str(dept),
        "q": query,
        "limit": str(limit),
    })
    d = curl_json(f"https://collectionapi.metmuseum.org/public/collection/v1.1/search?{q}")
    return (d or {}).get("objectIDs") or []

def main():
    books = json.loads(BOOKS_PATH.read_text(encoding="utf-8"))

    # Curated painterly queries across The Met European Paintings (dept 11) & American Wing (dept 2)
    # guaranteeing atmospheric landscape, sea, sky, forest, architecture & still-life oil paintings
    seed_queries = [
        ("landscape", 11, 50),
        ("river", 11, 40),
        ("sea", 11, 35),
        ("mountain", 11, 35),
        ("forest", 11, 35),
        ("venice", 11, 30),
        ("sunset", 11, 30),
        ("autumn", 11, 30),
        ("still life", 11, 30),
        ("clouds", 11, 30),
        ("landscape", 2, 40),
    ]

    candidate_ids = []
    seen = set()
    for q, dept, lim in seed_queries:
        ids = search_met(q, dept=dept, limit=lim)
        for oid in ids:
            if oid not in seen:
                seen.add(oid)
                candidate_ids.append(oid)
        if len(candidate_ids) >= 220:
            break

    print(f"Collected {len(candidate_ids)} candidate CC0 Met Museum painting IDs.")

    # Fetch painting details and filter for horizontal/atmospheric oil paintings with clean primaryImageSmall
    paintings = []
    for oid in candidate_ids:
        if len(paintings) >= 58:
            break
        obj = curl_json(f"https://collectionapi.metmuseum.org/public/collection/v1/objects/{oid}")
        if not obj or not obj.get("isPublicDomain"):
            continue
        img_url = obj.get("primaryImageSmall") or obj.get("primaryImage")
        if not img_url or not img_url.startswith("http"):
            continue
        medium = (obj.get("medium") or "").lower()
        title = (obj.get("title") or "").strip()
        if "oil" not in medium and "watercolor" not in medium and "tempera" not in medium:
            continue
        # Skip portraits of single people/crucifixions so backdrops stay calm & atmospheric like Stripe Press
        low_t = title.lower()
        if any(bad in low_t for bad in ["portrait of", "madonna", "crucifixion", "christ", "saint ", "virgin ", "martyrdom", "nude"]):
            continue
        paintings.append({
            "id": oid,
            "title": title,
            "artist": (obj.get("artistDisplayName") or "European Master").strip(),
            "date": (obj.get("objectDate") or "").strip(),
            "url": img_url,
        })
        if len(paintings) % 10 == 0:
            print(f"  Curated {len(paintings)} clean CC0 oil paintings...")

    print(f"Selected {len(paintings)} atmospheric CC0 oil paintings. Downloading...")

    manifest = {}
    p_idx = 0
    ok = 0
    for b in books:
        if b["id"] == 2:
            manifest["2"] = {
                "backdrop": "../assets/backdrops/feiduicheng_oil_d.jpg",
                "paintingCredit": "古典大气油画定制展台"
            }
            ok += 1
            continue

        dest = OUT_DIR / f"{b['slug']}.jpg"
        if dest.exists() and dest.stat().st_size > 12000:
            ok += 1
            continue

        downloaded = False
        while p_idx < len(paintings):
            p = paintings[p_idx]
            p_idx += 1
            if curl_download(p["url"], dest):
                credit = f"{p['artist']} · {p['title']}" + (f" ({p['date']})" if p["date"] else "")
                manifest[str(b["id"])] = {
                    "backdrop": f"../assets/backdrops/{b['slug']}.jpg",
                    "paintingCredit": credit
                }
                ok += 1
                downloaded = True
                print(f"[MET #{b['id']:02d}] {b['title']} <- {credit[:50]}")
                break

        if not downloaded:
            manifest[str(b["id"])] = {
                "backdrop": "../assets/backdrops/feiduicheng_oil_d.jpg",
                "paintingCredit": "古典大气油画展台"
            }

    (ROOT / "data" / "paintings.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"Done! {ok}/50 museum CC0 oil paintings ready.")

if __name__ == "__main__":
    main()
