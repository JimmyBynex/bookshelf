# Jason 推荐书架 · 52 本书单双端 3D 交互站

- **在线访问**：https://jimmybynex.github.io/bookshelf/
- **AI / LLM 接口**：[`llms.txt`](https://jimmybynex.github.io/bookshelf/llms.txt) · [`llms-full.txt`](https://jimmybynex.github.io/bookshelf/llms-full.txt) · [`catalog.json`](https://jimmybynex.github.io/bookshelf/catalog.json)

参考 `https://stripe.press/` 设计并实现的个人双端（桌面端 `1440px` + 移动端 `390px`）3D 交互读书网站，收录 52 本精选书目（源自 @杰森Jason 50 条书单，将《黑天鹅三部曲》拆分为 3 本独立书目）。

## 核心特性

- **真实三面 3D 书架与斜向投影**：52 本真实封面/书脊/封底贴图，支持鼠标/触控直接拖拽翻书（含边界橡皮筋与惯性档位吸附）、滚轮横滑与斜上方平行长投影。
- **一书一色主辅色反转（Color Role Inversion + Persistent Theming）**：全量 52 本通过 WCAG AA 对比度校验，书架与详情页跨视图共享动态主题色，切换零闪黑。
- **双端统一共享元素与 6 拍连续推幕引擎**：
  - 桌面端（左右双栏）与移动端（上下堆叠 `65dvh` 大画幅展台）共用同一套 3D 共享元素转场、临界阻尼弹簧与全屏专色推幕切书引擎；
  - 详情页支持 360° 自由拖转 + **Momentum Decay（物理惯性滑行）**，随时可按住截停、双击回正。
- **AI / LLM 原生可读接口**：内置 `/llms.txt`、`/llms-full.txt`、`/catalog.json` 三套结构化与纯文本接口。

## 目录结构

```text
.
├── index.html                  # 根入口（自动跳转至 ./prototype/）
├── prototype/index.html        # 双端（桌面 + 移动）完整交互网页
├── data/books.json             # 52 本书完整数据与双色主题
├── assets/                     # 52 本书三面贴图（covers）与大都会 CC0 油画展台（backdrops）
├── llms.txt                    # AI/Agent 站点阅读指南
├── llms-full.txt               # 52 本书全量纯净 Markdown
├── catalog.json                # 清洗后的公开标准 JSON 书目接口
├── jason_booklist/书单推荐.md   # 原始书单口播整理稿与勘误
├── design_glossary.md          # 13 章网页设计与动效实战术语手册
└── scripts/
    ├── dev_server.py           # 本地 UTF-8 + 禁缓存开发预览服务
    └── build_llm_endpoints.py  # 一键从 books.json 重新生成三大 LLM 接口
```

## 本地预览

```bash
python3 scripts/dev_server.py
```

打开浏览器访问：
- 书架主站：`http://localhost:8765/`（或 `http://localhost:8765/prototype/`）
- AI / LLM 接口：`http://localhost:8765/llms.txt`、`http://localhost:8765/llms-full.txt`、`http://localhost:8765/catalog.json`

修改 `data/books.json` 后可一键刷新三个 AI 接口：

```bash
python3 scripts/build_llm_endpoints.py
```

## 4 关设计实践进度

- [x] **第 1 关：解剖参考站（练眼力）** — 拆解 `stripe.press` 首页书架与书籍详情页核心结构。
- [x] **第 2 关：画自己的骨架（练结构）** — 在 Figma 完成排列展示与书籍详情两页信息架构。
- [x] **第 3 关：定视觉与 52 本桌面端定稿** — 52 本真实三面贴图、严格主辅色反转、环境光釉色满出血油画展台与三拍进退场编排。
- [x] **第 4 关：桌面端物理交互、390px 移动端适配与 AI 接口收官** — 书架拖拽/投影、6 拍连续推幕、360° 惯性转书、`390px` 移动端适配、双端 Corner Anchoring 统一与 `/llms.txt` 三大接口，完整实战术语沉淀于 [design_glossary.md](./design_glossary.md)。
