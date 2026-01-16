# .claude/ 目錄結構說明

本目錄包含 Claude Code 的配置、指引和運行時文件。

## 目錄結構

```
.claude/
├── README.md                    # 本說明文件
├── settings.local.json          # Claude Code 本地設定
├── current-task.md              # 當前任務追蹤
│
├── agents/                      # Agent 指引（自包含的 Subagent prompts）
│   ├── error-collector.md
│   ├── fix-agent.md
│   ├── cto-agent.md
│   ├── contract-check.md
│   ├── documentation-check.md
│   └── e2e-runner.md
│
├── skills/                      # Skills（使用 Task tool 調用 Subagents）
│   ├── impl/SKILL.md           # /impl - TDD + Agent 協作
│   ├── review/SKILL.md         # /review - 並行審查
│   └── ship/SKILL.md           # /ship - 完整驗證
│
├── commands/                    # Commands（Markdown 指引）
│   ├── breakdown.md            # /breakdown - 拆分 Epic
│   ├── e2e-mobile.md           # /e2e-mobile - Mobile E2E 測試
│   └── local-test-ios.md       # /local-test-ios - iOS 環境準備
│
├── hooks/                       # Claude Code Hooks
│   ├── auto-format.sh
│   └── update-snapshot-if-needed.sh
│
├── archive/                     # 歸檔文件
│   └── commands/               # 舊版 Commands
│       ├── impl.md
│       ├── review.md
│       └── ship.md
│
└── runtime/                     # 運行時文件（gitignored）
    ├── error-reports/          # Error Collector 輸出
    ├── fix-attempts/           # Fix Agent 嘗試記錄
    ├── diagnostics/            # CTO Agent 診斷報告
    ├── review-reports/         # Code Review 報告
    ├── contract-checks/        # Contract Check 報告
    ├── documentation-checks/   # Documentation Check 報告
    └── e2e-reports/            # E2E 測試報告
```

## 文件說明

### 核心配置

- **`settings.local.json`** - Claude Code 本地設定（不提交到 Git）
- **`current-task.md`** - 當前任務狀態追蹤

### Agent 指引（`.claude/agents/`）

自包含的 Subagent prompts，包含：
- 明確的輸入參數表格
- 詳細的執行步驟
- 明確的完成信號格式
- 不依賴外部上下文

由 Skills 透過 Task tool 調用。

### Skills（`.claude/skills/`）

使用 Task tool **強制調用 Subagents** 的主流程編排：

- **`/impl`** - TDD 實作 + Agent 協作，完成後自動執行 `/review`
- **`/review`** - 並行審查（Opus + Contract + Documentation），完成後自動執行 `/ship`
- **`/ship`** - 完整驗證 + STATE 更新 + Merge

### Commands（`.claude/commands/`）

Markdown 指引，主 AI 閱讀後執行（不調用 Subagents）：

- **`/breakdown`** - 拆分 Epic 成子 Issues
- **`/e2e-mobile`** - 執行 Mobile E2E 測試
- **`/local-test-ios`** - iOS 本地測試環境準備

### 運行時文件（`.claude/runtime/`）

**重要**：這些報告是**工作成果的一部分**，應該提交到 Git。

Agent 執行時產出的報告存放在這裡：

- **`error-reports/`** - Error Collector 收集的錯誤資訊（JSON）
- **`fix-attempts/`** - Fix Agent 的修復嘗試記錄（JSON）
- **`diagnostics/`** - CTO Agent 的診斷報告（Markdown）
- **`review-reports/`** - Code Review 報告（JSON + Markdown）
- **`contract-checks/`** - API Contract 檢查報告（JSON）
- **`documentation-checks/`** - 文檔完整性檢查報告（JSON）
- **`e2e-reports/`** - E2E 測試報告（Markdown）

### 歸檔文件（`.claude/archive/`）

已棄用或歷史參考的文件：

- **`archive/commands/`** - 舊版 Commands（已轉為 Skills）

## Skills vs Commands

| 類型 | 位置 | 特性 | 執行方式 |
|------|------|------|---------|
| **Skills** | `.claude/skills/` | 使用 Task tool 強制調用 Subagents | 確保 Agent 協作流程真正執行 |
| **Commands** | `.claude/commands/` | Markdown 指引 | 主 AI 閱讀後執行 |

## Git 管理

### 提交到 Git

- `agents/`, `skills/`, `commands/`, `hooks/` - 提交
- `current-task.md` - 提交（追蹤當前任務）
- `README.md` - 提交（本說明文件）
- **`runtime/`** - **提交**（記錄 Agent 協作過程和診斷報告）

**為什麼 runtime/ 要提交到 Git？**
- 記錄每個 Issue 的解決過程
- 保留 Agent 協作的歷史記錄
- 提供診斷報告的追溯性
- 作為學習和參考資料

### 不提交到 Git（`.gitignore`）

- `settings.local.json` - 本地設定

## 維護規則

1. **Agent 指引必須自包含**：可以直接作為 Subagent 的 prompt 使用
2. **Skills 必須使用 Task tool**：確保 Agent 協作流程真正執行
3. **運行時文件必須放在 `runtime/` 子目錄**：不要散落在根目錄
4. **報告文件命名規範**（重要！）：
   - **標準格式**：`{issue_number}-{report_type}-{sequence_or_status}.{ext}`
   - **範例**：
     - `170-error-report-2026-01-12T09-30-00.json`
     - `170-fix-attempt-1.json`
     - `170-cto-diagnosis.md`
     - `170-contract-check-pass.md`
   - **詳細規範**：請參考 `.claude/NAMING-CONVENTION.md`
5. **提交 runtime/ 報告**：每個 Issue 完成時，相關的 runtime/ 報告應該一起提交到 Git
