#!/usr/bin/env python3
"""
从 data/books.json 与书单源元信息自动清洗生成 Stripe Press 同款三大 AI/LLM 接口：
1. /llms.txt       —— 面向大模型与 Agent 的站点索引与阅读指南
2. /llms-full.txt  —— 52 本书完整纯文本 Markdown（零 HTML 噪声，省 Token）
3. /catalog.json   —— 清洗后的标准结构化书目 JSON（去除内部抓取字段）
"""

import json
from collections import OrderedDict
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BOOKS_JSON = ROOT / "data" / "books.json"
SITE_BASE = "https://jimmybynex.github.io/bookshelf"

SOURCE_VIDEO = (
    "https://www.douyin.com/user/"
    "MS4wLjABAAAATJX5oEerUYmVJZ7peIurePrk35tfTHZvb8FyNdWo9wnZLtmPi5tUV4DZja_IPVs2"
    "?from_tab_name=main&modal_id=7640158652757740851"
)


def norm_asset_path(p: str | None) -> str | None:
    if not p:
        return None
    return f"{SITE_BASE}/" + p.lstrip("./")


def main() -> None:
    raw_books = json.loads(BOOKS_JSON.read_text(encoding="utf-8"))
    raw_books.sort(key=lambda b: b["id"])

    # 按出现顺序归集 8 大主题分类
    categories_map: OrderedDict[str, list[dict]] = OrderedDict()
    clean_books: list[dict] = []

    for b in raw_books:
        cat = b.get("category") or "其他推荐"
        categories_map.setdefault(cat, []).append(b)

        points = [
            {"topic": k, "detail": v}
            for k, v in (b.get("geminiPoints") or [])
        ]

        clean_books.append({
            "id": b["id"],
            "slug": b["slug"],
            "url": f"{SITE_BASE}/prototype/?book={b['id']}",
            "title": b["title"],
            "originalTitle": b.get("originalTitle", ""),
            "author": b.get("author", ""),
            "isbn13": b.get("isbn", ""),
            "enIsbn13": b.get("enIsbn", ""),
            "category": cat,
            "jasonNote": b.get("jasonNote", ""),
            "summary": b.get("geminiSummary", ""),
            "keyPoints": points,
            "assets": {
                "front": norm_asset_path(b.get("front")),
                "spine": norm_asset_path(b.get("spine")),
                "back": norm_asset_path(b.get("back")),
                "backdrop": norm_asset_path(b.get("backdrop")),
                "paintingCredit": b.get("paintingCredit", ""),
            },
            "theme": b.get("theme", {}),
        })

    categories_summary = [
        {
            "name": cat,
            "count": len(items),
            "bookIds": [x["id"] for x in items],
            "titles": [x["title"] for x in items],
        }
        for cat, items in categories_map.items()
    ]

    # 1. 生成 /catalog.json
    catalog_payload = {
        "schemaVersion": "1.0",
        "generatedAt": date.today().isoformat(),
        "site": {
            "name": "Jason 推荐书架",
            "description": "杰森 Jason 推荐的 52 本精选书单双端 3D 交互展示站（原视频 50 条，《黑天鹅三部曲》已拆分为 3 本独立书目）。",
            "curator": "@杰森Jason（抖音号：71087320370）",
            "sourceVideo": SOURCE_VIDEO,
            "entryUrl": f"{SITE_BASE}/",
            "llmGuide": f"{SITE_BASE}/llms.txt",
            "llmFullText": f"{SITE_BASE}/llms-full.txt",
        },
        "totalBooks": len(clean_books),
        "categories": categories_summary,
        "books": clean_books,
    }
    (ROOT / "catalog.json").write_text(
        json.dumps(catalog_payload, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )

    # 2. 生成 /llms.txt（遵循 llmstxt.org 与 Stripe Press 结构）
    cat_lines = []
    for cat, items in categories_map.items():
        brief = "、".join(f"#{x['id']:02d}《{x['title']}》" for x in items)
        cat_lines.append(f"- **{cat}**（{len(items)} 本）：{brief}")

    llms_txt = f"""# Jason 推荐书架

> 杰森 Jason（@杰森Jason）推荐的 {len(clean_books)} 本精选书单双端 3D 交互书架。本文件用于帮助大模型与 AI Agent 无需渲染前端交互页面，直接高效读取全部书目、ISBN、作者原声推荐与结构化解读。

本站点采用客户端 3D CSS 书架与动态数据渲染（前端由 JavaScript 加载 `{SITE_BASE}/data/books.json`）。直接抓取前端静态 HTML 无法读取书目正文，请优先读取下方的结构化接口或全量纯文本文件。

## Catalog

- [catalog.json]({SITE_BASE}/catalog.json): 全部 {len(clean_books)} 本书的标准 JSON 清单——包含规范书名、英文原名、作者译者、ISBN-13、主题分类、Jason 推荐语、核心摘要、3 条关键看点、封面/书脊/油画素材路径与双色主题。推荐程序化查询从这里开始。
- [llms-full.txt]({SITE_BASE}/llms-full.txt): 本指南与全部 {len(clean_books)} 本书的完整纯文本 Markdown（零 HTML 标签噪声），适合一次性载入大模型上下文。
- [原始口播整理源稿]({SITE_BASE}/jason_booklist/书单推荐.md): 原视频 50 条手机屏幕原名、口播原意与勘误对照表。

## URL Shapes

- `{SITE_BASE}/` — 交互式 3D 书架首页（支持桌面端 1440px 与移动端 390px）。
- `{SITE_BASE}/prototype/?book=<id>` — 直接定位到第 `<id>` 本书（`1` 到 `{len(clean_books)}`）。

## Categories（按主题分类速查）

{chr(10).join(cat_lines)}

## Data Notes & Errata（数据说明与勘误）

- **书目总数说明**：原视频手机清单共 50 条，本站将第 1 条「黑天鹅三部曲」拆分为 `#01 黑天鹅`、`#02 随机漫步的傻瓜`、`#03 反脆弱` 三本独立书目，因此总计 **{len(clean_books)} 本**。
- **常见识别勘误**：`#05 反谷`（詹姆斯·C·斯科特 *Against the Grain*）非《反脆弱》；`#23 创新的两难` 与 `#24 创新者的窘境` 为克莱顿·克里斯坦森同一原著 *The Innovator's Dilemma* 的台版与陆版译名；`#40 未来简史` 实际作者为尤瓦尔·赫拉利（非凯文·凯利）。
- **来源信息**：策展人 @杰森Jason（抖音号 `71087320370`），原视频链接：{SOURCE_VIDEO}
"""
    (ROOT / "llms.txt").write_text(llms_txt.strip() + "\n", encoding="utf-8")

    # 3. 生成 /llms-full.txt（指南 + 52 本全量纯净 Markdown）
    book_blocks: list[str] = []
    for b in clean_books:
        meta_parts = [f"- **分类**：{b['category']}"]
        if b["originalTitle"]:
            meta_parts.append(f"- **原名**：*{b['originalTitle']}*")
        if b["author"]:
            meta_parts.append(f"- **作者**：{b['author']}")
        if b["isbn13"]:
            meta_parts.append(f"- **ISBN-13**：`{b['isbn13']}`")
        meta_parts.append(f"- **直达链接**：`{b['url']}`")

        pts_md = "\n".join(
            f"  - **{p['topic']}**：{p['detail']}" for p in b["keyPoints"]
        )
        block = [
            f"### #{b['id']:02d} 《{b['title']}》",
            "",
            "\n".join(meta_parts),
            "",
            f"**Jason 推荐**：{b['jasonNote']}",
            "",
            f"**核心解读**：{b['summary']}",
        ]
        if pts_md:
            block.append("")
            block.append(pts_md)
        if b["assets"]["paintingCredit"]:
            block.append("")
            block.append(f"*展台油画：{b['assets']['paintingCredit']}*")

        book_blocks.append("\n".join(block))

    llms_full = (
        llms_txt.strip()
        + "\n\n---\n\n## Full Booklist（52 本完整书目与解读）\n\n"
        + "\n\n---\n\n".join(book_blocks)
        + "\n"
    )
    (ROOT / "llms-full.txt").write_text(llms_full, encoding="utf-8")

    print(
        f"Generated successfully: "
        f"llms.txt ({len(llms_txt)} chars), "
        f"llms-full.txt ({len(llms_full)} chars), "
        f"catalog.json ({len(clean_books)} books)"
    )


if __name__ == "__main__":
    main()
