#!/usr/bin/env python3
"""Merge data/paintings.json into data/books.json and verify all 50 books have assets."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
books_path = ROOT / "data" / "books.json"
paintings_path = ROOT / "data" / "paintings.json"

books = json.loads(books_path.read_text(encoding="utf-8"))
paintings = json.loads(paintings_path.read_text(encoding="utf-8"))

missing_front = []
missing_backdrop = []
for b in books:
    p = paintings.get(str(b["id"]), {})
    if p.get("backdrop"):
        b["backdrop"] = p["backdrop"]
    if p.get("paintingCredit"):
        b["paintingCredit"] = p["paintingCredit"]

    front_file = (ROOT / "prototype" / b.get("front", "")).resolve()
    backdrop_file = (ROOT / "prototype" / b.get("backdrop", "")).resolve()
    if not front_file.exists():
        missing_front.append(b["id"])
    if not backdrop_file.exists():
        missing_backdrop.append(b["id"])

books_path.write_text(json.dumps(books, ensure_ascii=False, indent=2), encoding="utf-8")
print(f"Merged 50 books. Missing fronts: {missing_front}, Missing backdrops: {missing_backdrop}")
