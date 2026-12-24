#!/usr/bin/env python3
"""Build structured 50-book catalog data/books.json from jason_booklist/书单推荐.md."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "data" / "books.json"
OUT.parent.mkdir(parents=True, exist_ok=True)

BOOKS = [
    {
        "id": 1,
        "slug": "01_black_swan",
        "title": "黑天鹅三部曲",
        "searchQuery": "黑天鹅 塔勒布 中信",
        "enIsbn": "9780812973815",
        "isbn": "978-7-5086-9846-5",
        "author": "纳西姆·尼古拉斯·塔勒布 著",
        "originalTitle": "The Black Swan / Fooled by Randomness / Antifragile",
        "category": "风险、不确定性与统计识破",
        "jasonNote": "讲烂了、讲了 100 次了，塔勒布写的书，《黑天鹅》等等几本，基本上都很值得看。",
        "geminiSummary": "塔勒布围绕「不确定性」构筑的现代思想三部曲（《随机漫步的傻瓜》《黑天鹅》《反脆弱》），彻底拆解了人类对平滑历史与正态分布的迷信，教会读者不仅抵御极端冲击，更在波动中获益。",
        "geminiPoints": [
            ["识别极端斯坦", "真正决定命运的往往不是平均数，而是极低概率却造成巨大冲击的黑天鹅事件。"],
            ["警惕幸存者偏差", "我们总把运气误认为实力，把事后编织的故事误认为因果规律。"],
            ["构建反脆弱结构", "用「杠铃策略」锁定下行风险、敞开上行收益，让混乱成为成长的养料。"]
        ],
        "paintingTheme": "stormy sea oil painting",
        "theme": {"ground": "#1E242B", "ink": "#EAE5DC"}
    },
    {
        "id": 2,
        "slug": "02_skin_in_the_game",
        "title": "非对称风险",
        "searchQuery": "非对称风险 塔勒布 中信",
        "enIsbn": "9780425284629",
        "isbn": "978-7-5086-9847-2",
        "author": "纳西姆·尼古拉斯·塔勒布 著 · 周洛华 译",
        "originalTitle": "Skin in the Game: Hidden Asymmetries in Daily Life",
        "category": "风险、不确定性与统计识破",
        "jasonNote": "这是塔勒布写的哲学性最好的一本，从根本上讲清楚了人为什么要合作、什么是代理人危机、为什么存在非对称性，还提到《汉谟拉比法典》等内容。",
        "geminiSummary": "作为塔勒布“不确定性系列”的思想收官之作，全书用一条锋利的铁律贯通商业、政治与日常决策：不要听信任何不用为自己建议承担代价的人。",
        "geminiPoints": [
            ["汉谟拉比法典的对称性", "建筑师盖的房子若倒塌致房主身亡，建筑师亦须偿命。这是人类最早消除“收益归己、风险归人”的制度设计。"],
            ["识别代理人危机", "当决策者只拿收益却不承担亏损时，系统必然滑向隐性脆弱。"],
            ["切肤之痛检验真理", "真正的理性不是纸上谈兵，而是敢于把自己押在桌面上接受现实筛选。"]
        ],
        "paintingTheme": "venetian twilight horizon oil",
        "theme": {"ground": "#9F3117", "ink": "#FAF5EB"},
        "customAssets": {
            "front": "../assets/covers/feiduicheng_zh/front.jpg",
            "spine": "../assets/covers/feiduicheng_zh/spine.jpg",
            "back": "../assets/covers/feiduicheng_zh/back.jpg",
            "backdrop": "../assets/backdrops/feiduicheng_oil_d.jpg"
        }
    },
    {
        "id": 3,
        "slug": "03_against_the_grain",
        "title": "反谷",
        "searchQuery": "反谷 早期国家的深层历史 斯科特",
        "enIsbn": "9780300182910",
        "isbn": "978-7-5228-0214-5",
        "author": "詹姆斯·C·斯科特 著 · 翁海贞 译",
        "originalTitle": "Against the Grain: A Deep History of the Earliest States",
        "category": "社会结构、反抗与政治哲学",
        "jasonNote": "之前讲过，关于人是如何被农业束缚、如何被谷物束缚、如何被可计算和可看见的东西束缚的。",
        "geminiSummary": "斯科特以人类学与考古学证据颠覆了“农业与国家必然代表进步”的传统叙事，揭示早期国家之所以独爱谷物，是因为谷物定时成熟、位于地表、极易被丈量与征税。",
        "geminiPoints": [
            ["谷物的可计算性", "相比根茎作物与渔猎采集，小麦和水稻最容易被国家统计、评估和征收。"],
            ["驯化的双向束缚", "人类驯化了谷物与牲畜，却也反过来被定居农耕、繁重劳役和传染病牢牢驯化。"],
            ["「蛮族」的黄金时代", "国家疆域之外的游牧与山地群体并非落后，而是主动逃避赋税与奴役的自由选择。"]
        ],
        "paintingTheme": "wheat field pastoral oil painting",
        "theme": {"ground": "#4A5138", "ink": "#F2EBDC"}
    },
    {
        "id": 4,
        "slug": "04_weapons_of_the_weak",
        "title": "弱者的武器",
        "searchQuery": "弱者的武器 斯科特",
        "enIsbn": "9780300036411",
        "isbn": "978-7-5447-2055-7",
        "author": "詹姆斯·C·斯科特 著 · 郑广怀 等译",
        "originalTitle": "Weapons of the Weak: Everyday Forms of Peasant Resistance",
        "category": "社会结构、反抗与政治哲学",
        "jasonNote": "教大家如何摸鱼、如何磨洋工来换取自己的自由。",
        "geminiSummary": "斯科特在马来西亚农村田野调查两年的经典之作，指出历史上最普遍的反抗并非轰轰烈烈的起义，而是日常的怠工、装糊涂、暗地讥讽与软性不合作。",
        "geminiPoints": [
            ["日常隐蔽反抗", "正面冲突代价过高，弱者会本能演化出磨洋工、假意顺从等低风险博弈策略。"],
            ["公开文本与隐藏文本", "舞台上维持礼貌服从，私下里却保留着清醒的批判与尊严。"],
            ["微小摩擦改变格局", "千万个体看似微不足道的软抵抗，长期累积足以令庞大的自上而下政策失效。"]
        ],
        "paintingTheme": "rural village forest oil painting",
        "theme": {"ground": "#6B452F", "ink": "#F6EDE2"}
    },
    {
        "id": 5,
        "slug": "05_why_greatness_cannot_be_planned",
        "title": "为什么伟大不能被计划",
        "searchQuery": "为什么伟大不能被计划 斯坦利",
        "enIsbn": "9783319155234",
        "isbn": "978-7-111-72364-6",
        "author": "肯尼斯·O·斯坦利 / 乔尔·雷曼 著",
        "originalTitle": "Why Greatness Cannot Be Planned: The Myth of the Objective",
        "category": "复杂科学、网络与系统指标",
        "jasonNote": "可以理解为对复杂科学启蒙的一本书，讲明白了为什么线性规划、分治法和第一性原理不可能带来涌现和复杂的结构。",
        "geminiSummary": "前 OpenAI 研究员通过演化计算实验证明了一个惊人悖论：越是死盯宏大目标做优化，越容易卡死在局部陷阱；真正伟大的突破往往诞生于放弃目标、追随“新奇性”的踏脚石。",
        "geminiPoints": [
            ["目标的欺骗性", "通往电脑的踏脚石是真空管而不是更快的算盘，直奔目标反而会错过关键拐点。"],
            ["新奇性搜索算法", "只奖励「有趣和新奇」而不设KPI的算法，反而在迷宫与图像生成中击败了目标导向算法。"],
            ["寻宝者思维", "在不确定的创新领域，保护好奇心与探索空间比严密路线图更有价值。"]
        ],
        "paintingTheme": "mountain mist path oil painting",
        "theme": {"ground": "#23425E", "ink": "#EDF2F6"}
    },
    {
        "id": 6,
        "slug": "06_sternstunden",
        "title": "人类群星闪耀时",
        "searchQuery": "人类群星闪耀时 茨威格",
        "enIsbn": "9781906548964",
        "isbn": "978-7-5442-9388-4",
        "author": "斯蒂芬·茨威格 著",
        "originalTitle": "Sternstunden der Menschheit",
        "category": "思维、认知与人文启迪",
        "jasonNote": "一本情节文学的书，讲述了二十多个（原著14篇）人类历史巨大转变瞬间的选择故事，特别有意思，特别适合人在低潮的时候看。",
        "geminiSummary": "茨威格以极具电影感的笔触定格了十四个人类命运骤然改写的瞬间——从太平洋的发现、亨德尔谱写《弥赛亚》到斯科特南极远征，写尽人在宏大历史面前的勇气与悲壮。",
        "geminiPoints": [
            ["命运的决定性瞬间", "平庸岁月漫长而沉寂，但历史常常在某个不可逆转的一小时里被彻底改写。"],
            ["低谷中的精神灯塔", "即使如斯科特晚到一步、西塞罗明知必死，人的尊严依然在绝境中熠熠生辉。"],
            ["高密度叙事美学", "每一篇都像一场浓缩的交响乐，极具情绪张力与鼓舞人心的力量。"]
        ],
        "paintingTheme": "night sky stars twilight painting",
        "theme": {"ground": "#3A2840", "ink": "#F4ECE0"}
    },
    {
        "id": 7,
        "slug": "07_meaning_revolution",
        "title": "意义革命",
        "searchQuery": "意义革命 考夫曼",
        "enIsbn": "9781524762070",
        "isbn": "978-7-5217-1208-7",
        "author": "弗雷德·考夫曼 著",
        "originalTitle": "The Meaning Revolution: The Power of Transcendent Leadership",
        "category": "创新、商业叙事与消费机制",
        "jasonNote": "讲清楚叙事型的企业，以及如何讲好一个故事来让大家有参与感。",
        "geminiSummary": "曾任 LinkedIn 与 Google 领导力顾问的考夫曼提出：金钱与胡萝卜只能买来服从，唯有超越功利的共同叙事与使命意义，才能激发团队真正的创造力与归属感。",
        "geminiPoints": [
            ["超越胡萝卜与大棒", "把员工当工具驱动的组织效率终有上限，把人当使命同行者才能释放内在驱动力。"],
            ["企业即叙事共同体", "伟大领导者的核心工作是讲清「我们为何而战」，让日常琐碎拥有宏大坐标。"],
            ["承诺高于服从", "当个人价值与组织故事共振，协作成本会大幅下降，主动担当自然涌现。"]
        ],
        "paintingTheme": "golden sunrise horizon oil painting",
        "theme": {"ground": "#6B5733", "ink": "#FAF4E6"}
    },
    {
        "id": 8,
        "slug": "08_human_network",
        "title": "人类网络",
        "searchQuery": "人类网络 马修 杰克逊",
        "enIsbn": "9781101871430",
        "isbn": "978-7-5217-0829-5",
        "author": "马修·O·杰克逊 著",
        "originalTitle": "The Human Network: How Your Social Position Determines Your Power, Beliefs, and Behaviors",
        "category": "复杂科学、网络与系统指标",
        "jasonNote": "对网络科学、人脉关系、六度分隔理论以及人类记忆/社交网络图谱的基本入门。",
        "geminiSummary": "斯坦福经济学家用清晰易懂的图论视角解释社会运转：你在关系网中的节点位置，比单打独斗的个人努力更能决定你的信息视野、机会分配与群体传染效应。",
        "geminiPoints": [
            ["友谊悖论", "统计学上，你朋友的平均朋友数往往多于你——因为中心枢纽节点更容易连到你。"],
            ["同质性与回音室", "相似的人聚在一起降低了沟通成本，却也导致观念极化与阶层固化。"],
            ["弱连接的桥梁价值", "真正带来新机遇与跨界信息的，往往不是密友圈，而是连接不同社群的弱关系。"]
        ],
        "paintingTheme": "harbor bridges river oil painting",
        "theme": {"ground": "#22464A", "ink": "#EDF4F3"}
    },
    {
        "id": 9,
        "slug": "09_monoculture",
        "title": "难逃单调",
        "searchQuery": "难逃单调 迈克尔斯",
        "enIsbn": "9780987687807",
        "isbn": "978-7-5086-4552-0",
        "author": "F·S·迈克尔斯 著",
        "originalTitle": "Monoculture: How One Story Is Changing Everything",
        "category": "复杂科学、网络与系统指标",
        "jasonNote": "讲单指标优化带来的问题——当对单一指标（如 KPI、GDP）过度优化时，会导致「古德哈特定律」（Goodhart's Law），这本书主要就讲这个。",
        "geminiSummary": "作者借生态学“单一栽培”的隐喻，犀利剖析了经济效率这一个“主叙事”如何悄然吞噬教育、医疗、艺术与人际关系，让丰富的社会退化成脆弱的单指标机器。",
        "geminiPoints": [
            ["古德哈特定律陷阱", "当一项衡量指标变成考核目标，它就不再是一个好指标，所有行动都会异化为刷分。"],
            ["生态多样性的丧失", "就像只种单一作物的农田一遇病虫害便全军覆没，单一价值观的社会抗风险能力极弱。"],
            ["重建多元尺度", "工作、创造与关系里最珍贵的部分，往往恰好是无法被财务报表量化的部分。"]
        ],
        "paintingTheme": "autumn meadow mist oil painting",
        "theme": {"ground": "#5A4434", "ink": "#F6EFE6"}
    },
    {
        "id": 10,
        "slug": "10_road_to_serfdom",
        "title": "通往奴役之路",
        "searchQuery": "通往奴役之路 哈耶克",
        "enIsbn": "9780226320557",
        "isbn": "978-7-5004-2128-3",
        "author": "弗里德里希·哈耶克 著",
        "originalTitle": "The Road to Serfdom",
        "category": "奥派经济学、自由秩序与个人主权",
        "jasonNote": "哈耶克的成名作，讲计划规划与大政府是如何导致所谓「善意铺就通往地狱之路」的。",
        "geminiSummary": "20世纪最具影响力的自由主义经典之一。哈耶克警示世人：即便初衷充满善意，一旦权力试图通过集中计划替所有人决定价值排序，经济控制必然一步步滑向对个人自由的全面吞噬。",
        "geminiPoints": [
            ["知识的分散性", "没有人或机构能掌握全社会分散在千万个体脑中的局部知识，全盘计划注定失灵。"],
            ["法治与任意权力", "真正的法治是制定人人遵守的普遍交通规则，而非指定每个人的目的地。"],
            ["警惕善意的集中", "通往地狱的路往往由最宏大的善意铺就，分散决策才是自由最可靠的防火墙。"]
        ],
        "paintingTheme": "classical ruins dramatic sky painting",
        "theme": {"ground": "#243447", "ink": "#EFF1F4"}
    },
    {
        "id": 11,
        "slug": "11_human_action",
        "title": "人的行为",
        "searchQuery": "人的行为 米塞斯",
        "enIsbn": "9780865976313",
        "isbn": "978-7-5426-4165-6",
        "author": "路德维希·冯·米塞斯 著",
        "originalTitle": "Human Action: A Treatise on Economics",
        "category": "奥派经济学、自由秩序与个人主权",
        "jasonNote": "米塞斯（奥地利学派经济学鼻祖之一）所著，讲如何从个体行为博弈的分析视角去看自发秩序、自由经济与保守主义为何比建构秩序更高效。",
        "geminiSummary": "奥地利学派经济学的集大成巨著。米塞斯不依赖机械数学模型，而是从“人是有目的的行动者”这一公理出发，严密推演了时间偏好、主观价值、价格信号与市场自发秩序。",
        "geminiPoints": [
            ["主观价值论", "商品没有客观固定的内在价值，一切价值都源自具体个体在特定时刻的主观选择。"],
            ["经济计算问题", "离开自由市场形成的价格信号，任何庞大系统都无法判断资源投入究竟是创造还是浪费。"],
            ["企业家精神的本质", "企业家不是流水线管理者，而是直面未来不确定性、率先承担风险的发现者。"]
        ],
        "paintingTheme": "classical architecture stone oil painting",
        "theme": {"ground": "#3D352B", "ink": "#F4EFE6"}
    },
    {
        "id": 12,
        "slug": "12_denationalisation_of_money",
        "title": "货币的非国家化",
        "searchQuery": "货币的非国家化 哈耶克",
        "enIsbn": "9780255362399",
        "isbn": "978-7-5004-6440-2",
        "author": "弗里德里希·哈耶克 著",
        "originalTitle": "Denationalisation of Money",
        "category": "奥派经济学、自由秩序与个人主权",
        "jasonNote": "哈耶克的著作，探讨如果我们把货币和信用挂钩、视为一种个人主权发行（例如「今天我借你钱其实也算发行货币」）会是什么样子。",
        "geminiSummary": "哈耶克晚年最具前瞻性的思想实验——甚至被视为现代加密数字货币的精神源头。他大胆设想废除货币发行垄断，让不同信用主体竞争发行货币，由市场淘汰滥发通胀的劣币。",
        "geminiPoints": [
            ["打破货币垄断", "哈耶克认为，正是政府对货币发行的垄断权，造就了历史上反复上演的通胀与经济周期。"],
            ["竞争催生良币", "如果用户能自由选择信任的货币，发行方为了保住信用就必须严守币值稳定。"],
            ["信用即货币本质", "货币本质上是社会分工中的信用凭证，这一洞见在几十年后的去中心化金融中反复回响。"]
        ],
        "paintingTheme": "antique still life gold oil painting",
        "theme": {"ground": "#5A4728", "ink": "#FAF4E4"}
    },
    {
        "id": 13,
        "slug": "13_complexity",
        "title": "复杂",
        "searchQuery": "复杂 梅拉妮 米歇尔",
        "enIsbn": "9780199798100",
        "isbn": "978-7-5428-7022-3",
        "author": "梅拉妮·米歇尔 著",
        "originalTitle": "Complexity: A Guided Tour",
        "category": "复杂科学、网络与系统指标",
        "jasonNote": "与下一本《混沌》一并介绍：都是讲复杂科学的书。",
        "geminiSummary": "圣塔菲研究所学者写给大众的复杂科学全景导览：从蚁群、免疫系统到互联网与经济体，揭示没有中央总司令的简单个体，如何通过局部互动涌现出令人惊叹的智慧秩序。",
        "geminiPoints": [
            ["涌现现象", "整体远大于部分之和——单只蚂蚁毫无规划，百万蚁群却能修建出精密通风的地下城。"],
            ["信息与计算视角", "复杂系统本质上都在不断感知环境、处理信息并完成适应性演化。"],
            ["自组织临界态", "许多自然与社会系统都游走在秩序与混乱的边缘，微扰即可触发幂律级联。"]
        ],
        "paintingTheme": "clouds atmosphere landscape oil painting",
        "theme": {"ground": "#2B3D4B", "ink": "#EEF2F5"}
    },
    {
        "id": 14,
        "slug": "14_chaos",
        "title": "混沌",
        "searchQuery": "混沌 开创新科学 格雷克",
        "enIsbn": "9780143113454",
        "isbn": "978-7-5357-3328-3",
        "author": "詹姆斯·格雷克 著",
        "originalTitle": "Chaos: Making a New Science",
        "category": "复杂科学、网络与系统指标",
        "jasonNote": "与上一本《复杂》一并介绍：都是讲复杂科学的书。",
        "geminiSummary": "科普写作史上的传世经典，生动再现了蝴蝶效应、分形几何与奇异吸引子的发现历程，打破了牛顿时代“只要算力足够就能精准预测一切”的决定论幻觉。",
        "geminiPoints": [
            ["蝴蝶效应", "确定性系统对初始条件具有极端敏感性，微小误差会呈指数级放大，令长期精准预测失效。"],
            ["分形的自相似之美", "从海岸线、树枝到血管，自然界藏着跨越尺度的分形秩序，而非教科书里的平滑圆锥。"],
            ["混沌中的隐秘秩序", "看似杂乱无章的湍流与天气背后，其实遵循着优雅的数学吸引子结构。"]
        ],
        "paintingTheme": "ocean waves dramatic oil painting",
        "theme": {"ground": "#1E3548", "ink": "#EBF2F7"}
    },
    {
        "id": 15,
        "slug": "15_true_believer",
        "title": "狂热分子",
        "searchQuery": "狂热分子 群众运动圣经 埃里克 霍弗",
        "enIsbn": "9780060505462",
        "isbn": "978-7-5633-7534-9",
        "author": "埃里克·霍弗 著 · 梁永安 译",
        "originalTitle": "The True Believer: Thoughts on the Nature of Mass Movements",
        "category": "社会结构、反抗与政治哲学",
        "jasonNote": "讲群众运动的，也可以理解为讲爆火营销、病毒营销背后机制的那类东西。",
        "geminiSummary": "一位码头工人写出的社会心理学神作。霍弗以冷峻如刀的格言式笔法，剖开了狂热追随者的共同心理底色——与其说他们热爱某种理念，不如说他们急于逃离空虚失意的自我。",
        "geminiPoints": [
            ["逃离自我与群体归属", "越是内心失意、缺乏独立意义感的人，越渴望融入宏大口号来获得存在感。"],
            ["共同的敌人比崇高理想更有效", "凝聚狂热群体最快的方式，往往不是讲清爱什么，而是树立一个清晰可恨的共同靶子。"],
            ["狂热的可互换性", "狂热分子效忠的是“狂热本身”，他们可以一夜之间从一种极端教条无缝跳入另一种极端。"]
        ],
        "paintingTheme": "dramatic crowd sunset oil painting",
        "theme": {"ground": "#6E2620", "ink": "#F8EFE8"}
    },
    {
        "id": 16,
        "slug": "16_what_is_man",
        "title": "人为何物",
        "searchQuery": "人为何物 进化的逻辑 王一江",
        "enIsbn": "",
        "isbn": "978-7-5086-9122-0",
        "author": "王一江 著",
        "originalTitle": "What Is Man: The Logic of Evolution",
        "category": "社会结构、反抗与政治哲学",
        "jasonNote": "与《公正》《秩序》一起归类：剩下后面这些基本上都是讲社会结构的。",
        "geminiSummary": "从进化心理学与经济学交叉视角重新追问人性本质：合作、自私、制度与文化并非凭空发明，而是在漫长资源稀缺与群体竞争中演化出的生存算法。",
        "geminiPoints": [
            ["进化塑造的行为底层", "理解人类社会制度，必须先承认人性的自利本能与小群体互助基因。"],
            ["制度是行为的外部延伸", "好的社会结构不是要求人人成圣，而是让自利行为在规则内自然导向公共善。"],
            ["跨学科看社会演化", "打通生物学、博弈论与制度经济学，重新校准对文明变迁的认知。"]
        ],
        "paintingTheme": "ancient cliff landscape oil painting",
        "theme": {"ground": "#3A4248", "ink": "#F0EFEA"}
    },
    {
        "id": 17,
        "slug": "17_justice",
        "title": "公正",
        "searchQuery": "公正 该如何做是好 桑德尔",
        "enIsbn": "9780374532505",
        "isbn": "978-7-5086-2593-5",
        "author": "迈克尔·桑德尔 著 · 朱慧玲 译",
        "originalTitle": "Justice: What's the Right Thing to Do?",
        "category": "社会结构、反抗与政治哲学",
        "jasonNote": "与《人为何物》《秩序》一起概括为：基本上都是讲社会结构的。",
        "geminiSummary": "哈佛最受欢迎的公开课精华版。桑德尔用电车难题、天价救灾物资、代孕与平权法案等鲜活案例，把功利主义、自由意志主义、康德伦理与罗尔斯正义论讲得扣人心弦。",
        "geminiPoints": [
            ["功利主义的边界", "追求「最大多数人的最大幸福」看似合理，却可能以牺牲无辜少数人的基本权利为代价。"],
            ["罗尔斯的无知之幕", "如果设计规则前你不知道自己会投胎成富翁还是穷人，你会选出最公平的社会契约。"],
            ["道德思辨没有标准答案", "政治哲学真正的价值，是在价值冲突中训练独立判断，而非盲从单一教条。"]
        ],
        "paintingTheme": "classical marble interior oil painting",
        "theme": {"ground": "#2A3950", "ink": "#F2F0E8"}
    },
    {
        "id": 18,
        "slug": "18_order",
        "title": "秩序",
        "searchQuery": "政治秩序的起源 福山",
        "enIsbn": "9780374533229",
        "isbn": "978-7-5495-2104-3",
        "author": "弗朗西斯·福山 著",
        "originalTitle": "The Origins of Political Order",
        "category": "社会结构、反抗与政治哲学",
        "jasonNote": "与《人为何物》《公正》一起概括为：基本上都是讲社会结构的。",
        "geminiSummary": "全景梳理人类如何从血缘部落走向现代国家，提出支撑良治社会的三根支柱：强有力的国家能力、独立于权力的法治，以及对公民负责的问责制。",
        "geminiPoints": [
            ["走出家族裙带", "现代政治秩序的第一步，是用非人格化的公共规则替代亲族血缘庇护。"],
            ["三大制度支柱的平衡", "国家能力、法治与问责制缺一不可，三者失衡就会走向低效混乱或权力失控。"],
            ["制度的演化与衰败", "没有一劳永逸的完美秩序，制度若不能随环境更新，终会滑向利益集团僵化。"]
        ],
        "paintingTheme": "roman forum classical oil painting",
        "theme": {"ground": "#4A3C31", "ink": "#F4EFE6"}
    },
    {
        "id": 19,
        "slug": "19_paypal_wars",
        "title": "支付战争",
        "searchQuery": "支付战争 埃里克 杰克逊",
        "enIsbn": "9781936488599",
        "isbn": "978-7-5086-4919-1",
        "author": "埃里克·M·杰克逊 著",
        "originalTitle": "The PayPal Wars",
        "category": "创新、商业叙事与消费机制",
        "jasonNote": "非常经典的一本书，讲当年的 PayPal 以及这些支付渠道是如何把如今的大家引导进消费陷阱里的。",
        "geminiSummary": "由 PayPal 早期营销负责人亲历写成的硅谷商战实录。不仅还原了彼得·蒂尔与马斯克在生死边缘的补贴大战、反欺诈攻防，也折射出无摩擦在线支付如何彻底重塑现代消费心理。",
        "geminiPoints": [
            ["消除支付痛感", "当掏现金的物理阻力被“一键支付”抹平，消费者的冲动决策门槛被大幅拉低。"],
            ["病毒裂变鼻祖", "用真金白银的“邀请双方各得 10 美元”烧出网络效应，奠定了后来互联网增长黑客模板。"],
            ["巨头夹缝中的生存战", "在 eBay 封杀、信用卡组织围剿与网络诈骗夹击下，快速试错与狠准执行决定了胜负。"]
        ],
        "paintingTheme": "harbor cityscape dusk oil painting",
        "theme": {"ground": "#1E3656", "ink": "#F0F3F7"}
    },
    {
        "id": 20,
        "slug": "20_innovation_and_its_enemies",
        "title": "创新及其敌人",
        "searchQuery": "创新及其敌人 人们为何抵制新技术",
        "enIsbn": "9780190467036",
        "isbn": "978-7-5086-9881-6",
        "author": "卡莱斯图斯·朱马 著",
        "originalTitle": "Innovation and Its Enemies: Why People Resist New Technologies",
        "category": "创新、商业叙事与消费机制",
        "jasonNote": "归入「创新系列」：都可以理解为反主流、反思当下创业叙事的一些东西。",
        "geminiSummary": "哈佛教授回溯六百年技术史——从咖啡、印刷术、人造黄油到电力与基因工程，揭示人类抵制新技术从来不只是愚昧保守，而是背后深刻的既得利益重组与身份焦虑。",
        "geminiPoints": [
            ["抵制源于损失厌恶", "新技术往往让收益分散给大众，却把替代冲击集中砸在特定行业群体头上。"],
            ["咖啡也曾被当成异端", "历史上每项如今习以为常的发明，都曾遭遇道德恐慌与行会联合围剿。"],
            ["技术落地是社会协商", "真正成功的创新不只靠参数领先，更要懂得化解制度摩擦与公众信任成本。"]
        ],
        "paintingTheme": "industrial bridge fog oil painting",
        "theme": {"ground": "#4E3A2F", "ink": "#F6EFE6"}
    },
    {
        "id": 21,
        "slug": "21_innovators_dilemma_tw",
        "title": "创新的两难",
        "searchQuery": "创新的两难 克里斯坦森",
        "enIsbn": "9781633691780",
        "isbn": "978-986-479-083-8",
        "author": "克莱顿·克里斯坦森 著",
        "originalTitle": "The Innovator's Dilemma (繁中译本)",
        "category": "创新、商业叙事与消费机制",
        "jasonNote": "归入「创新系列」一并介绍：反主流关于创业叙事的内容（注：与 #22 为同原著繁体/简体版）。",
        "geminiSummary": "商业管理史上最具穿透力的理论之一：伟大企业走向衰落，往往不是因为管理糊涂，恰恰是因为他们太听大客户的话、太擅长把利润率做到极致，从而对粗糙却快速演化的边缘颠覆视而不见。",
        "geminiPoints": [
            ["延续性创新 vs 破坏性创新", "巨头总擅长在既有赛道把产品越做越精，却难以下沉去抢利润微薄的低端新市场。"],
            ["大客户绑架效应", "现有高价值客户会不断把公司推向高端，令组织主动放弃那些尚未成熟的新物种。"],
            ["用独立小团队破局", "唯一有效的应对方式是设立独立考核的新组织，容忍早期小规模和低毛利试错。"]
        ],
        "paintingTheme": "rocky coast horizon oil painting",
        "theme": {"ground": "#2F414F", "ink": "#F2F4F6"}
    },
    {
        "id": 22,
        "slug": "22_innovators_dilemma_cn",
        "title": "创新者的窘境",
        "searchQuery": "创新者的窘境 克里斯坦森 中信",
        "enIsbn": "9781633691780",
        "isbn": "978-7-5086-4119-5",
        "author": "克莱顿·克里斯坦森 著 · 胡建桥 译",
        "originalTitle": "The Innovator's Dilemma",
        "category": "创新、商业叙事与消费机制",
        "jasonNote": "归入「创新系列」一并介绍：反主流关于创业叙事的内容（与 #21 为同一英文原著陆版译名）。",
        "geminiSummary": "克里斯坦森通过硬盘、挖掘机与钢铁行业的详实案例，揭示了行业霸主被边缘小厂逆袭的底层结构定律——优秀公司的成功流程本身，就是它在范式转移时的最大枷锁。",
        "geminiPoints": [
            ["性能过度供给", "当主流产品性能超出普通用户实际需求时，更便宜、更轻便的新方案就会迅速接管市场。"],
            ["流程与价值观的刚性", "大公司引以为傲的财务纪律与决策流程，天然排斥看不清市场规模的早期颠覆。"],
            ["小市场无法解大厂的渴", "千亿巨头看不上的千万级边缘市场，恰好是新霸主毫无干扰发育成长的温室。"]
        ],
        "paintingTheme": "mountain valley twilight oil painting",
        "theme": {"ground": "#8A3324", "ink": "#FAF4EC"}
    },
    {
        "id": 23,
        "slug": "23_innovation_illusion",
        "title": "创新的错觉",
        "searchQuery": "创新的错觉 埃里克森",
        "enIsbn": "9780300217407",
        "isbn": "978-7-5086-8215-0",
        "author": "弗雷德里克·埃里克森 / 比约恩·韦格尔 著",
        "originalTitle": "The Innovation Illusion",
        "category": "创新、商业叙事与消费机制",
        "jasonNote": "归入「创新系列」一并介绍：反主流关于创业叙事的内容。",
        "geminiSummary": "两位瑞典学者泼向科技乐观主义的一盆冷水：尽管媒体天天鼓吹颠覆，但西方经济体的真实生产率增速与创业活力其实已放缓数十年，资本正变得越来越保守与官僚化。",
        "geminiPoints": [
            ["「灰犀牛」式官僚大企业", "现代跨国公司更热衷股票回购、合规套利与防御性并购，而非真刀真枪冒大险研发。"],
            ["监管壁垒压死新锐", "日益繁复的法规无意中成了大企业的护城河，小创业者根本负担不起合规成本。"],
            ["区分真突破与营销泡沫", "真正的资本主义活力来自敢于毁灭旧格局的创业家，而不是沉迷PPT的创新表演。"]
        ],
        "paintingTheme": "misty river city oil painting",
        "theme": {"ground": "#3A4954", "ink": "#F2F4F5"}
    },
    {
        "id": 24,
        "slug": "24_myths_of_innovation",
        "title": "创新的神话",
        "searchQuery": "创新的神话 斯科特 别尔昆",
        "enIsbn": "9781449389628",
        "isbn": "978-7-121-15195-8",
        "author": "斯科特·别尔昆 著",
        "originalTitle": "The Myths of Innovation",
        "category": "创新、商业叙事与消费机制",
        "jasonNote": "归入「创新系列」一并介绍：反主流关于创业叙事的内容。",
        "geminiSummary": "前微软项目经理用历史事实戳破了硅谷最流行的十个创新鸡汤：根本不存在灵光乍现的“顿悟时刻”，也没有完美的创新公式，绝大多数突破都是漫长笨拙的组合与死磕。",
        "geminiPoints": [
            ["破除「顿悟」迷思", "牛顿的苹果与瓦特的水壶都是事后精简的寓言，真实突破背后往往是十几年枯燥积累。"],
            ["好点子其实最廉价", "历史上无数先驱想到了好主意却无人问津，决定成败的是执行时机、渠道与持久迭代。"],
            ["少喊口号多做实事", "与其花钱请大师开“头脑风暴会”，不如给一线实干者留出安静试错的空间。"]
        ],
        "paintingTheme": "workshop studio light oil painting",
        "theme": {"ground": "#573B2B", "ink": "#F6EFE7"}
    },
    {
        "id": 25,
        "slug": "25_just_hierarchy",
        "title": "正序论",
        "searchQuery": "正序论 现代社会的平等 正义与秩序 汪沛 贝淡宁",
        "enIsbn": "9780691200897",
        "isbn": "978-7-5217-2910-8",
        "author": "贝淡宁 / 汪沛 著",
        "originalTitle": "Just Hierarchy: Why Social Hierarchies Matter in China and the Rest of the World",
        "category": "社会结构、反抗与政治哲学",
        "jasonNote": "收录于杰森原书单中（视频口播略过未展开），聚焦现代社会中平等、正义与合理等级秩序的哲学探讨。",
        "geminiSummary": "两位政治哲学家直面现代社会最敏感的议题：并非所有等级秩序都是压迫。从家庭代际、专业分工到国际关系，全书试图辨析哪些“有流动性的正当秩序”反而能促进关怀与效率。",
        "geminiPoints": [
            ["区分正当秩序与僵化压迫", "关键不在于消灭一切差异，而在于角色能否随能力与时间动态流动，并伴随责任对等。"],
            ["东亚与西方视角对话", "将儒家关系伦理与现代平等理念放在同一桌面审视，提供了跳出单一话语的参照系。"],
            ["责任与权威相称", "任何享有更高权责的位置，都必须接受更严格的道德与绩效约束。"]
        ],
        "paintingTheme": "chinese ink mountain landscape painting",
        "theme": {"ground": "#364542", "ink": "#F2F0E8"}
    },
    {
        "id": 26,
        "slug": "26_liu_yejin",
        "title": "自发秩序的演进",
        "searchQuery": "自发秩序的演进 刘业进",
        "enIsbn": "",
        "isbn": "978-7-5086-7512-1",
        "author": "刘业进 著（书单推荐学者：刘业进教授）",
        "originalTitle": "Evolution of Spontaneous Order",
        "category": "奥派经济学、自由秩序与个人主权",
        "jasonNote": "刘业进教授的书都很推荐看，是国内非常厉害的一位讲奥地利学派经济学的老师。",
        "geminiSummary": "国内奥地利学派与演化经济学代表学者刘业进教授的标志性著作，系统引介并本土化阐释了哈耶克、米塞斯的自发秩序思想，帮中文读者建立清晰的市场演化世界观。",
        "geminiPoints": [
            ["自发秩序 vs 建构理性", "语言、货币、习惯法与繁荣市场都不是某个天才设计出来的，而是无数个体互动长出来的。"],
            ["奥派思想的中文桥梁", "用贴近当代现实案例的清晰语言，把晦涩的欧洲经济学传统讲得通透好懂。"],
            ["敬畏复杂系统的生长", "承认理性的有限性，给个体试错与民间自组织留白，才是长久繁荣的土壤。"]
        ],
        "paintingTheme": "pastoral river valley oil painting",
        "theme": {"ground": "#2D423A", "ink": "#F2F0E8"}
    },
    {
        "id": 27,
        "slug": "27_stakeholder",
        "title": "利益相关者",
        "searchQuery": "利益相关者 施瓦布 中信",
        "enIsbn": "9781119756132",
        "isbn": "978-7-5217-2697-8",
        "author": "克劳斯·施瓦布 等著",
        "originalTitle": "Stakeholder Capitalism",
        "category": "创新、商业叙事与消费机制",
        "jasonNote": "大概意思是讲如何「把朋友搞得多多的、把敌人搞得少少的」，可以理解为一个西方哲学版的策略思路。",
        "geminiSummary": "围绕现代商业治理的核心争论展开：企业究竟只需对短期股价负责，还是必须把客户、员工、供应链与社区共同纳入长期利益同盟？提供了一种系统化经营多边关系的策略框架。",
        "geminiPoints": [
            ["从零和博弈到多方共赢", "只盯着短期榨取利润容易四面树敌，把上下游拉入同一条利益船才能走得更远。"],
            ["识别关键利益方地图", "任何复杂决策背后都有多组诉求，先画清谁受益、谁受损，才能找到最大公约数。"],
            ["长期信誉即护城河", "在信息高度透明的时代，照顾好各相关方的合理预期本身就是最高效的风控。"]
        ],
        "paintingTheme": "european plaza architecture oil painting",
        "theme": {"ground": "#2A3C54", "ink": "#F2F3F5"}
    },
    {
        "id": 28,
        "slug": "28_consumer_society",
        "title": "消费社会",
        "searchQuery": "消费社会 鲍德里亚 南京大学",
        "enIsbn": "9781526401533",
        "isbn": "978-7-305-03478-7",
        "author": "让·鲍德里亚 著 · 刘成富 / 全志钢 译",
        "originalTitle": "La Société de consommation",
        "category": "社会结构、反抗与政治哲学",
        "jasonNote": "作者承接前一条带过：《消费社会》也是类似的（剖析现代商业与社会结构）。",
        "geminiSummary": "法国哲学家鲍德里亚穿透现代消费主义迷雾的传世名作：我们早就不再为了物品的使用价值买单，而是在购买“符号”与“阶层差异”，消费成了一场永不满足的自我编码游戏。",
        "geminiPoints": [
            ["符号价值压倒使用价值", "一只包或一杯咖啡售卖的早已不是盛物或解渴，而是“我是谁、我属于哪类人”的身份标签。"],
            ["丰盛背后的匮乏制造", "商业广告的本质是不断制造新的审美焦虑与匮乏感，让欲望永远跑在满足前面。"],
            ["清醒的消费自觉", "看穿符号游戏的规则后，人才能重新夺回注意力与生活的主动权。"]
        ],
        "paintingTheme": "paris boulevard impressionist painting",
        "theme": {"ground": "#6B2D38", "ink": "#FAF2F0"}
    },
    {
        "id": 29,
        "slug": "29_dog_called_money",
        "title": "小狗钱钱",
        "searchQuery": "小狗钱钱 博多 舍费尔",
        "enIsbn": "9781492363248",
        "isbn": "978-7-5442-9234-4",
        "author": "博多·舍费尔 著 · 王景男 译",
        "originalTitle": "Ein Hund namens Money",
        "category": "经济学与逻辑入门启蒙",
        "jasonNote": "与《小岛经济学》《牛奶可乐经济学》并称「傻子都能看的经济学启蒙三部曲」：小孩子、老人都看得懂，小学生到 70 岁都可以看。",
        "geminiSummary": "用一只会说话的拉布拉多犬教小女孩理财的童话故事，把复利、资产配置、成功日记与“先存下鹅再花蛋”这些最朴素却最难做到的财富底线讲得深入浅出。",
        "geminiPoints": [
            ["别杀掉会下金蛋的鹅", "本金是鹅、利息收益是蛋，守住本金雪球绝不轻易透支，是普通人积累资产的第一课。"],
            ["写下愿望清单与成功日记", "把模糊的「想有钱」具象成明确目标，用每天微小正反馈建立自信。"],
            ["解决别人的问题就能赚钱", "钱本质上是为他人提供价值后的副产品，把热爱与帮人解难结合是最稳的路径。"]
        ],
        "paintingTheme": "warm sunlit garden oil painting",
        "theme": {"ground": "#945B24", "ink": "#FCF6EA"}
    },
    {
        "id": 30,
        "slug": "30_how_an_economy_grows",
        "title": "小岛经济学",
        "searchQuery": "小岛经济学 彼得 希夫 中信",
        "enIsbn": "9780470526705",
        "isbn": "978-7-5086-2779-3",
        "author": "彼得·希夫 / 安德鲁·希夫 著",
        "originalTitle": "How an Economy Grows and Why It Crashes",
        "category": "经济学与逻辑入门启蒙",
        "jasonNote": "归入「经济学启蒙三部曲」：适合各年龄层（小学生到 70 岁）的通俗经济学入门书。",
        "geminiSummary": "从荒岛上三个徒手抓鱼的人讲起：有人忍住饥饿编出第一张渔网（储蓄与资本），随后借贷、银行、通胀、央行印钞与次贷危机依次登场，堪称最生动易懂的奥派宏观经济学寓言。",
        "geminiPoints": [
            ["储蓄与生产才是财富源头", "真正让小岛变富的不是印更多纸条，而是延迟消费换来渔网、渔船等生产力工具。"],
            ["看懂通胀如何偷走鱼", "当鱼票越印越多、条数不变时，每张票能换到的真鱼缩水，这就是通胀的直观真相。"],
            ["消费不能凭空拉动繁荣", "脱离真实生产支撑的借债狂欢，终究会在危机时刻迎来剧烈出清。"]
        ],
        "paintingTheme": "island coast sunlit sea painting",
        "theme": {"ground": "#225263", "ink": "#F2F7F8"}
    },
    {
        "id": 31,
        "slug": "31_economic_naturalist",
        "title": "牛奶可乐经济学",
        "searchQuery": "牛奶可乐经济学 罗伯特 弗兰克",
        "enIsbn": "9780465003570",
        "isbn": "978-7-300-08819-8",
        "author": "罗伯特·弗兰克 著",
        "originalTitle": "The Economic Naturalist",
        "category": "经济学与逻辑入门启蒙",
        "jasonNote": "归入「经济学启蒙三部曲」：适合各年龄层（小学生到 70 岁）的通俗经济学入门书。",
        "geminiSummary": "康奈尔教授把经济学从黑板拉回超市与街头：为什么牛奶装方盒可乐装圆瓶？为什么女装扣子在左男装在右？用一百多个日常脑洞，瞬间练出「成本—收益」的经济学直觉。",
        "geminiPoints": [
            ["冷柜空间决定牛奶方盒", "冷藏柜电费昂贵，方盒能塞进更多牛奶；可乐放常温货架，圆瓶更适合直接拿在手里喝。"],
            ["边际成本看清定价秘密", "商业世界里看似奇怪的折扣与包装，背后几乎都藏着精明的成本效益与价格歧视逻辑。"],
            ["做生活的「博物学家」", "养成多问一句「这背后谁付成本、谁得好处」的习惯，看世界的清晰度会立刻翻倍。"]
        ],
        "paintingTheme": "still life table fruit oil painting",
        "theme": {"ground": "#7A3428", "ink": "#FAF4EC"}
    },
    {
        "id": 32,
        "slug": "32_logic_intro",
        "title": "逻辑新引",
        "searchQuery": "逻辑新引 怎样判别是非 殷海光",
        "enIsbn": "",
        "isbn": "978-7-5327-6866-0",
        "author": "殷海光 著",
        "originalTitle": "A New Introduction to Logic",
        "category": "经济学与逻辑入门启蒙",
        "jasonNote": "逻辑入门书，如果觉得自己没什么逻辑，可以看《逻辑新引》。",
        "geminiSummary": "华语世界最经典、最具温度的逻辑启蒙小书。殷海光先生借两位青年的二十次散步对话，把概念界定、三段论、归谬法与常见诡辩讲得幽默清澈，毫无教科书的枯燥感。",
        "geminiPoints": [
            ["先定义概念再辩论", "生活中八成争吵都是鸡同鸭讲，双方对同一个词的定义根本不在同一频道。"],
            ["识破偷换概念与情绪绑架", "训练把「事实判断」「逻辑推理」与「情绪煽动」干净拆开的能力。"],
            ["逻辑是独立思考的护甲", "掌握基本推演法则，就不容易被华丽修辞、权威光环和群体情绪牵着鼻子走。"]
        ],
        "paintingTheme": "scholarly library classical painting",
        "theme": {"ground": "#2F3D4C", "ink": "#F2F1EC"}
    },
    {
        "id": 33,
        "slug": "33_breaking_out",
        "title": "破圈",
        "searchQuery": "破圈 如何突破认知局限 顾及",
        "enIsbn": "",
        "isbn": "978-7-5217-1892-8",
        "author": "顾及 著",
        "originalTitle": "Breaking Through Cognitive Boundaries",
        "category": "思维、认知与人文启迪",
        "jasonNote": "作者口播坦承：「忘了是讲什么的了，反正也在我的书单里」。",
        "geminiSummary": "聚焦个人如何打破固有信息茧房与职业路径依赖：当旧经验从资产变成思维惯性，唯有主动跨界输入、迭代心智模型，才能跳出低水平重复的舒适圈。",
        "geminiPoints": [
            ["警惕经验反噬", "过去让你成功的套路，在环境剧变时往往最容易让你反应迟钝。"],
            ["跨界输入制造连接", "走出同温层，把不同领域的底层规律迁移到自己的问题上，常能降维破局。"],
            ["用行动倒逼认知升级", "真正打破边界的不是纯看书焦虑，而是走进陌生真实场景拿反馈。"]
        ],
        "paintingTheme": "horizon dawn mist oil painting",
        "theme": {"ground": "#2B4652", "ink": "#F0F4F5"}
    },
    {
        "id": 34,
        "slug": "34_phishing_for_phools",
        "title": "钓愚",
        "searchQuery": "钓愚 操纵与欺骗的经济学 阿克洛夫 席勒",
        "enIsbn": "9780691168319",
        "isbn": "978-7-5086-5679-3",
        "author": "乔治·阿克洛夫 / 罗伯特·席勒 著",
        "originalTitle": "Phishing for Phools: The Economics of Manipulation and Deception",
        "category": "创新、商业叙事与消费机制",
        "jasonNote": "讲的就是如何设计这些专门吸引「傻子」的（商业与消费）诱惑机制。",
        "geminiSummary": "两位诺贝尔经济学奖得主的重磅合著：自由市场不仅满足人的理性需求，只要有利可图，市场同样会自动演化出无数精准利用人性弱点的“钓愚”陷阱——从金融衍生品、健身年卡到香烟营销。",
        "geminiPoints": [
            ["钓愚均衡", "只要存在认知盲点与意志力薄弱处，竞争就会迫使商家设计诱饵，不钓愚者反而亏钱。"],
            ["心理钩子与信息不对称", "复杂免责条款、锚定原价和分期零感支付，都是教科书级的行为经济学陷阱。"],
            ["防钓指南", "知道自己同样是会犯傻的普通人，在做大额金融与消费决策前强制设立冷静期与外部核对。"]
        ],
        "paintingTheme": "venice canal moody oil painting",
        "theme": {"ground": "#523244", "ink": "#F6EFF2"}
    },
    {
        "id": 35,
        "slug": "35_the_inevitable",
        "title": "必然",
        "searchQuery": "必然 凯文 凯利 电子工业",
        "enIsbn": "9780525428084",
        "isbn": "978-7-121-27792-4",
        "author": "凯文·凯利 著 · 周峰 等译",
        "originalTitle": "The Inevitable: Understanding the 12 Technological Forces That Will Shape Our Future",
        "category": "科技趋势与媒介批评",
        "jasonNote": "与《失控》《科技想要什么》并称：凯文·凯利的三本最经典的、对科技未来进行预测的书。",
        "geminiSummary": "《连线》杂志创始主编 KK 提炼出驱动未来三十年的 12 个动词——形成、知化、流动、屏读、使用、共享、过滤、重混、互动、追踪、提问、开始，勾勒出数字文明的底层方向。",
        "geminiPoints": [
            ["使用权取代所有权", "从买唱片到流媒体订阅，一切产品都在服务化、流动化，轻资产连接成为常态。"],
            ["知化与万物接入智能", "人工智能会像百年前的电力一样，渗透进每一件日常器物成为隐形基础设施。"],
            ["提问比答案更值钱", "当获取标准答案的成本趋近于零，提出好问题的能力才是最稀缺的杠杆。"]
        ],
        "paintingTheme": "luminous sky clouds oil painting",
        "theme": {"ground": "#1E425C", "ink": "#EEF4F8"}
    },
    {
        "id": 36,
        "slug": "36_out_of_control",
        "title": "失控",
        "searchQuery": "失控 凯文 凯利 新星",
        "enIsbn": "9780201483406",
        "isbn": "978-7-5133-0071-1",
        "author": "凯文·凯利 著 · 东西文库 译",
        "originalTitle": "Out of Control: The New Biology of Machines, Social Systems, and the Economic World",
        "category": "科技趋势与媒介批评",
        "jasonNote": "凯文·凯利三本最经典的预测科技未来的书之一。",
        "geminiSummary": "写于 1994 年却精准预言了互联网、云计算、分布式协作与 AI 演化的科技奇书。核心洞见震撼人心：当人造机器足够复杂时，它必须放弃自上而下的绝对控制，向生物界学习“失控的演化”。",
        "geminiPoints": [
            ["蜂群思维", "没有中心控制器的分布式网络，具备极强的容错力、自愈力与创造性涌现。"],
            ["人造与天生的融合", "机器越来越像生物（自学习、演化），生物也越来越工程化，二者边界正彻底消融。"],
            ["从掌控到培育", "面对超复杂系统，最高级的管理不是紧盯每个零件，而是设计好演化环境。"]
        ],
        "paintingTheme": "wild forest light oil painting",
        "theme": {"ground": "#2B4635", "ink": "#EFF4F0"}
    },
    {
        "id": 37,
        "slug": "37_what_technology_wants",
        "title": "科技想要什么",
        "searchQuery": "科技想要什么 凯文 凯利 中信",
        "enIsbn": "9780143120179",
        "isbn": "978-7-5086-3025-0",
        "author": "凯文·凯利 著 · 熊祥 译",
        "originalTitle": "What Technology Wants",
        "category": "科技趋势与媒介批评",
        "jasonNote": "凯文·凯利三本最经典的预测科技未来的书之一。",
        "geminiSummary": "KK 把整个人类技术总和命名为“技术元素”（Technium），将其视为地球生命的第七大演化王国——科技不仅服务人类，它自身也带着向更复杂、更多样、更自由演进的内在趋势。",
        "geminiPoints": [
            ["技术元素作为生命延续", "从石器到芯片，技术演化延续着生物进化的方向：增加选择空间与信息密度。"],
            ["同步发明的必然性", "电灯、微积分与进化论都由多人在同年代独立发现，说明技术成熟时自带方向引力。"],
            ["主动选择而非被动拒绝", "彻底抵制技术行不通，明智的做法是看清其脾性，为新工具划定人性化的使用边界。"]
        ],
        "paintingTheme": "alpine glacier light oil painting",
        "theme": {"ground": "#2F3B4F", "ink": "#F0F2F6"}
    },
    {
        "id": 38,
        "slug": "38_homo_deus",
        "title": "未来简史",
        "searchQuery": "未来简史 尤瓦尔 赫拉利 中信",
        "enIsbn": "9780062464316",
        "isbn": "978-7-5086-7206-9",
        "author": "尤瓦尔·赫拉利 著 · 林俊宏 译",
        "originalTitle": "Homo Deus: A Brief History of Tomorrow",
        "category": "科技趋势与媒介批评",
        "jasonNote": "作者口播提及并收录书单（实际作者为《人类简史》作者尤瓦尔·赫拉利）。",
        "geminiSummary": "继《人类简史》之后，赫拉利把目光投向未来百年：当饥荒、瘟疫与战争不再是人类头号威胁，生命科学和算法将把人类推向“智人变神人”的岔路口，也逼迫我们重思自由意志与数据主义。",
        "geminiPoints": [
            ["人文主义的黄昏", "当外部算法比你更了解你的偏好与情绪，以「个人内心感受」为权威的时代正遭遇挑战。"],
            ["无用阶层焦虑", "AI 取代的不仅是体力劳动，更是大量高度模式化的认知工作，社会分配面临重塑。"],
            ["数据主义兴起", "把宇宙万物视为信息流处理系统，警示人类别把意义全权外包给黑箱算法。"]
        ],
        "paintingTheme": "celestial dawn clouds oil painting",
        "theme": {"ground": "#2E3545", "ink": "#F2EFEA"}
    },
    {
        "id": 39,
        "slug": "39_amusing_ourselves_to_death",
        "title": "娱乐至死",
        "searchQuery": "娱乐至死 尼尔 波兹曼 中信",
        "enIsbn": "9780143036531",
        "isbn": "978-7-5086-4971-9",
        "author": "尼尔·波兹曼 著 · 章艳 译",
        "originalTitle": "Amusing Ourselves to Death",
        "category": "科技趋势与媒介批评",
        "jasonNote": "与《童年的消逝》一并介绍：讲媒介对人的腐蚀，是对媒介建立基本理解最重要的两本书。",
        "geminiSummary": "媒介批评史上震耳发聩的先知之作：毁掉我们的不是奥威尔担心的残酷禁令，而是赫胥黎预言的“我们热爱的东西”——当电视与短视频把一切严肃议题都变成 15 秒娱乐秀，公共思考便悄然窒息。",
        "geminiPoints": [
            ["媒介即隐喻", "印刷术训练线性逻辑与耐心，图像流与短视频则天然偏爱碎片、反转与即时多巴胺。"],
            ["一切话语的娱乐化", "当新闻、教育与政治都必须靠「好不好看、刺不刺激」争抢注意力，深度便成了累赘。"],
            ["保护深度阅读能力", "在信息洪流时代，主动选择长文本与慢思考，本身就是最珍贵的精神自律。"]
        ],
        "paintingTheme": "theater evening shadows oil painting",
        "theme": {"ground": "#462A3E", "ink": "#F6EFF3"}
    },
    {
        "id": 40,
        "slug": "40_disappearance_of_childhood",
        "title": "童年的消逝",
        "searchQuery": "童年的消逝 尼尔 波兹曼 中信",
        "enIsbn": "9780679751663",
        "isbn": "978-7-5086-5152-1",
        "author": "尼尔·波兹曼 著 · 吴燕莛 译",
        "originalTitle": "The Disappearance of Childhood",
        "category": "科技趋势与媒介批评",
        "jasonNote": "与《娱乐至死》一并介绍：讲媒介对人的腐蚀，是对媒介建立基本理解最重要的两本书。",
        "geminiSummary": "波兹曼指出，“童年”并非古已有之的自然状态，而是印刷术造就的产物——识字门槛把成人世界的秘密与孩子隔离开来；而电子屏幕彻底拆掉了这道围墙，让孩子过早成人化，也让成人日渐幼稚化。",
        "geminiPoints": [
            ["印刷术发明了童年", "因为阅读需要多年系统训练，社会才专门划出「童年」阶段来循序渐进地启蒙。"],
            ["信息围墙的坍塌", "视频与手机零门槛向所有年龄敞开，暴力、欲望与犬儒情绪不再分龄，羞耻感与敬畏感被稀释。"],
            ["守护成长的节奏感", "为孩子保留延迟接触成人嘈杂信息的缓冲带，就是保护他们发展想象力与专注力的土壤。"]
        ],
        "paintingTheme": "childhood meadow impressionist oil painting",
        "theme": {"ground": "#4E4637", "ink": "#F6F2E8"}
    },
    {
        "id": 41,
        "slug": "41_thinking_fast_and_slow",
        "title": "思考，快与慢",
        "searchQuery": "思考快与慢 丹尼尔 卡尼曼 中信",
        "enIsbn": "9780374533557",
        "isbn": "978-7-5086-3355-8",
        "author": "丹尼尔·卡尼曼 著 · 胡晓娇 等译",
        "originalTitle": "Thinking, Fast and Slow",
        "category": "思维、认知与人文启迪",
        "jasonNote": "非常经典的告诉你如何思考的书，讲快系统与慢系统（快系统就是通过直觉、本能和感性去思考）。",
        "geminiSummary": "诺贝尔经济学奖得主卡尼曼毕生研究精华。全书用“系统 1（快、直觉、自动）”和“系统 2（慢、理性、费力）”两位主角，系统揭开了锚定效应、损失厌恶与可得性偏见如何悄悄替我们做决定。",
        "geminiPoints": [
            ["大脑天生爱省电", "系统 2 极其懒惰，大多数时候只会给系统 1 的冲动直觉事后找合理化借口。"],
            ["前景理论与损失厌恶", "丢掉 100 元的痛苦远大于捡到 100 元的快乐，这解释了无数非理性投资与决策死扛。"],
            ["把关键决策放慢一拍", "我们无法消除直觉偏见，但可以在重大选择前通过检查清单和外部视角强行唤醒系统 2。"]
        ],
        "paintingTheme": "calm lake reflection oil painting",
        "theme": {"ground": "#29414E", "ink": "#F0F4F6"}
    },
    {
        "id": 42,
        "slug": "42_sovereign_individual",
        "title": "主权个人",
        "searchQuery": "主权个人 戴维森",
        "enIsbn": "9780684832722",
        "isbn": "978-7-5086-9999-8",
        "author": "詹姆斯·戴尔·戴维森 / 威廉·里斯-莫格 著",
        "originalTitle": "The Sovereign Individual",
        "category": "奥派经济学、自由秩序与个人主权",
        "jasonNote": "作者在视频中说明「之前介绍过了」，是一本极具前瞻性的个人主权与信息时代预言名作。",
        "geminiSummary": "写于 1997 年却精准预言了远程办公、数字游民、网络加密货币与民族国家征税权挑战的传奇著作。核心论点极其硬核：暴力与保护的成本逻辑，决定了每一代人类社会的组织形态。",
        "geminiPoints": [
            ["信息时代的权力下移", "当核心生产力变成大脑中的代码与认知，顶尖个体不再被物理土地绑死，开始具备全球流动性。"],
            ["保护成本重塑历史", "从骑士铠甲、火药到互联网加密，每次改变进攻与防御成本的技术都会重构社会秩序。"],
            ["成为高自主权个体", "建立可跨地域变现的稀缺技能与数字资产，是普通人应对大周期波动的底气。"]
        ],
        "paintingTheme": "lone peak alpine oil painting",
        "theme": {"ground": "#23303E", "ink": "#EEF1F5"}
    },
    {
        "id": 43,
        "slug": "43_two_cheers_for_anarchism",
        "title": "六论自发性",
        "searchQuery": "六论自发性 斯科特",
        "enIsbn": "9780691161037",
        "isbn": "978-7-5598-1818-8",
        "author": "詹姆斯·C·斯科特 著 · 袁子奇 译",
        "originalTitle": "Two Cheers for Anarchism",
        "category": "社会结构、反抗与政治哲学",
        "jasonNote": "作者认为对小孩子启蒙特别有用的一本书，讲清楚了如何保留小孩子的自发性。",
        "geminiSummary": "斯科特充满温度与幽默的随笔集，为日常生活里的“自发性、即兴感与小规模自治”热烈鼓掌——从没有红绿灯反而更安全的路口，到让孩子自由搭木板的冒险游乐场，反对把生活修剪成千篇一律的盆景。",
        "geminiPoints": [
            ["保护孩子的冒险游乐场", "过度标准化与零风险保护会剥夺孩子自己解决问题、建立合作秩序的珍贵机会。"],
            ["地方性实践智慧（Metis）", "任何精巧的顶层说明书都覆盖不了鲜活现场，必须尊重一线实践者的临场变通。"],
            ["给生活留一点不规整", "城市、教育与团队之所以充满生命力，往往来自那些计划之外的即兴碰撞。"]
        ],
        "paintingTheme": "playful sunlit park oil painting",
        "theme": {"ground": "#3F543D", "ink": "#F3F5EE"}
    },
    {
        "id": 44,
        "slug": "44_topology_of_violence",
        "title": "暴力拓扑学",
        "searchQuery": "暴力拓扑学 韩炳哲",
        "enIsbn": "9780262534956",
        "isbn": "978-7-5217-0158-6",
        "author": "韩炳哲 著 · 安尼 译",
        "originalTitle": "Topologie der Gewalt",
        "category": "社会结构、反抗与政治哲学",
        "jasonNote": "挺有用的一本书，用「暴力」的视角去理解这个社会里面很多商业模式。",
        "geminiSummary": "当代德籍韩裔哲学家韩炳哲的锋利短论：现代社会并非消灭了暴力，而是让暴力从外部斩首与鞭笞“内化”成了自我剥削——在“你可以做到一切”的绩效口号里，人既是奴隶主又是奴隶。",
        "geminiPoints": [
            ["从外部压迫到自我剥削", "当代绩效社会不再需要鞭子，人们在“自律”“逆袭”的自我鞭策中主动耗尽心力。"],
            ["肯定性暴力与过度刺激", "信息过载、永不下线与消费诱惑并非强制命令，却同样以温和方式瓦解着人的专注与安宁。"],
            ["看穿商业的情绪杠杆", "许多高效变现的商业模式，本质上都是在贩卖缓解「绩效焦虑」的速效止痛药。"]
        ],
        "paintingTheme": "minimalist dark shadow oil painting",
        "theme": {"ground": "#2F262C", "ink": "#F3EDF0"}
    },
    {
        "id": 45,
        "slug": "45_twilight_of_the_elites",
        "title": "精英的黄昏",
        "searchQuery": "精英的黄昏 克里斯托弗 海耶斯",
        "enIsbn": "9780307720467",
        "isbn": "978-7-5086-6991-5",
        "author": "克里斯托弗·海耶斯 著",
        "originalTitle": "Twilight of the Elites: America After Meritocracy",
        "category": "社会结构、反抗与政治哲学",
        "jasonNote": "大概意思就是说明白了其实精英主义已经死掉了，大家已经不再相信精英主义的叙事了。",
        "geminiSummary": "犀利解剖“优绩主义（Meritocracy）”的内部悖论：原本用来打破世袭的选拔体制，在运转几十年后演变成了精英自我复制的封闭俱乐部，并因屡次闯祸却无人担责而彻底透支了公众信任。",
        "geminiPoints": [
            ["「失败定律」", "精英距离普通人的真实痛感越远，决策就越容易脱离现实，且越容易靠圈子互相掩护逃避惩罚。"],
            ["优绩制的阶层固化", "当第一代靠考试胜出的精英开始用重金为下一代铺路，向上通道便悄然收窄。"],
            ["权威坍塌后的新世界", "当大众不再迷信专家头衔，真实透明与利益绑定成为重建信任的唯一货币。"]
        ],
        "paintingTheme": "twilight dusk cityscape oil painting",
        "theme": {"ground": "#4C3346", "ink": "#F6EFF4"}
    },
    {
        "id": 46,
        "slug": "46_age_of_utopia",
        "title": "乌托邦年代",
        "searchQuery": "乌托邦年代",
        "enIsbn": "",
        "isbn": "978-7-5086-8812-1",
        "author": "让-克劳德·卡里耶尔 等著",
        "originalTitle": "The Age of Utopia",
        "category": "社会结构、反抗与政治哲学",
        "jasonNote": "讲社会需要一个「乌托邦的幻想」这个概念。",
        "geminiSummary": "探讨理想主义图景在人类文明中的双面角色：虽然强行把乌托邦蓝图按在现实头上常酿成灾难，但一个完全失去远方想象与共同愿景的社会，同样会陷入犬儒与精神萎缩。",
        "geminiPoints": [
            ["远方坐标的价值", "乌托邦不是用来照搬施工的图纸，而是用来照见当下荒谬、提醒我们“生活还能更好”的灯塔。"],
            ["警惕封闭完美主义", "一旦有人宣称掌握了终极完美方案并禁止质疑，乌托邦就会立刻翻面成反乌托邦。"],
            ["保持建设性想象力", "在清醒认清人性局限的同时，仍保留对更良善社会的追求与微光实践。"]
        ],
        "paintingTheme": "dreamy arcadia landscape oil painting",
        "theme": {"ground": "#364B59", "ink": "#F1F5F7"}
    },
    {
        "id": 47,
        "slug": "47_why_data_lies",
        "title": "为什么数据会说谎",
        "searchQuery": "为什么数据会说谎 统计数字会撒谎",
        "enIsbn": "9780393310726",
        "isbn": "978-7-5086-7910-5",
        "author": "达莱尔·哈夫 / 彼得·施莱弗斯 著",
        "originalTitle": "How to Lie with Statistics / Bad Data",
        "category": "风险、不确定性与统计识破",
        "jasonNote": "讲有很多人喜欢用数据来骗人，但实际上他们的数据立不住脚；书里教会你如何用数据骗人，以及如何识别别人在用数据骗你。",
        "geminiSummary": "现代信息社会人人必备的“防忽悠体检手册”：抽样偏差、截断纵坐标、混淆平均数与中位数、强行把相关性说成因果——看懂数据造假的戏法，才能在报告与热点前保持清醒。",
        "geminiPoints": [
            ["看清样本是怎么来的", "样本有偏，数字再精确也是垃圾；看到震撼百分比时先问一句「分母是谁、一共问了多少人」。"],
            ["识破图表视觉魔术", "把纵轴从 95% 而不是 0% 开始画，微不足道的 2% 波动就能被画成翻天覆地的暴涨。"],
            ["相关不等于因果", "冰淇淋销量和溺水人数同时暴涨，不是因为吃冰导致溺水，而是因为夏天到了。"]
        ],
        "paintingTheme": "geometric light architecture oil painting",
        "theme": {"ground": "#283D52", "ink": "#EFF3F6"}
    },
    {
        "id": 48,
        "slug": "48_wired_to_care",
        "title": "谁说商业直觉是天生的",
        "searchQuery": "谁说商业直觉是天生的 帕特奈克",
        "enIsbn": "9780137142347",
        "isbn": "978-7-5086-1780-0",
        "author": "戴夫·帕特奈克 / 彼得·莫滕森 著",
        "originalTitle": "Wired to Care: How Companies Prosper When They Create Widespread Empathy",
        "category": "创新、商业叙事与消费机制",
        "jasonNote": "大概就是作者常说的「后天论」：大多数能力/东西都是可以后天习得的，并不是先天获取的。",
        "geminiSummary": "打破“商业嗅觉全靠天赋”的迷思：真正顶级的产品直觉与商业洞察，本质上是把“同理心”做成可训练的习惯——走出会议室，真正站进用户的真实处境里去感受痛点。",
        "geminiPoints": [
            ["直觉是后天浸泡出来的", "所谓商业天才的灵光，其实是大量一线观察与用户共情在大脑中沉淀出的模式识别。"],
            ["走下报表走进现场", "耐克与 IBM 的转机往往不始于 PPT，而始于管理者亲自体验一线客户每天面对的糟心事。"],
            ["同理心可以组织化复制", "把换位思考变成团队日常工作流，普通人也能稳定做出打动人心的好产品。"]
        ],
        "paintingTheme": "warm amber autumn woods oil painting",
        "theme": {"ground": "#7B4A24", "ink": "#FAF4EA"}
    },
    {
        "id": 49,
        "slug": "49_cognitive_awakening",
        "title": "认知觉醒",
        "searchQuery": "认知觉醒 开启自我改变的原动力 周岭",
        "enIsbn": "",
        "isbn": "978-7-115-54342-4",
        "author": "周岭 著",
        "originalTitle": "Cognitive Awakening",
        "category": "思维、认知与人文启迪",
        "jasonNote": "很典型的讲思考的书，可以理解为「思考如何思考」（元认知）的书。",
        "geminiSummary": "一本把脑科学、心理学与个人成长打通的诚恳之作。作者借“本能脑、情绪脑、理智脑”三层结构，讲透了焦虑与拖延的根源，并给出冥想、阅读写作与刻意练习等可落地的元认知工具。",
        "geminiPoints": [
            ["锻炼「元认知」能力", "跳出当下情绪，像旁观者一样审视「我现在为什么分心、为什么焦躁」，是自我改变的起点。"],
            ["顺应而非硬刚天性", "理智脑力量很弱，靠纯意志力苦撑必然崩盘；要靠清晰目标、小步反馈与环境设计借力。"],
            ["用输出倒逼深度思考", "真正的阅读不是刷完多少页，而是把触动自己的那一点用自己的话写出来并用到生活里。"]
        ],
        "paintingTheme": "morning mist mountains oil painting",
        "theme": {"ground": "#2D4749", "ink": "#F0F5F4"}
    },
    {
        "id": 50,
        "slug": "50_eurotrash",
        "title": "欧洲你个垃圾",
        "searchQuery": "欧洲你个垃圾 哈萨尼",
        "enIsbn": "9780307405111",
        "isbn": "978-986-213-224-1",
        "author": "戴维·哈萨尼 著",
        "originalTitle": "Eurotrash: Why America Must Reject the Failed Ideas of a Dying Continent",
        "category": "奥派经济学、自由秩序与个人主权",
        "jasonNote": "讲欧洲这种福利主义如何导致了社会的腐化。",
        "geminiSummary": "一篇立场鲜明、文风辛辣的自由市场评论集：作者剖析了欧洲高税收、高福利与严密劳动管制背后的隐性代价——当社会过度托底却惩罚进取，创新活力、人口结构与财政韧性便会悄然失血。",
        "geminiPoints": [
            ["高福利的激励扭曲", "当不工作拿到的补贴与辛苦工作相差无几，整个社会的奋斗意愿与创业冒险精神会被缓慢侵蚀。"],
            ["过度监管的隐性账单", "看似温柔的职场保护与繁复审批，实则抬高了雇佣门槛，反而把年轻人挡在机会门外。"],
            ["兼听则明的思辨价值", "作为强烈反福利主义的尖锐样本，适合与北欧福利赞歌对照阅读，形成立体的制度判断。"]
        ],
        "paintingTheme": "european winter harbor oil painting",
        "theme": {"ground": "#463532", "ink": "#F5EFEA"}
    }
]

assert len(BOOKS) == 50, f"Expected 50 books, got {len(BOOKS)}"
OUT.write_text(json.dumps(BOOKS, ensure_ascii=False, indent=2), encoding="utf-8")
print(f"Wrote {len(BOOKS)} books to {OUT}")
