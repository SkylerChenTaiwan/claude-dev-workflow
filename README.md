# Claude Dev Workflow

一套完整的 Claude Code 開發流程，使用 Skills + Agent 協作架構，實現從規劃到部署的全自動執行鏈。

## 特色

- **五階段全自動執行鏈**：/open → /design → /impl → /review → /ship
- **Agent 協作架構**：使用 Haiku + Sonnet + Opus 三層協作，自動修復測試錯誤
- **TDD 導向**：強制先寫測試再實作的開發規範
- **Contract-first**：先定義 API 規格，再實作程式碼
- **STATE 文件系統**：讓 AI 快速了解專案狀態
- **Snapshot 機制**：程式碼結構地圖，幫助快速定位檔案

## 快速開始

### 1. Clone 到你的專案

```bash
# 方法 1：直接複製文件
git clone https://github.com/SkylerChenTaiwan/claude-dev-workflow.git
cp -r claude-dev-workflow/.claude your-project/
cp -r claude-dev-workflow/STATE your-project/
cp -r claude-dev-workflow/.snapshots your-project/
cp claude-dev-workflow/CLAUDE.md your-project/

# 方法 2：使用 degit（不包含 git 歷史）
npx degit SkylerChenTaiwan/claude-dev-workflow your-project-workflow
```

### 2. 設定 GitHub Labels

```bash
# 在你的專案目錄執行
gh label create "type:bug" --color "d73a4a" --description "程式有錯誤"
gh label create "type:feature" --color "0075ca" --description "新功能"
gh label create "type:enhancement" --color "a2eeef" --description "改進現有功能"
gh label create "type:test" --color "7057ff" --description "測試相關"
gh label create "type:refactor" --color "e4e669" --description "重構"
gh label create "type:chore" --color "fef2c0" --description "維護工作"
gh label create "spike" --color "fbca04" --description "需要研究設計"
gh label create "epic" --color "3e4b9e" --description "追蹤多個子 Issue"
gh label create "status:draft" --color "ededed" --description "草稿"
gh label create "status:designing" --color "bfd4f2" --description "設計中"
gh label create "status:ready" --color "0e8a16" --description "可以開始"
gh label create "status:in-progress" --color "1d76db" --description "進行中"
gh label create "status:blocked" --color "b60205" --description "被卡住"
gh label create "scope:frontend" --color "c5def5" --description "前端"
gh label create "scope:backend" --color "bfdadc" --description "後端"
```

### 3. 填寫 STATE 文件

根據你的專案填寫以下文件：

- `STATE/overview.md` - 專案總覽
- `STATE/spec.md` - 功能規格
- `STATE/api-contract.yaml` - API Contract
- `.snapshots/index.json` - 專案結構

### 4. 開始使用

在 Claude Code 中執行：

```
/open 我想新增一個功能...
```

## 核心概念

### Skills + Agent 協作架構

本工作流程使用 **Skills + Agent 協作模式**：

```
Skills（主流程編排）
  ↓ 使用 Task tool
Subagents（獨立上下文窗口）
  ↓ 執行任務
產出報告 → 主流程整合
```

**關鍵特性**：
- **Skills** 在當前對話中執行，負責流程編排
- **Subagents** 在獨立上下文窗口中執行，保持主對話窗口清潔
- **Task tool** 強制調用，確保 Agent 協作流程真正執行

### Agent 角色

| Agent | 角色 | 職責 | 模型 | 執行方式 |
|-------|------|------|------|---------|
| **Error Collector** | 實習生 | 執行測試、收集錯誤資訊 | Haiku | 背景 |
| **Fix Agent** | 工程師 | 分析問題、嘗試修復（最多2次） | Sonnet | 背景 |
| **CTO Agent** | 技術長 | 診斷困難問題、親自修復、Code Review | Opus | 前台 |
| **Contract Check** | 實習生 | 檢查 API Contract 一致性 | Haiku | 背景 |
| **Documentation Check** | 實習生 | 檢查文檔完整性 | Haiku | 背景 |
| **E2E Test Runner** | 實習生 | 執行 E2E 測試 | Haiku | 背景 |

### 迭代修復流程

當測試失敗時，自動觸發以下流程：

```
測試失敗
  ↓
[Step 1] Error Collector（Haiku）
  ├─ 執行測試、收集錯誤資訊
  └─ 產出結構化錯誤報告（JSON）
  ↓
[Step 2] Fix Agent（Sonnet）- 第 1 次嘗試
  ├─ 分析錯誤報告、執行修復
  └─ 重新測試（成功 → 結束；失敗 → 繼續）
  ↓
[Step 3] Fix Agent（Sonnet）- 第 2 次嘗試
  ├─ 調整策略、再次修復
  └─ 重新測試（成功 → 結束；失敗 → 升級）
  ↓
[Step 4] CTO Agent（Opus）- 診斷並親自修復
  ├─ 閱讀 Sonnet 的嘗試記錄
  ├─ 深入分析問題根因
  ├─ **親自動手修復**（不只是給建議）
  └─ 重新測試（成功 → 結束；失敗 → 繼續診斷）
```

## 五階段全自動執行鏈

```
階段 1：快速問題理解（/open Skill）
  ├─ 【立即】創建 Issue (status:draft)
  ├─ 快速澄清（如需要）
  └─ 詢問用戶是否開始設計 → 自動執行 /design
    ↓
階段 2：深入設計與研究（/design Skill）
  ├─ Research（WebSearch + WebFetch）
  ├─ 定義 User Stories + Verification Criteria
  ├─ 更新 Issue body（完整設計規格）
  └─ 用戶確認設計 → 更新為 status:ready
    ↓
階段 3：實作（/impl Skill）
  ├─ 創建 Worktree（隔離環境）
  ├─ TDD 循環（紅燈 → 綠燈 → 重構）
  ├─ 測試失敗 → 迭代修復流程（Haiku → Sonnet → Opus）
  └─ 完成 → **自動執行 /review**
    ↓
階段 4：審查（/review Skill）
  ├─ **並行調用 3 個 Subagents**
  │   ├─ Opus Code Review（前台）
  │   ├─ Contract Check（背景）
  │   └─ Documentation Check（背景）
  ├─ 整合結果
  ├─ 發現問題 → Sonnet 修復 → Opus 重審
  └─ 通過 → **自動執行 /ship**
    ↓
階段 5：交付（/ship Skill）
  ├─ 執行所有測試（單元 + E2E）
  ├─ 測試失敗 → 迭代修復流程
  ├─ **STATE 文件更新檢查**（強制）
  ├─ Merge 到 develop
  ├─ 清理 Worktree
  └─ 關閉 Issue
```

**自動化邏輯**：
- `/open` → `/design` → `/impl` → `/review` → `/ship` **全自動執行**
- 只在關鍵決策點停下來詢問用戶

## 目錄結構

```
your-project/
├── CLAUDE.md                    # 開發規範（必讀）
├── .claude/
│   ├── skills/                  # Skills（主流程編排）
│   │   ├── open/               # 快速問題理解 + Issue 創建
│   │   ├── design/             # 技術調研 + User Stories + 驗證標準設計
│   │   ├── verify-design/      # 研究複雜驗證場景的測試方法
│   │   ├── impl/               # 實作（TDD + Agent 協作）
│   │   ├── review/             # Opus 審查 + 自動修復
│   │   └── ship/               # 完整驗證 + STATE 更新 + 部署
│   ├── agents/                  # Agent 指引（自包含的 Subagent prompts）
│   │   ├── error-collector.md  # 執行測試、收集錯誤資訊
│   │   ├── fix-agent.md        # 分析問題、嘗試修復
│   │   ├── cto-agent.md        # 診斷困難問題、親自修復、Code Review
│   │   ├── contract-check.md   # 檢查 API Contract 一致性
│   │   ├── documentation-check.md  # 檢查文檔完整性
│   │   └── e2e-runner.md       # 執行 E2E 測試
│   ├── hooks/                   # Claude Code Hooks
│   │   ├── auto-format.sh      # 自動格式化
│   │   └── update-snapshot-if-needed.sh  # 自動更新 snapshot
│   ├── commands/                # 自定義 Commands（Markdown 指引）
│   ├── archive/                 # 歸檔的舊 Commands
│   ├── runtime/                 # 執行時產生的報告
│   │   ├── error-reports/      # 錯誤報告
│   │   ├── fix-attempts/       # 修復嘗試記錄
│   │   ├── review-reports/     # Code Review 報告
│   │   ├── contract-checks/    # Contract 檢查報告
│   │   └── documentation-checks/  # 文檔檢查報告
│   ├── NAMING-CONVENTION.md    # 命名規範
│   ├── README.md               # .claude 目錄說明
│   └── current-task.md         # 當前任務進度
├── STATE/
│   ├── overview.md             # 系統總覽
│   ├── spec.md                 # 功能規格
│   ├── api-contract.yaml       # API Contract
│   ├── tests.md                # 測試清單
│   ├── decisions.md            # 技術決策記錄（索引）
│   ├── decisions/              # 技術決策記錄（ADR）
│   ├── modules.md              # 模組清單
│   └── developing/             # 開發中的規劃文件
└── .snapshots/
    └── index.json              # 專案結構索引
```

## 指令說明

| 指令 | 用途 | 產出 |
|------|------|------|
| `/open "任務"` | 快速問題理解 + Issue 創建 | Issue (status:draft) |
| `/design #123` | 技術調研 + User Stories + 驗證標準設計 | 完整設計規格（更新 Issue body） |
| `/verify-design #123` | 研究複雜驗證場景的測試方法 | 驗證方法研究報告 |
| `/impl #123` | 實作（TDD + Agent 協作） | 程式碼 + 測試 |
| `/review #123` | Opus 審查 + 自動修復 | Code Review 通過 |
| `/ship #123` | 完整驗證 + STATE 更新 + 部署 | merge + 關閉 Issue |

## TDD 規則

這個工作流程強制執行 TDD（測試驅動開發）：

1. **先寫測試**（紅燈）
2. **確認測試失敗**
3. **實作程式碼**（綠燈）
4. **測試失敗處理**：自動觸發迭代修復流程（Haiku → Sonnet → Opus）
5. **重構**
6. **Commit**

每個 Issue 必須包含：
- 驗收條件
- 測試策略
- 測試檔案路徑

## Contract-first 原則

所有 API 變更必須：

1. 先更新 `STATE/api-contract.yaml`
2. 再實作程式碼
3. `/review` 時驗證一致性

## Git 工作流程

### 分支命名

```
issue/123-fix-login-error    # 一般 Issue
wp/001-feature-name          # Epic 的子任務
```

### 使用 Worktree

這個工作流程使用 git worktree 來隔離工作環境：

```bash
# 創建 worktree（由 /impl Skill 自動執行）
git worktree add ../project-123 -b issue/123-xxx origin/develop

# 清理 worktree（由 /ship Skill 自動執行）
git worktree remove ../project-123 --force
```

## 自訂化

### 修改 CLAUDE.md

根據你的專案需求調整：
- 語言原則（預設繁體中文）
- 資料庫操作規則（根據你使用的 ORM）
- Labels 設定
- Git 分支策略

### 修改 Snapshot

根據你的專案結構調整 `.snapshots/index.json`：
- 更新 `quickNav` 指向正確的檔案
- 更新 `namingConventions`

### 新增專屬 Commands

在 `.claude/commands/` 新增自己的 slash command（Markdown 指引）。

範例結構：
```markdown
# /your-command - 說明

你的指令內容...

## 參數

$ARGUMENTS
```

### 新增專屬 Skills

在 `.claude/skills/your-skill/` 新增自己的 Skill（使用 Task tool 調用 Subagents）。

範例結構：
```markdown
# /your-skill - 說明

[具體的執行步驟，包含如何使用 Task tool 調用 Subagents]

## 參數

$ARGUMENTS
```

## Hooks 與自動化

### Claude Code Hooks

位於 `.claude/hooks/`：

- `auto-format.sh` - Edit/Write 後自動格式化
- `update-snapshot-if-needed.sh` - 新增模組後自動更新 snapshot

### Git Hooks（需手動設置）

建議設置以下 Git Hooks：

- `pre-commit` - commit 前格式化 staged files
- `post-commit` - commit 後背景執行相關測試
- `pre-push` - push 前執行所有測試

### GitHub Actions Workflows（需手動設置）

建議設置以下 Workflows：

- Issue 關閉時檢查 STATE 文件是否同步
- PR merge 時自動更新 snapshot

## 常見問題

### Q: 如何開始新任務？

在 Claude Code 中執行 `/open "任務描述"`，然後跟隨工作流程。

### Q: 測試失敗怎麼辦？

不用擔心，迭代修復流程會自動處理：
1. Haiku 收集錯誤資訊
2. Sonnet 嘗試修復（最多 2 次）
3. 仍失敗則升級到 Opus 診斷並親自修復

### Q: 如何自定義工作流程？

1. 修改 `CLAUDE.md` 調整規範
2. 在 `.claude/skills/` 新增自己的 Skill
3. 在 `.claude/commands/` 新增自己的 Command
4. 在 `.claude/agents/` 新增自己的 Agent

### Q: 為什麼不使用內建 Plan Mode？

內建 Plan Mode（Shift+Tab）會繞過我們的 Create Issue First 流程，且會做深入研究導致跳過 /design 階段。請使用自定義的 `/open` Skill。

## 進階功能

### 會話開始檢查清單

每次開始新對話時，Claude 會自動檢查：
1. 當前任務（`.claude/current-task.md`）
2. Worktree 狀態
3. 當前分支

確保不會遺漏未完成的工作。

### 三層驗證架構

```
Layer 1: User Stories（使用場景）
  ├─ Happy Paths（正常流程）
  ├─ Alternative Paths（替代流程）
  └─ Edge Cases（邊緣情況）
    ↓
Layer 2: Verification Criteria（驗證標準）
  └─ 每個 User Story 的明確驗收條件
    ↓
Layer 3: Verification Methods（驗證方法）
  ├─ 自動化測試（單元/整合/E2E）
  ├─ 測試工具選擇
  └─ 手動驗證步驟
```

## 貢獻

歡迎提交 Issue 和 PR 來改進這個工作流程！

## License

MIT

## 致謝

本工作流程基於 Claude Code 開發，感謝 Anthropic 提供強大的 AI 工具。
