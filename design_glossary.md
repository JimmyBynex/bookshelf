# UI/UX 显性知识与提示词复盘笔记

> 整理自本次参考 `stripe.press` × `The Type` 的实战迭代：把你凭直觉发现的好设计，翻译成行业通用的 **UI/UX 专业术语** 与 **可直接复用的提示词**。

---

## 一、布局与对齐（Layout & Alignment）

| 你的直觉表达 | 专业术语（显性知识） | 大白话原理 | 常用英文提示词 |
| :--- | :--- | :--- | :--- |
| 一打开直接看书架，别放废话首屏 | **内容即入口 / 渐进式披露** | 推门就见展品，信息按点击一层层展开，减少干扰 | `Content-First Hero`, `Progressive Disclosure` |
| 左边展台大、右边文字窄，比例怎么控 | **非对称双栏网格** | 近似黄金比例的 60:40 分栏，视觉焦点放宽、阅读栏控宽防累眼 | `60/40 asymmetric split layout` |
| 左侧标题要居中、和书本上下对上 | **共享中轴线对齐** | 标题、书本、展台三点共一条垂直中心线，像博物馆展柜 | `Shared vertical center-axis alignment` |
| 书顶贴近甚至微压大标题才大气 | **破格叠压（出框张力）** | 让主体稍微越过容器边缘或贴近标题底线，打破呆板格子感 | `Editorial overlap`, `Breaking the frame` |
| 右边上下能滑，但别出现丑滚动条 | **隐形滚动（无铬滚动）** | 隐藏系统滚动条但保留滚轮滑动，保持杂志版面纯粹 | `Chromeless / hidden-scrollbar scrolling` |

---

## 二、动效与交互（Motion & UX）

| 你的直觉表达 | 专业术语（显性知识） | 大白话原理 | 常用英文提示词 |
| :--- | :--- | :--- | :--- |
| 由书本引导丝滑过渡到详情页 | **共享元素过渡 / FLIP 动画** | 同一个元素跨状态无缝位移；工程上只动 `transform`/`opacity` 才能 60fps 不卡 | `Shared element transition`, `GPU-only FLIP animation` |
| 背景先从书背后拉起左移，右边慢一拍展开 | **错峰编排** | 动作分节拍（先搭台 → 再让位 → 后上文），眼睛每次只追一个焦点 | `Choreographed motion`, `Staggered reveal` |
| 顶部标题一整条平移、还留邻书残影 | **空间连续性** | 把两页当同一条书架上的“推拉镜头”，而非跳去割裂的新网页 | `Spatial continuity`, `Edge-faded continuous title ribbon` |

---

## 三、色彩与排印（Color & Typography）

| 你的直觉表达 | 专业术语（显性知识） | 大白话原理 | 常用英文提示词 |
| :--- | :--- | :--- | :--- |
| 书的小点缀色做大背景，书的大底色做字色 | **主辅色角色反转** | 把封面 10% 强调色放大成 90% 页面底色，90% 封面底色缩成 10% 字色；既和谐又让书封跳出来 | `Color role inversion`, `Figure-ground color swap` |
| 详情页背景和字体加起来只用两种主色 | **严格双色系统** | 全页只用 1 底色 + 1 字色（次要信息只调透明度），绝不掺第三色 | `Strict duotone palette` |
| 标题太小不够大气、右侧三块层级不清 | **大落差字号阶梯** | 主标题做到正文的 3 倍左右（如 50~80px vs 18px），一眼分清主次 | `High-contrast editorial type scale (3x ratio)` |
| 清晰自然、不像 AI 拼贴、不要多余符号 | **瑞士国际主义风格 / 去装饰化** | 砍掉 `[ ]`、`+ +`、卡片套卡片等“AI 模板套路”，纯靠原生黑体、18px/1.7 行高和留白撑质感 | `Swiss typographic style`, `Zero ornamental chrome`, `Native CJK sans-serif` |
| 极简页面里放一块古典油画，反差更好看 | **肌理反差 / 冷暖微反差** | 极简理性骨架（直线、纯色、粗黑体）配感性有机油画笔触 + 暖底配一点灰蓝冷雾，视觉张力翻倍 | `Texture contrast (geometric vs. painterly)`, `Subtle warm-cool temperature contrast` |
| 50 本书每本配不同油画，怎么做到既有随机惊喜又整体统一？ | **受控随机 + 滤镜归一化** | 底层池从大都会博物馆等 CC0 公版名画库按主题随机抽选局部（制造艺术惊喜），再统一叠加「低饱和 + 微降对比 + 轻纸纹」滤镜把 50 张画拉回同一视觉体系，不抢 3D 书封主角 | `Curated CC0 fine-art backdrop`, `Controlled randomness`, `Unified tonal grading` |

| 书架不要首尾循环，明确有第一本和最后一本 | **有界线性导航（Bounded Linear Navigation）** | 像真书架从第 1 本排到第 50 本，到头就是留白、按钮变灰（边界反馈 Boundary Feedback），让读者始终有「进度感」和「坐标感」，不会转晕迷路 | `Bounded linear carousel`, `Non-looping rail`, `Disabled boundary state` |
| 顶部那根细线从列表页原封不动带进详情页 | **持久化界面骨架（Persistent Chrome）+ 空间锚点（Spatial Anchor）** | 像画廊墙上贯通所有展厅的同一根挂画轨：画面换色、内容切换时它纹丝不动，靠它稳住眼睛，过渡才不觉得「跳转断层」 | `Persistent top hairline`, `Shared structural chrome`, `Spatial continuity` |
| 详情页左侧油画顶边和右侧第一根分割线严格水平齐平 | **水平基准线对齐（Horizontal Datum / Cross-Column Alignment）** | 像杂志跨页排版用尺子拉出的一条隐形水平线：左右两栏内容完全不同（一边看画一边读字），但顶边落在同一高度上，整页瞬间显得克制、有建筑秩序感 | `Horizontal datum line`, `Cross-column top alignment`, `Editorial hairline rule` |
| 1px 极细线划分信息区块，不画重边框 | **极细分割线（Hairline Rule / Swiss Grid Divider）** | 瑞士平面设计最爱用的 1px 细线（低透明度，不抢戏）：像书页里的细横线，既把「头部导航 / 书名 / 推荐 / 解读」切得干干净净，又保持透气轻盈 | `1px hairline divider`, `Swiss editorial grid`, `Subtle ink-tinted rule` |
| 随机名画直接贴在彩色专色页上色温打架，怎么融为一体？ | **环境光釉色融合（Ambient Color Glaze）** | 像把油画挂进刷了金色/绯红/深蓝墙漆的展厅：先压低原画饱和度留住笔触与光影，再用 `mix-blend-mode: color` 轻罩一层页面主色环境光，画面立刻和整页融成一体 | `Ambient color glaze`, `Tonal harmonization`, `mix-blend-mode: color` |
| 顶部书名要左右贯通到屏边、去掉生硬斜杠，并在详情页保持同步 | **全宽连续标题轨道（Full-Bleed Continuous Title Rail）+ 上标索引分隔（Superscript Index Separator）** | 像影展墙上的通长导视带：全量书名排在同一条长轨上用边缘渐隐（Edge Fade Mask）自然淡出，用等宽小号上标数字取代 `/` 做节奏留白，切页时整条轨道平滑位移 | `Full-bleed continuous title rail`, `Edge-fade mask`, `Tabular superscript index separator` |
| 主辅色反转时文字别偷懒全用纯白，要跟封面真实双色走且清晰可读 | **彩色油墨双色系（Chromatic Ink Duotone）+ WCAG AA 对比度约束** | 真正的双色印刷（如 Risograph）不只改背景色，字色同样从封面里取（金底黑字、红底黄字、蓝底黄字），同时用 WCAG AA（≥ 4.5:1）守住可读性底线 | `Chromatic non-white ink`, `Color-role-inversion duotone`, `WCAG AA contrast >= 4.5:1` |
| 展台背景画不要带黑框白边，卡片本身也不要描边 | **无边框满出血（Frameless Full-Bleed）** | 印刷行业把画面裁到超出纸边叫「出血」，网页里指把原图外框彻底裁净并去掉容器 1px 描边，让画面直接裸贴在版面上最显高级 | `Frameless full-bleed crop`, `Borderless image container`, `Zero scan-margin bleed` |


---

## 八、交互动效编排与退场节奏（Motion Choreography & Easing）

| 你说的感觉（大白话） | 专业术语（中/英） | 生活类比 / 为什么高级 | 以后给 AI 的精准提示词 |
| :--- | :--- | :--- | :--- |
| 书架和详情页的标题在一条水平线上滑过去，不上下跳 | **共享轴线过渡（Shared-Axis Transition）** | 像轨道上的推拉门，只沿 X 轴滑行、Y 轴锁定 0 像素位移，眼睛不用重新找焦点 | `Shared horizontal Y-axis rail`, `Zero vertical jump`, `Pure X-axis translation` |
| 其他 51 本书不是突然消失，而是向下沉落；返回时从下面升起 | **错峰波浪沉降 / 升起（Staggered Wave Drop & Rise）** | 像剧院升降舞台，配角按距离远近依次退下幕底、再依次升回，给主角腾出绝对焦点 | `Staggered wave descent/ascent`, `Distance-based transition-delay`, `Vertical off-screen clearance` |
| 进场分三拍：先退配角 → 再移主角+拉油画 → 最后出详情 | **分拍动效编排（Choreographed Multi-Beat / Phased Motion）** | 像交响乐分声部进场，避免所有元素同时乱飞造成「视觉噪音」，眼睛能按主次顺序接收信息 | `Phased multi-beat choreography`, `Sequential motion staging`, `Wait-until-settled content reveal` |
| 油画自下而上像拉开帘子一样缓慢出现，不横飞 | **遮罩拉幕展开（Clip-Path Curtain Reveal）** | 像画廊的卷轴幕布在原地缓缓升起，克制而有仪式感，比整块飞入更稳重 | `Bottom-to-top clip-path curtain reveal`, `In-place mask unveil` |
| 退出时油画和右侧同步收净，书和标题才动 | **同步退场 + 非对称倒带（Synchronized Retract / Asymmetric Reversal）** | 退场不是机械把进场倒放一遍，而是把装饰层（油画+文案）先打包收干，再让主体归位 | `Synchronized curtain & content retract`, `Asymmetric exit choreography`, `Hold hero until overlays clear` |
| 右侧退场时要「先慢后快」利落收走 | **先慢后快加速曲线（Ease-In Acceleration Curve）** | 像把书推回抽屉：起步稳稳发力、离开视野时利落加速，区别于进场的「先快后慢（Ease-Out）」 | `Ease-in exit curve (cubic-bezier(0.58, 0, 0.86, 0.24))`, `Accelerating dismissal` |
| 只有在详情页完全落稳后才能 360° 拖书，书架页绝不误触 | **状态机交互门禁（State-Gated Interaction Lock）** | 像电梯运行中锁门、停稳才开门，防止过渡中途误触发拖拽把 3D 姿态拖坏 | `State-gated pointer lock`, `Enable 360° drag only in settled state` |

---

## 九、书架直接操纵与物理手感（Direct Manipulation & Tactile Scrubbing）

| 你说的感觉（大白话） | 专业术语（中/英） | 生活类比 / 为什么高级 | 以后给 AI 的精准提示词 |
| :--- | :--- | :--- | :--- |
| 用鼠标直接按住左右划书，跟手又带惯性吸附 | **直接操纵 + 惯性档位吸附（Direct Manipulation / Drag-to-Scrub + Momentum Snap）** | 像用手直接拨动实体书架或老式收音机旋钮，划得快就顺着惯性多走几本，松手自动稳稳落进卡槽 | `Drag-to-scrub carousel`, `Inertial throw with snap-to-detent` |
| 拖到第 1 本或最后 1 本继续拉，有轻微弹性回弹 | **边缘橡皮筋阻尼（Boundary Rubber-Banding / Overscroll Elasticity）** | 像 iOS 列表拉到底时的弹性阻尼，温柔告诉你“到头了”，而不是死硬撞墙 | `Boundary rubber-banding`, `Elastic overscroll damping` |
| 拖动书的时候不会误触打开详情，轻点才会打开 | **点击与拖拽消歧（Click-vs-Drag Disambiguation Threshold）** | 设定 6px 死区：微小手抖算点击，超过阈值才进入拖拽并拦截松手时的残余 click | `Click-vs-drag disambiguation (6px threshold)`, `Suppress trailing click after drag` |
| 触控板双指横划或滚轮也能顺滑翻书 | **横向滚轮映射（Wheel-to-Index Mapping）** | 把垂直滚轮和双指横滑都映射为书架横向翻页，同时屏蔽浏览器自带的横划后退 | `Map wheel deltaX/deltaY to horizontal index stepping`, `overscroll-behavior-x: none` |
| 详情页滚到顶部或底部尽头，再多滑一点自然切到上一本 / 下一本 | **边缘过滑翻页 / 连续阅读流（Edge Overscroll Paging / Pull-to-Advance / Continuous Editorial Flow）** | 像翻一本杂志：看完一篇到底再推一下，就顺着同一页舞台滑进下一篇，不用先退回目录 | `Edge overscroll paging`, `Pull-to-advance at scroll boundary`, `In-place adjacent item transition` |
| 刚冲到底部时不会立刻误翻，停顿后再推才蓄力切书 | **边缘防误触阻尼 + 过滑阈值（Edge Dwell Guard & Overscroll Resistance Threshold）** | 像安全门先有一段缓冲阻力，吸收掉触控板惯性余波，并配一根蓄力细线提示进度，避免没看完就跳走 | `Edge dwell guard`, `Overscroll resistance threshold with progress hairline`, `Post-switch inertia cooldown` |
| 书架页和详情页全程保持同一本书的主题背景色和文字色，进出不跳黑 | **跨视图主题色持久化 / 情境驱动动态配色（Cross-View Theme Persistence / Ambient Color Continuity）** | 像走进同一间展厅再走近看画：房间灯光和墙色始终跟着当前展品走，不会退一步就突然关灯变黑 | `Cross-view theme persistence`, `Ambient color continuity across shelf and detail` |
| 详情页往下滚时，上一本先向上清场留白，下一本作为一整块全宽色页带着油画、3D 书和文字从下往上推起，中间可停住且顶栏标题自动避让 | **全幅色块推幕切换 + 滚动清场编排（Full-Bleed Rising Sheet Curtain & Pre-Clearance Choreography）** | 像翻一本巨幅艺术画册：上一页的画先利落退出腾出干净底色，下一页一整张不同底色的纸带着新画、新书、新字从底边整齐推上来，绝不挤在一个框里打架 | `Full-bleed rising sheet curtain`, `Horizontal color seam wipe`, `Pre-clear outgoing stage before incoming sheet`, `Hide title rail during mid-seam travel` |

---

## 十、总纲：如何一句话精准描述 Stripe Press 这种“高级设计感”

| 你感受到的气质（大白话） | 核心设计体系术语（中/英） | 一句话看懂背后逻辑 | 以后给 AI 的总控提示词 |
| :--- | :--- | :--- | :--- |
| 每本书整屏换色但一点不花哨，像一本精装书的环衬 | **编辑部色块系统 / 情境专色主题（Editorial Color-Blocking & Context-Driven Theming）** | 用实体出版物思维做网页：一本书 = 一套主辅双色 + 纸纹质感，整屏铺色、绝不滥用渐变或多余装饰色 | `Editorial color-blocking`, `Context-driven duotone theming with tactile paper grain` |
| 动效不炫技但特别“顺、稳、有分寸”，绝不乱飞 | **建筑感物理编排（Architectural Motion Choreography）** | 所有位移都遵守真实物理轨道（横滑是书架、纵推是纸页、进出必先清场），靠**时间差与减速曲线**营造高级感，而不是靠花哨特效 | `Architectural motion choreography`, `Physical sheet & rail metaphor`, `Spatial pre-clearance, zero overlapping clutter` |
| 整体合起来的高级感（总风格名） | **瑞士编辑部极简 × 策展式触感交互（Swiss Editorial Minimalism + Curatorial Tactile UI）** | 用极克制的网格和留白做底子，再把全部情绪预算花在“书的质感、专色对比、精准动效节奏”这三件事上 | `Swiss editorial minimalism with curatorial tactile motion (Stripe Press aesthetic)` |

---

## 十一、Stripe Press 底层物理动效原理（实测拆解）

| 你感受到的手感（大白话） | 专业术语（中/英） | Stripe Press 真实做法 / 为什么丝滑又不卡 | 以后给 AI 的精准提示词 |
| :--- | :--- | :--- | :--- |
| 滚动本身极快不粘滞，但 3D 书跟着有一种带重量的丝滑惯性 | **原生滚动 + 解耦二阶弹簧阻尼跟随（Native Scroll + Decoupled Spring-Damper Follower）** | **绝不劫持降速滚轮**！正文走 100% 原生极速滚动，只有 3D 书通过 `stiffness / exp(-damping·dt)` 物理弹簧独立追随目标姿态 | `100% native scroll speed`, `Decoupled 2nd-order exponential spring-damper follower for 3D book` |
| 滚快时书本会顺着惯性轻微晃动倾斜，停下后稳稳回正 | **速度驱动次级动效（Velocity-Driven Secondary Motion）** | 实时采样滚动速度 `scrollVelocity` 叠加到书的俯仰/侧倾角上，赋予书本真实空气阻力和物理动感 | `Scroll-velocity reactive pitch & roll tilt`, `Secondary physics motion` |
| 退书时先仰躺再飞走、起书时先带着近平行角度升进画框再立起 | **错相曲线解耦（Phase-Offset / Split-Curve Choreography: Rotate-Before-Exit & Rise-Before-Straighten）** | 把「位移曲线」和「旋转曲线」拆开错峰：起书时位移先到、旋转延后，确保大幅近水平（82°）翻身正好发生在画框中央肉眼最清晰的位置 | `Split position & rotation curves`, `Rise-before-straighten from near-flat 82° pitch`, `Cinematic 1050px perspective` |
| 快速滑过两本书交界处，书完全不跳帧、不抖动 | **C¹ 连续动量交接（C¹ Continuous Spring-State Handoff）** | 切书瞬间把副书弹簧此刻的**位置、角度和速度**整包继承给主书，空中无缝接力零顿挫 | `C1 continuous position & velocity spring handoff`, `Zero-jitter boundary swap` |
| 顶部标题绝不卡在“半透明/切一半”的残缺中间态，要么完全显示、要么完全隐去 | **阈值触发二值状态切换（Threshold-Triggered Binary State / Self-Completing Transition）** | 舞台画面（画、书、色块）适合跟手停在中间态，但**标题与导航信息层**必须可读完整——一过阈值就自主跑完完整进出过渡，绝不悬停在半截 | `Threshold-triggered binary state for chrome/title`, `Self-completing transition (never stuck half-visible)` |

---

## 十二、本轮实战速查卡（业内真正常用短词 + 直接复制给 AI）

| 场景 | 真正常用词 | 大白话是什么 | 下次直接这样对 AI 说 |
| :--- | :--- | :--- | :--- |
| 滚动过程中也能抓住 3D 书自由旋转 | **可打断交互 / 叠加变换（Interruptible Interaction / Additive Transform）** | 动画正在跑的时候不锁死用户操作，把你手动拖的角度直接“叠加”在滚动动画上 | “滚动过渡中不要锁死交互，支持随时抓住 3D 书旋转，把手动旋转做成叠加偏移（Additive Offset）。” |
| 书架页斜上方打光、书脚向左下拖出平行长影 | **平行光投影（Directional Cast Shadow）** | 固定一个斜上方光源，每本书底部同角度拖出渐变长影，书缝留光 | “用斜右上方平行光打光，给每本书从底边往左下方投出平行的渐变长投影，书脊缝隙透出细光。” |
| 正文极速滚动，但 3D 书丝滑跟手且停下不颤 | **临界阻尼弹簧（Critically Damped Spring）** | 正文保持浏览器原生滚动，3D 书用“刚好不回弹的弹簧”追随目标角度 | “正文保持原生滚动别降速，3D 书用 Critically Damped Spring 跟随，既丝滑又绝不回弹抖动。” |
| 油画和书可停在中间态，但标题绝不卡在半截 | **滚动驱动 vs 阈值触发（Scroll-Linked vs Scroll-Triggered）** | 前者像拉拉链（停哪算哪），后者像按开关（过线就自动播完） | “油画和 3D 书做 Scroll-Linked 跟手停在中间态，但顶部标题做 Scroll-Triggered 开关式过渡，绝不卡半透明。” |
| 退回书架时底色和字色不断层 | **共享主题色（Persistent Theming）** | 书架和详情页共用同一套当前书籍的双色变量，进出不闪黑 | “书架页和详情页共用同一套动态主题色变量，切页时底色和文字色保持连续不跳黑。” |

---

## 十三、移动端响应式与手势编排实战复盘（第 4 关新增）

| 我们在移动端解决的问题 | 真实行业术语 | 一句话大白话 | 下次直接这样对 AI 说 |
|---|---|---|---|
| 3D 书拖完松手按手速顺势转再停下，且拖出窗口不锁死 | **惯性衰减（Momentum Decay）+ 全局指针释放** | 采样松手瞬时角速度做指数摩擦减速；监听 `window` 的 `pointerup`/`blur` + `e.buttons` 兜底防卡死 | “3D 旋转加 Momentum Decay 松手惯性滑行，拖拽释放绑在 `window` 并监听 `blur`/`lostpointercapture` 防锁死。” |
| 手机端标题、书架、箭头不要分散贴边，要聚成一个视觉整体 | **亲密性编组（Visual Proximity）+ 相对锚定** | 标题和箭头不写死贴顶/贴底，而是相对书架顶边和底边定位，不管手机高矮都紧凑成组 | “用 Visual Proximity 编组，标题和翻页箭头相对书架上下边动态定位，别分散贴死屏幕上下边。” |
| 手机不要加多余方框按钮，保持和整站一致的出版克制感 | **无框排版控件（Borderless Typographic Controls）+ 隐形热区** | 视觉上只留纯字符箭头，但按钮盒模型保持 `40×36px` 触控面积，好看又好点 | “去掉按钮边框，只保留纯文字箭头，但给足 40×36px 触控热区。” |
| 桌面左右双栏 → 手机上下堆叠，但复用同一套 3D 共享元素与 6 拍连续流 | **单一引擎响应降维（Unified Engine Reflow）** | 不写两套页面，通过 CSS Grid 改上下排 + 一个 `baseDy` 纵向偏移量，双端共享同一套 3D 物理和推幕引擎 | “桌面和手机共用同一套 3D 共享元素与推幕引擎，小屏断点下只改布局为上下堆叠并加纵向位移基准。” |
| 手机点进详情先看 `65dvh` 大画幅油画+书+标题，往下滑再全屏读正文 | **首屏露头（Above-the-Fold Peek）+ 滚动收起展台** | 正文容器顶部留 `65dvh` 透明视窗，首屏只露书和标题；向下滚时油画与 3D 书随滚动上收，让出全屏阅读 | “手机详情首屏用 65dvh 放主视觉、底部仅露标题（Peek）；下滑正文时主视觉随滚动上收，释放全屏阅读。” |
| 手机上「摸书 360° 旋转」与「滑正文滚屏」不互相打架 | **手势隔离（Touch-Action / Gesture Disambiguation）** | 书本模型设 `touch-action: none` 专吃 3D 拖转，正文区设 `touch-action: pan-y` 专吃原生竖滑，书滑出视野即关闭点击拦截 | “用 `touch-action` 做手势隔离：3D 模型区 `none` 负责旋转，正文区 `pan-y` 负责原生滚动。” |


---

## 十四、WebGL 升级、画廊色彩材质与零乱晃书架实战复盘（第 5 关新增）

### 1. 色彩与材质系统（怎么告别「廉价塑料感 / 荧光感」）

| 实际效果（大白话） | 专业术语（中/英） | 背后的道理（生活类比） | 下次直接这样对 AI 说 |
| :--- | :--- | :--- | :--- |
| 书架页统一用安静暖米白纸墙，点进详情页才切到每本书的专属低饱和色 | **中性画廊基底 + 单品低饱和专色（Neutral Gallery Canvas + Per-Item Muted Editorial Ground）** | 美术馆展厅的白墙安静不抢戏，书封面自己就是色彩主角；走进单幅作品的独立展间（详情页）再换低饱和哑光墙色 | “书架页用 Stripe 同款暖米白画廊纸色 `#E8E7E0`，详情页再切每本书专属低饱和美术馆色（饱和度控制在 15%–35%）。” |
| 整页底色不是平平的数码纯色，而是像有细微颗粒的手工棉纸 | **全局纸张微颗粒叠层（Tiled Archival Paper Grain Overlay）** | 用一次性离屏 Canvas 生成 128×128 极细噪点平铺，比 SVG 滤镜轻 10 倍，一秒去掉数码塑料感 | “用 128×128 离屏 Canvas 一次性生成细颗粒纸纹平铺在背景层，不要用卡顿的 SVG `feTurbulence`。” |
| 书表面像真实的哑光特种纸/布面精装，不再反塑料白光也不像荧光灯管 | **高粗糙度哑光 PBR + 亚麻微凹凸 + 压痕 AO（Matte PBR + Linen Bump Map + Hinge Groove AO）** | 去掉高光反射（`metalness: 0, roughness: 0.93`）和边缘发光（`sheen`），加上布纹凹凸法线和装订压痕暗槽（AO），再配 **中性色调映射（Neutral Tone Mapping）** 压住白纸不过曝 | “书本材质用轻量 `MeshStandardMaterial`（`roughness: 0.93, metalness: 0`），不要 `sheen` 和高反光；配亚麻纸纹 `bumpMap` + 书脊压痕 `aoMap` + `NeutralToneMapping` 防白纸发荧光。” |

### 2. 书架排列与空间几何（为什么看着比例舒服、不畸变）

| 实际效果（大白话） | 专业术语（中/英） | 背后的道理（生活类比） | 下次直接这样对 AI 说 |
| :--- | :--- | :--- | :--- |
| 每本书的竖排字和出版社圆标都不变胖、不变扁 | **素材原生比例锁定（Aspect-Ratio Fidelity）** | 实测实拍素材比例（封面 `1.44:1`、书脊 `9:1`）直接决定 3D 盒子的宽高厚，绝不为了显厚硬拉宽贴图 | “3D 书本宽高厚严格按素材实测比例（封面 `1.44:1`、书脊 `9:1`）建模，不要拉伸书脊贴图。” |
| 左右两边的书不发胖变形，主角书和旁书上下基线齐整 | **长焦画廊镜头（Telephoto Perspective, FOV 22°）** | 就像拍静物画册用中长焦镜头而不是广角手机镜头，消除边缘透视夸张畸变 | “Three.js 透视相机用 `FOV 22°` 长焦感镜头，减少两侧书本的广角透视畸变。” |
| 所有站立书脊齐平在前沿，主角书微微向前浮出一截且背后投出真实柔影 | **前沿齐平对齐 + Z 轴前浮 + VSM 高斯软阴影（Front-Plane Flush Alignment + Z-Axis Elevation + VSM Soft Wall Shadow）** | 站立书按半深度往后退（`-halfDepth`）让书脊齐平 `Z=0`；主角书前浮 `+0.20`；用真实 3D **VSM 软阴影**打在书后隐形背景墙上，前浮的书阴影自然比旁书更低更柔 | “所有站立书前沿齐平在 `Z=0`，主角书前浮一点；弃用假贴片黑影，用 Three.js `VSMShadowMap` 投真实软阴影在书后隐形接影墙上，详情页接影墙裁切在油画框内绝不溢边。” |
| 旁书清晰独立成册、主角书两侧留出大气展台空间 | **紧疏节奏编组（Rhythmic Shelf Spacing）** | 站立书保持均匀立体呼吸缝（桌面 `0.068` / 手机 `0.036`），主角书左右给足对称展台留白（桌面 `0.42` / 手机 `0.22`） | “站立书之间留清晰 3D 纵深缝，主角书左右给更大对称展台留白，桌面一屏约 6+1+6 本、手机 2+1+2 本。” |

### 3. 书架滑动与进退场交互（为什么稳、不撞、不机械）

| 实际效果（大白话） | 专业术语（中/英） | 背后的道理（生活类比） | 下次直接这样对 AI 说 |
| :--- | :--- | :--- | :--- |
| 翻书时左右两排旁书纹丝不动、匀速滑过，不再忽宽忽窄乱晃 | **恒定总宽滑轨（Constant-Sum Slot Rail）** | 让「正在合上的书 + 正在展开的书」的槽位总宽在任意瞬间都是常数，彻底消除旋转投影膨胀造成的整排“呼吸乱晃” | “书架翻页用恒定总宽线性槽位（Constant-Sum Slot Rail），保证周围旁书全程零横向膨胀漂移。” |
| 翻书全程任意角度相邻两本书绝不互相穿模咬角 | **镜像先后转角编排（Mirror-Symmetric Staggered Turn）** | 前半程旧书先利落合拢归位，后半程新书再顺势展开，左右划完全对称且 0°–90° 零 3D 碰撞 | “翻书转角做前半程合旧书、后半程开新书的镜像对称曲线，保证 0°–90° 全程 3D 零碰撞。” |
| 点进详情时旁书顺滑沉出、返回时像波浪一样柔滑浮起落位、零生硬刹车 | **解耦多轨道时间轴 + 长尾三次贝塞尔（Decoupled Multi-Track Timelines + Long-Tail Cubic-Bezier）** | 旁书下沉（`520ms cubic-bezier(0.32,0,0.24,1)`）、主角进退场（`820/760ms`）、旁书回归（`720ms cubic-bezier(0.22,1,0.36,1)`）各走独立时钟，后 65% 时间轻柔减速收尾 | “进退详情拆成旁书下沉、主角位移、旁书回归三条独立时间轴，回归和主角位移用 `cubic-bezier(0.22, 1, 0.36, 1)` 长尾减速，绝不共用线性进度条截断。” |

### 4. 双端响应式差异与 WebGL 工程化（从 CSS 3D 升级到 Three.js 后变了什么）

| 维度 | 桌面端（1440px） | 移动端（390px） | 背后专业术语 / 给 AI 的表述 |
| :--- | :--- | :--- | :--- |
| **书架构图** | 约 `6 + 1 + 6` 横排；顶部大书名轨道、底部四角锚定（左 `[ ▶ ] 书名`、右 `[ ← ] 08/52 [ → ]`） | 紧密 `2 + 1 + 2` 横排；`[ ← ] 03/52 [ → ]` 居中悬于书底柔影池；左下 `[ ▶ ] 书名` 角落锚定 | **同引擎响应重构（Unified Engine Reflow）+ 角落锚定（Corner Anchoring）** |
| **详情页结构** | `60/40` 左右非对称双栏；标题锁在左侧油画**正上方居中**；左侧展台滚轮穿透驱动右侧正文 | 上下大画幅流（`65svh` 顶部油画+3D书 + 下方全屏正文）；进详情后顶栏左键变为 `← 返回书架` | **大画幅首屏露头（Above-the-Fold Peek）+ 原生纵向连续流** |
| **手势与旋转** | 左侧展台鼠标拖转 360° + 惯性衰减，窗口级事件兜底防拖出锁死 | **触摸方向意图锁（Touch Axis Disambiguation）**：竖滑 100% 放行 iOS 原生惯性滚动，仅摸到书且横滑时锁入 360° 旋转 | “移动端用触摸方向意图锁，竖滑交还 Safari 原生滚动，横滑才接管 3D 旋转。” |
| **CSS 3D → WebGL 本质变化** | 从 52 个 DOM 拼纸盒（吃 127MB 显存、频繁重排）换成**单一全屏 Three.js WebGL 画布 + 硬件 Scissor 双通道分界** | 手机端彻底摆脱 WebKit `preserve-3d` 掉帧闪屏，稳定 60fps；配合**离屏解码（`img.decode()`）+ 分帧限流上传（每帧最多 2 张贴图）+ 空闲懒构建 52 篇详情 DOM** 实现首屏秒开 | “单一 Three.js WebGL Canvas + Scissor 双通道切书 + `img.decode()` 离屏解码 + 分帧上传贴图 + 空闲懒构建详情 DOM。” |
| **防「改 A 坏 B」** | 一条命令 `bash scripts/verify.sh` 自动跑真实浏览器 15 项硬指标体检 | 同步覆盖双端零报错、左侧封面/右侧书背已加载、翻书 0 碰撞、旁书 `0.0000` 漂移、标题居中误差 `<1.5px` | **自动化防回归校验（Automated Regression Check）** |

---

## 十五、上线打磨期 6 个高频体验问题术语速查（第 6 关收官总结）

| 你刚才遇到的真实问题 | 问题的专业叫法 | 解决方案的专业叫法 | 以后直接这样对 AI / 工程师说 |
| :--- | :--- | :--- | :--- |
| 刚打开网页要等半天、有的图滑一下才出来 | **请求瀑布流（Request Waterfall）+ 缓存失效（Cache Busting）** | **关键资源预加载（`<link rel="preload">`）+ 固定版本 HTTP 缓存** | “消除请求瀑布流，首屏关键资源放 `<head>` 里 `<link rel='preload'>` 并行抢跑，数据接口用固定版本号走缓存，不要加 `Date.now()`。” |
| 首屏图还没下完就先露出一堆光秃秃的纯色块，再零散蹦出来 | **贴图弹出 / 漏白闪烁（Texture Pop-in）** | **整批就绪后编排亮相（Batch-Ready Reveal / Staggered Assemble）** | “首屏做 Batch-Ready Reveal：等当前屏可见元素原图全部解码齐备，再用柔和的波浪错峰动画一次性亮相，别把未贴图的色块提前露出来。” |
| 懒加载跟不上猛甩，但一开始全量下又会抢首屏网速 | **懒加载欠载（Lazy-Load Underflow）** | **首屏优先 + 后台全量高并发预热 + 显卡分帧上传（Priority Prewarm + Frame-Budgeted GPU Upload）** | “首屏优先加载，首屏就绪后立刻开 16 路 HTTP/2 并发由近及远预热全量素材，同时保持每帧限流上传 GPU 纹理，做到全量秒齐又不掉帧。” |
| 左右移动时，屏幕最边缘的两本书不断闪出/闪没 | **视口边缘弹出 / 剔除闪烁（Viewport Edge Pop-in / Culling Pop）** | **连续坐标视口安全缓冲区（Continuous Viewport Overscan）** | “不要按索引 `±N` 硬切显隐，用连续坐标加 Viewport Overscan 缓冲区——元素必须走到屏幕外多出 2 倍宽度才隐藏，提前在幕后加载好贴图。” |
| 宽屏塞进太多书，或者把书放大后顶到标题、上下留白不平衡 | **纵横比溢出（Aspect-Ratio Overflow）+ 导航遮挡（Chrome Overlap）** | **上下安全区居中（Safe-Area Framing）+ 宽高双约束自适应** | “实测顶部标题底边到底部栏顶边算出安全区，把主体严格居中锁在安全区高度内防挡标题，宽屏靠自适应间距控制每屏展示数量。” |
| 滑动不够跟手厚重、猛甩时中间的书夸张狂翻 | **输入延迟（Input Lag）+ 硬绑定机械感** | **1:1 `SmoothDamp` 跟手 + 五次最小加加速度落位（Quintic Minimum-Jerk）+ 单品独立弹簧与 `∑=1` 归一化空间预算** | “拖动 1:1 像素对齐 + `0.06s SmoothDamp`，松手用五次最小加加速度曲线无回弹落位；每个 item 独立阻尼弹簧且总展开权重归一化 `∑=1`，做到局部有惯性余韵、全局旁书零漂移。” |
