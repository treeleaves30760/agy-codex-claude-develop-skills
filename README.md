# agy-codex-claude-develop-skills

一個 [Agent Skill](https://agentskills.io)：用 [pairmux](https://pairmux.treeleaves30760.com) 開三個真實終端，
讓三個 coding agent 接力完成一個開發需求——**Gemini 發想、GPT 規劃、Claude 實作**。

## 快速開始

**1. 安裝 skill**（預設裝到本機偵測到的全部 agent：Claude Code、Codex、Antigravity）

```bash
curl -fsSL https://raw.githubusercontent.com/treeleaves30760/agy-codex-claude-develop-skills/main/scripts/install.sh | sh
```

只裝到某一個 agent：

```bash
curl -fsSL https://raw.githubusercontent.com/treeleaves30760/agy-codex-claude-develop-skills/main/scripts/install.sh | sh -s -- -t claude-code   # 或 codex / agy
```

| `-t` | 安裝位置 |
|------|----------|
| `all`（預設） | 下列中家目錄存在者（`~/.claude`、`~/.codex` 或 `~/.agents`、`~/.gemini`） |
| `claude-code` | `~/.claude/skills/agy-codex-claude-develop/` |
| `codex` | `~/.agents/skills/agy-codex-claude-develop/` |
| `agy` | `~/.gemini/config/skills/agy-codex-claude-develop/` |

**2. 確認工具都在**（只檢查，不會替你安裝或登入）

```bash
~/.claude/skills/agy-codex-claude-develop/scripts/preflight.sh
```

需要：pairmux ≥ 1.6.0（`uv tool install pairmux`）、`agy`（已登入 Google）、`alc`（已設定 Codex profile，
`alc models` 列得出 GPT 模型）、Claude Code（帳號可用 Opus 5.5）、git。

**3. 啟動**：在你的專案目錄開啟 orchestrator agent（例如 `claude`），直接說：

> 用 agy-codex-claude-develop 幫我在這個 repo 加上 ○○，驗收條件是 △△。

想指定模型就一起說，例如：

> 用 agy-codex-claude-develop 做 ○○；發想用 gemini-4-carbon-high，規劃用 gpt-6.2-astra xhigh。

沒指定時 orchestrator 會先問一次，預設值如下。

## 流程

```text
            你（人類）── 選模型、選點子、核准計畫；隨時可 pairmux attach 接手
                │
         Orchestrator（載入本 skill 的 agent）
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

## 已知行為（實測：pairmux 1.6.0、agy 1.5.18、Claude Code 2.1.332）

- TUI 的權限／信任對話框不會讓 pairmux 進入 idle，重繪又會把文字切碎使 `--pattern` 抓不到，所以等待用
  `scripts/watch-stage.sh`：分段 `wait --note`，段與段之間檢查 `peek --screen`。
- `pairmux report` 的 note 要等 orchestrator 下次 `send` 給該終端才算已讀；先 send 再 watch。
- agy 的 sandbox 會擋 pairmux socket，第一次 `pairmux report` 會詢問，選「本對話允許 `pairmux` 開頭指令」。

## 開發

```bash
git clone https://github.com/treeleaves30760/agy-codex-claude-develop-skills && cd agy-codex-claude-develop-skills
scripts/install.sh --link    # 以 symlink 安裝，改 checkout 立即生效
scripts/validate.sh          # frontmatter、描述 ≤1024 字元、SKILL.md ≤220 行、連結、shell 語法、brief 格式
```

## License

MIT
