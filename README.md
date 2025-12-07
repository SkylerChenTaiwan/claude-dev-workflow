# Claude Dev Workflow

一套為 Claude Code 設計的開發流程模板，幫助你結構化地管理軟體開發任務。

## 特色

- **結構化的開發流程**：從規劃到實作到驗證的完整 slash commands
- **TDD 導向**：強制先寫測試再實作的開發規範
- **Contract-first**：先定義 API 規格，再實作程式碼
- **STATE 文件系統**：讓 AI 快速了解專案狀態
- **Snapshot 機制**：程式碼結構地圖，幫助快速定位檔案

## 快速開始

### 1. Clone 這個 repo 到你的專案

```bash
# 方法 1：直接複製文件
git clone https://github.com/YOUR_USERNAME/claude-dev-workflow.git
cp -r claude-dev-workflow/.claude your-project/
cp -r claude-dev-workflow/STATE your-project/
cp -r claude-dev-workflow/.snapshots your-project/
cp claude-dev-workflow/CLAUDE.md your-project/

# 方法 2：使用 degit
npx degit YOUR_USERNAME/claude-dev-workflow your-project-workflow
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
/plan 我想新增一個功能...
```

## 目錄結構

```
your-project/
├── CLAUDE.md                    # 開發規範（必讀）
├── .claude/
│   ├── commands/
│   │   ├── plan.md             # 開始規劃任務
│   │   ├── research.md         # 研究探索
│   │   ├── design.md           # 設計詳細規格
│   │   ├── breakdown.md        # 拆分任務
│   │   ├── impl.md             # 實作任務
│   │   ├── check.md            # 驗證實作
│   │   └── close.md            # 關閉 Issue
│   └── current-task.md         # 當前任務進度
├── STATE/
│   ├── overview.md             # 系統總覽
│   ├── spec.md                 # 功能規格
│   ├── api-contract.yaml       # API Contract
│   ├── tests.md                # 測試清單
│   ├── decisions.md            # 技術決策記錄
│   ├── modules.md              # 模組清單
│   ├── developing/             # 開發中的規劃文件
│   └── archived/               # 已完成的規劃文件
└── .snapshots/
    └── index.json              # 專案結構索引
```

## 開發流程

```
                    /plan
                      │
          ┌──────────┴──────────┐
          ▼                     ▼
    小任務 Issue           Spike Issue
          │                     │
          │                  /research
          │                     │
          │                  /design
          │                     │
          │                  /breakdown
          │                     │
          │              ┌──────┼──────┐
          ▼              ▼      ▼      ▼
        /impl          /impl  /impl  /impl
          │              │      │      │
        /check         /check /check /check
          │              │      │      │
        /close         /close /close /close
```

### 指令說明

| 指令 | 用途 | 使用時機 |
|------|------|---------|
| `/plan "任務"` | 開始規劃任務 | 收到新需求時 |
| `/research #spike` | 研究探索 | 任務需要調研時 |
| `/design #spike` | 設計規格 | 準備詳細設計時 |
| `/breakdown #spike` | 拆分任務 | 大任務需要拆分時 |
| `/impl #123` | 實作任務 | 開始寫程式碼時 |
| `/check #123` | 驗證實作 | 實作完成後驗證 |
| `/close #123` | 關閉 Issue | 驗證通過後 |

## TDD 規則

這個工作流程強制執行 TDD（測試驅動開發）：

1. **先寫測試**（紅燈）
2. **確認測試失敗**
3. **實作程式碼**（綠燈）
4. **重構**
5. **Commit**

每個 Issue 必須包含：
- 驗收條件
- 測試策略
- 測試檔案路徑

## Contract-first 原則

所有 API 變更必須：

1. 先更新 `STATE/api-contract.yaml`
2. 再實作程式碼
3. `/check` 時驗證一致性

## Git 工作流程

### 分支命名

```
issue/123-fix-login-error    # 一般 Issue
wp/001-feature-name          # Epic 的子任務
```

### 使用 Worktree

這個工作流程使用 git worktree 來隔離工作環境：

```bash
# 創建 worktree
git worktree add ../project-123 -b issue/123-xxx origin/develop

# 清理 worktree
git worktree remove ../project-123 --force
```

## 自訂化

### 修改 CLAUDE.md

根據你的專案需求調整：
- 語言原則（預設繁體中文）
- 資料庫操作規則（根據你使用的 ORM）
- Labels 設定

### 修改 Snapshot

根據你的專案結構調整 `.snapshots/index.json`：
- 更新 `quickNav` 指向正確的檔案
- 更新 `namingConventions`

### 新增專屬 Commands

在 `.claude/commands/` 新增自己的 slash command：

```markdown
# /your-command - 說明

你的指令內容...

## 參數

$ARGUMENTS
```

## License

MIT
