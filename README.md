# ctrip-travel-query

一个供 AI Agent 调用的携程查票技能：在携程网页实时读机票、火车票（高铁/动车）和酒店的班次、价格、余票与退改规则，只出数据，不下单。

> 为什么需要它：携程的机票/车次列表是虚拟渲染，首屏只铺 6–10 条，价格档、商圈筛选又常被后端忽略，Agent 很容易"看首屏就下结论"。这个技能把实战踩过的坑写成了硬规则——先拼 URL 跳过首页表单、必须全局 `find` 校验目标班次真的存在、酒店列表遮挡怎么解、价格口径（每晚均价/间 vs 总价）怎么问清——让每次查询都能落到可核对的数据上。

## 核心能力

| 能力 | 命令 / 入口 | 说明 |
|---|---|---|
| 依赖自检 | `bash scripts/install_deps.sh --check` | 查运行时、技能安装位置；退出码 2 表示还差人工步骤 |
| 机票查询 | 拼 `flights.ctrip.com/online/list/oneway-{三字码}-{三字码}?depdate=` | 班次、时刻、票价、舱位与退改标签，顺带读顶部价格日历 |
| 火车票查询 | 拼 `trains.ctrip.com/webapp/train/list?...` | 到发时刻、历时、二等/一等/无座票价、余票 |
| 酒店核价 | 拼 `hotels.ctrip.com/hotels/detail/?hotelId=` | 房型、房态、实时价；需登录 |
| 酒店找候选 | 拼老版列表 `flexType=1&old=1` + `listFilters` | 按价格档/房型过滤；商圈锚点不可靠，以条目旁地标判断片区 |

## 环境要求

- **运行时**：bash、python3（仅自检脚本用，无 pip 依赖）。本机验证过 Python 3.11+。
- **系统依赖**：一个已安装的 Chrome（或同等浏览器）。
- **外部服务**：携程网页（flights / trains / hotels.ctrip.com）。
- **人工门禁**：① 把本仓库放进客户端会扫描的 skills 目录并在客户端重新加载；② 客户端必须具备 browser-use 能力（复用已开浏览器，不另起窗口）；③ 酒店查询需要你在浏览器里登录携程。安装命令退出码 2 时停下，做完再重跑。
- **环境变量**：无。

## 快速上手

```bash
# 1. 克隆
git clone https://github.com/mysoloai/ctrip-travel-query.git
cd ctrip-travel-query

# 2. 前置依赖（Agent 先跑这条；退出码 0 才继续）
bash scripts/install_deps.sh

# 3. 装进客户端技能目录（脚本报 [todo] 时执行这一条，然后重载技能）
mkdir -p "$HOME/.agents/skills"
ln -s "$(pwd)" "$HOME/.agents/skills/ctrip-travel-query"
```

装好后直接用自然语言提问，例如"查 12 月 13 日杭州到珠海的机票，经济舱"、"这班高铁还有票吗"、"帮我看看这家酒店 400 以内的双床房有没有"。技能会按 `SKILL.md` 的 URL 模板导航、读取并核对数据。

## 目录结构

```
ctrip-travel-query/
├── SKILL.md              # 技能主体：URL 模板、执行步骤、专项规则、Gotchas
├── scripts/
│   └── install_deps.sh   # 依赖自检 / 人工门禁提示（0/1/2 退出码）
├── LICENSE
└── README.md
```

## 开发说明

- **维护模式**：私用 + 开源两套。作者本地 `.user_skills/ctrip-travel-query` 继续日常使用，本仓是公开线；改动先在本地验证（真实查一次票），再同步到本仓，避免把未验证的规则推上去。
- **测试**：暂无自动化测试。验收方式是拿一个已知班次/酒店做一次真实查询，核对技能输出的价格与余票。
- **已知边界**：只做查询，不做预订/支付；跨 OTA 比价、行程方案规划不在范围内。

## 协议

本项目采用 [PolyForm Noncommercial 1.0.0](LICENSE)：可以自用、修改和再分发，不能用于商业用途。

## 免责

数据来自携程网页实时渲染，临期与促销标签可能变化，最终以下单页、航司与 12306 官方信息为准。技能不对查询结果的时效性与准确性作担保。
