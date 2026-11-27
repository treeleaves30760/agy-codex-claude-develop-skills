# agy-codex-claude-develop — Gemini 發想、GPT 規劃、Claude 實作的多 AI 開發 Skill

[English](README.md) · **繁體中文**

![Ideate with Gemini, plan with GPT, build with Claude — orchestrated through pairmux](assets/promo/og-1280x640.png)

[![CI](https://github.com/treeleaves30760/agy-codex-claude-develop-skills/actions/workflows/ci.yml/badge.svg)](https://github.com/treeleaves30760/agy-codex-claude-develop-skills/actions/workflows/ci.yml)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
![Agent Skill](https://img.shields.io/badge/Agent%20Skill-SKILL.md-8b5cf6)
![Works with KohakuTerrarium](https://img.shields.io/badge/works%20with-KohakuTerrarium-2ea44f)

一個開源的 [Agent Skill](https://agentskills.io)（`SKILL.md`）：用 [pairmux](https://pairmux.treeleaves30760.com)
開三個真實終端，讓三個 AI coding agent 接力完成一個開發需求——**Antigravity（Gemini 4）發想、
GPT‑6.2‑Astra 規劃與審查、Claude Opus 5.5 實作**。你只要選點子、核准計畫；任何一個終端都能隨時接手。
Claude Code、Codex CLI、Antigravity CLI，或 [KohakuTerrarium（生態瓶）](#在-kohakuterrarium生態瓶裡使用) 的 creature 都能當 orchestrator。

## 快速開始

### 1. 安裝 skill

任選一種。**預設裝到全部**（Claude Code、Codex、Antigravity），也可以只指定其中一個。

**A. npx skills**（[vercel-labs/skills](https://github.com/vercel-labs/skills)，需 Node.js）

```bash
# 全部：Claude Code + Codex + Antigravity（KohakuTerrarium 會讀同樣的資料夾）
npx skills add treeleaves30760/agy-codex-claude-develop-skills -g -a claude-code -a codex -a antigravity -y

# 只裝一個（換成 codex 或 antigravity）
npx skills add treeleaves30760/agy-codex-claude-develop-skills -g -a claude-code -y
```

`-g` 裝到使用者層級（省略則裝進目前專案）；`--copy` 改用複製而非 symlink；`--all` 會裝到 npx skills 支援的所有 agent。

**B. 一行 shell 安裝**（不需 Node.js）

```bash
# 全部（偵測到的 agent）
curl -fsSL https://raw.githubusercontent.com/treeleaves30760/agy-codex-claude-develop-skills/main/scripts/install.sh | sh

# 只裝一個（claude-code / codex / agy / kohakuterrarium）
curl -fsSL https://raw.githubusercontent.com/treeleaves30760/agy-codex-claude-develop-skills/main/scripts/install.sh | sh -s -- -t claude-code
```

**C. git clone**（想追最新版或改 skill）

```bash
git clone https://github.com/treeleaves30760/agy-codex-claude-develop-skills
cd agy-codex-claude-develop-skills
scripts/install.sh            # 全部；-t <agent> 指定一個；--link 以 symlink 追蹤 checkout
```

| agent | 安裝位置 |
|-------|----------|
| Claude Code | `~/.claude/skills/agy-codex-claude-develop/` |
| Codex CLI | `~/.agents/skills/agy-codex-claude-develop/` |
| Antigravity（agy） | `~/.gemini/config/skills/agy-codex-claude-develop/` |
| KohakuTerrarium | 直接讀 `~/.claude/skills`、`~/.agents/skills`；`-t kohakuterrarium` 則裝到 `~/.kohakuterrarium/skills/` |

建議一併安裝 pairmux 本身的 skill，讓 orchestrator 熟悉 pairmux 操作：
`npx skills add treeleaves30760/pairmux-skills -g -a claude-code -a codex -a antigravity -y`（或 `pairmux skill install -t all`）。

### 2. 確認工具都在

```bash
~/.claude/skills/agy-codex-claude-develop/scripts/preflight.sh   # 只檢查，不會替你安裝或登入
```

需要：pairmux ≥ 1.6.0（`uv tool install pairmux`）、`agy`（已登入 Google）、`alc`（已設定 Codex profile，
`alc models` 列得出 GPT 模型）、Claude Code（帳號可用 Opus 5.5）、git。

### 3. 啟動

在你的專案目錄開啟 orchestrator agent（例如 `claude`），直接說：

> 用 agy-codex-claude-develop 幫我在這個 repo 加上 ○○，驗收條件是 △△。

想指定模型就一起說：

> 用 agy-codex-claude-develop 做 ○○；發想用 gemini-4-carbon-high，規劃用 gpt-6.2-astra xhigh。

沒指定時 orchestrator 會先問一次，預設值如下。

## 流程

```text
            你（人類）── 選模型、選點子、核准計畫；隨時可 pairmux attach 接手
                │
         Orchestrator（載入本 skill 的 agent：Claude Code、Codex、agy、KohakuTerrarium creature）
          │ pairmux new / send / watch            ▲ pairmux report
  ┌───────┼──────────────────────┬────────────────┘
  ▼       ▼                      ▼
ideate   plan                   build
agy      alc claude --codex     claude（Opus 5.5, medium）
發想 →   規劃（GPT）→ 審查       實作
  └──── .acc/<run>/01-ideas.md → 02-plan.md → 03-implementation.md → 04-review.md
```

| 階段 | 工具 | 預設模型 | 可選 | 產出 |
|------|------|----------|------|------|
| 1 發想 | Antigravity CLI `agy` | `gemini-4-neon-high` | `gemini-4-neon-{low,medium,high,xhigh}`、`gemini-4-carbon-{low,medium,high}` | `01-ideas.md`：3–5 個方案、比較表、建議 |
| 2 規劃 | `alc claude --codex` | `gpt-6.2-astra`，effort `max` | `alc models` 列出的任一模型與 effort | `02-plan.md`：步驟、檔案、測試指令、驗收、風險 |
| 3 實作 | Claude Code | `claude-opus-5-5`，effort `medium` | 任一 Claude 模型／effort | 程式碼 ＋ `03-implementation.md` |
| 4 審查 | 同一個 planner | — | 可關閉 | `04-review.md`：BLOCKING／NIT，最多兩輪修正 |

選擇會以環境變數傳給啟動腳本：`ACC_AGY_MODEL`、`ACC_AGY_EFFORT`、`ACC_PLANNER_MODEL`、`ACC_PLANNER_EFFORT`、
`ACC_IMPL_MODEL`、`ACC_IMPL_EFFORT`（見 [launch.md](skills/agy-codex-claude-develop/references/launch.md)）。

## 設計原則

- **全部是官方互動式 CLI，用你自己的登入**。pairmux 只是替你在三個終端打字、讀畫面，跟你自己開三個 tab
  手動操作是同一件事；skill 明令不得讀取／複製 token、不得直接打 provider API、不得自動化登入。
  登入／憑證畫面一律交還給人（`pairmux wait --human`）。
- **控制只往下、結果只往上**：三個 agent 彼此不直接溝通，全部經 orchestrator 轉送；agent 只用
  `pairmux report` 回報。隨時可以 `pairmux attach build`（或 `pairmux tui`）接手。
- **模型釘死並在畫面上驗證**：`launch-*.sh` 指定模型，並清掉會偷換模型的環境變數（例如在 `alc` 裡跑時
  繼承的 `ANTHROPIC_BASE_URL`/`ANTHROPIC_MODEL`）；送工作前 orchestrator 必須在 banner 確認模型。
- **檔案是交接介面**：每份產出以 `<!-- acc:done -->` 結尾；報告只是指標，orchestrator 自己讀檔、自己跑測試。
- **人類關卡預設開啟**；單一寫入者（只有 implementer 改原始碼）；問答與修正回合都有上限。

## 在 KohakuTerrarium（生態瓶）裡使用

[**KohakuTerrarium**](https://github.com/Kohaku-Lab/KohakuTerrarium)（生態瓶）是用來建構、組合 agent（creature）的框架，
內建 CLI、TUI、Web dashboard 與桌面 app。本 skill 讓**生態瓶裡的 creature 當 orchestrator**，去操控你熟悉的
傳統 coding agent（Claude Code、Codex、Antigravity）——每個 agent 都保留自己原生的 TUI、在 pairmux 終端裡可隨時觀看、接手。
喜歡生態瓶的編排能力、但寫程式時仍偏好傳統 TUI 的人，可以兩者兼得。

```bash
uv tool install kohakuterrarium        # 或 pip install kohakuterrarium
kt install @kt-biome                   # 官方 creature 套件
kt run @kt-biome/creatures/swe --llm codex/gpt-6.1-sol
# 然後說：「用 agy-codex-claude-develop 幫我在這個 repo 加上 ○○」
```

- 不需額外設定：KohakuTerrarium 會自動發現 `~/.claude/skills`、`~/.agents/skills`、`~/.kohakuterrarium/skills`
  與專案 `.kt/skills` 裡的 skill。
- 實測（KohakuTerrarium 2.2.4、kt-biome 4.1.0）：`swe` creature 讀了 SKILL.md、跑 `preflight.sh`、用 pairmux
  開出 Claude Code、從 banner 讀到「Opus 5.5 with medium effort」後自行關閉。
- creature 的 `bash` 工具 timeout 要大於 `watch-stage.sh` 的 budget（或請它分短段等待）。
- 若你用 pairmux 操作 `kt` 本身，送出要分兩步：`pairmux send kt --text "…"` 再 `pairmux send kt --key Enter`。

## 已知行為（實測：pairmux 1.6.0、agy 1.5.18、Claude Code 2.1.332）

- TUI 的權限／信任對話框不會讓 pairmux 進入 idle，重繪又會把文字切碎使 `--pattern` 抓不到，所以等待用
  `scripts/watch-stage.sh`：分段 `wait --note`，段與段之間檢查 `peek --screen`。
- `pairmux report` 的 note 要等 orchestrator 下次 `send` 給該終端才算已讀；先 send 再 watch。
- agy 的 sandbox 會擋 pairmux socket，第一次 `pairmux report` 會詢問，選「本對話允許 `pairmux` 開頭指令」。

## FAQ

**這跟直接叫一個 agent 做完有什麼不同？** 三個不同廠牌的模型各做最擅長的事，而且彼此交叉檢查：GPT 審查
Claude 寫的 diff（實測抓到 Unicode 大小寫轉換的 bug 並退回修正）。每一步都有落地檔案，可追溯、可重跑。

**會違反各家服務條款嗎？** 本 skill 只透過各家官方 CLI、以你本人的登入、在你自己的機器上互動使用，
等同你自己開三個終端 tab 操作；不擷取 token、不直接呼叫 API、不共用帳號。請自行確認並遵守各服務條款與用量限制。

**一定要三個工具都有嗎？** 是。缺任何一個 `preflight.sh` 會直接告訴你缺什麼；模型可以換，工具角色不變。

**哪些 agent 能當 orchestrator？** 任何能讀 `SKILL.md`、能執行 shell 指令的 agent；實測過 Claude Code 與 KohakuTerrarium。

## 開發

```bash
git clone https://github.com/treeleaves30760/agy-codex-claude-develop-skills && cd agy-codex-claude-develop-skills
scripts/install.sh --link    # 以 symlink 安裝，改 checkout 立即生效
assets/promo/render.sh       # 重新產生宣傳圖（需 Google Chrome）
scripts/validate.sh          # frontmatter、描述 ≤1024 字元、SKILL.md ≤220 行、連結、shell 語法、brief 格式
```

## License

MIT
