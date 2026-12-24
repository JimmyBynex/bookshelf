#!/usr/bin/env python3
"""Slice a full-bleed 3:2 unfolded book jacket (back | spine | front) into front.jpg, spine.jpg, back.jpg."""
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BOOKS_PATH = ROOT / "data" / "books.json"

def get_dims(path):
    res = subprocess.run(
        ["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height", "-of", "csv=p=0", str(path)],
        capture_output=True, text=True, check=True
    )
    w, h = map(int, res.stdout.strip().split(","))
    return w, h

def slice_one(book_id: int, jacket_src: Path):
    books = json.loads(BOOKS_PATH.read_text(encoding="utf-8"))
    book = next(b for b in books if b["id"] == book_id)
    slug = book["slug"]
    out_dir = ROOT / "assets" / "covers" / slug
    out_dir.mkdir(parents=True, exist_ok=True)

    w, h = get_dims(jacket_src)
    if w < h * 1.25:
        raise ValueError(f"Refusing to slice non-3:2 image ({w}x{h}): {jacket_src}")
    # 0%..46.5% back | 46.5%..53.5% spine | 53.5%..100% front
    back_w = int(round(w * 0.465))
    spine_x = back_w
    spine_w = int(round(w * 0.070))
    front_x = spine_x + spine_w
    front_w = w - front_x

    # Trim 2px vertical bleed safely
    y = 2
    ch = h - 4

    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", str(jacket_src), "-vf", f"crop={back_w}:{ch}:0:{y}", "-q:v", "2", str(out_dir / "back.jpg")], check=True)
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", str(jacket_src), "-vf", f"crop={spine_w}:{ch}:{spine_x}:{y}", "-q:v", "2", str(out_dir / "spine.jpg")], check=True)
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", str(jacket_src), "-vf", f"crop={front_w}:{ch}:{front_x}:{y}", "-q:v", "2", str(out_dir / "front.jpg")], check=True)
    # Also save front_raw.jpg = front.jpg so color extraction uses the clean front
    subprocess.run(["cp", str(out_dir / "front.jpg"), str(out_dir / "front_raw.jpg")], check=True)
    subprocess.run(["cp", str(jacket_src), str(out_dir / "jacket_spread.jpg")], check=True)

    book["front"] = f"../assets/covers/{slug}/front.jpg"
    book["spine"] = f"../assets/covers/{slug}/spine.jpg"
    book["back"] = f"../assets/covers/{slug}/back.jpg"
    BOOKS_PATH.write_text(json.dumps(books, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"[SLICED #{book_id:02d}] {slug} ({w}x{h}) -> back={back_w}, spine={spine_w}, front={front_w}")

if __name__ == "__main__":
    # Usage: slice_jacket.py <id> <jacket_path> [<id> <jacket_path> ...]
    args = sys.argv[1:]
    for i in range(0, len(args), 2):
        slice_one(int(args[i]), Path(args[i + 1]))
