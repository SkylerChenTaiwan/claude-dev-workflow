# /review Skill

**用途**：Code Review + Contract Check + Documentation Check（並行執行）

**觸發時機**：
- `/impl` 完成後自動執行
- 或手動執行：`/review #123`

---

## 輸入參數

**`$ARGUMENTS`**：GitHub Issue 號碼（例如：`123`）

---

## 執行步驟

### 1. 讀取 Issue 資訊

```bash
gh issue view $ARGUMENTS --json title,body,labels
```

從 Issue 資訊中獲取：
- Issue 標題
- 相關的 Scope（frontend/backend）

### 2. 切換到 Worktree

```bash
# 查看所有 worktree
git worktree list

# 切換到對應的 worktree
cd ../luckSeeker-$ARGUMENTS
```

**檢查**：
- 確認當前在正確的 worktree 中
- 確認分支名稱符合 `issue/$ARGUMENTS-xxx`

### 3. 識別變更的檔案

```bash
# 取得所有變更的檔案（相對於 main）
git diff main...HEAD --name-only
```

**分類檔案**：
- 後端：`src/app/`, `src/domain/`, `src/infrastructure/`
- 前端：`mobile/src/`
- 測試：`*.spec.ts`, `*.test.tsx`, `*.e2e-spec.ts`
- 文檔：`STATE/`, `*.md`

### 4. 🚨 立即並行調用 3 個 Subagents

🚨 **強制並行執行（不能手動審查）**

**現在立即在單個訊息中發送 3 個 Task tool 調用，實現真正的並行執行！**

- ❌ **禁止手動審查**：不能自己讀 code、自己檢查、自己寫報告
- ✅ **強制並行調用**：必須在同一個訊息中發送 3 個 Task tool 調用
- ⚠️ **違反此規則 = Skill 執行失敗**

---

#### Subagent 1：Opus Code Review（前台，深度審查）

**Task tool 參數**：
- description: "Code Review #$ARGUMENTS"
- subagent_type: "general-purpose"
- model: "opus"
- run_in_background: false
- prompt: "讀取 `.claude/agents/cto-agent.md` 中的 Code Review 部分了解審查維度。Issue #$ARGUMENTS。Working Directory: [當前 worktree 絕對路徑]。審查變更的檔案（邏輯、架構、安全、效能、測試、品質），產出報告到 `.claude/runtime/review-reports/`。"

---

#### Subagent 2：Contract Check（背景，Haiku）

**Task tool 參數**：
- description: "Contract Check #$ARGUMENTS"
- subagent_type: "general-purpose"
- model: "haiku"
- run_in_background: true
- prompt: "讀取 `.claude/agents/contract-check.md` 了解檢查步驟。Issue #$ARGUMENTS。Working Directory: [當前 worktree 絕對路徑]。檢查 API 是否符合 STATE/api-contract.yaml，產出報告到 `.claude/runtime/contract-checks/`。"

---

#### Subagent 3：Documentation Check（背景，Haiku）

**Task tool 參數**：
- description: "Documentation Check #$ARGUMENTS"
- subagent_type: "general-purpose"
- model: "haiku"
- run_in_background: true
- prompt: "讀取 `.claude/agents/documentation-check.md` 了解檢查標準。Issue #$ARGUMENTS。Working Directory: [當前 worktree 絕對路徑]。檢查 JSDoc 和 Storybook Stories，產出報告到 `.claude/runtime/documentation-checks/`。"

---

**✅ 確認**：你是否已經在同一個訊息中發送了 3 個 Task tool 調用？
- YES → 等待 3 個 Subagents 完成，繼續步驟 5
- NO → **立即在單個訊息中發送 3 個 Task tool 調用，實現並行執行！**

---

### 5. 等待 Subagents 完成

使用 TaskOutput tool 讀取 3 個 Subagents 的輸出：

```bash
# 讀取 Code Review 報告
TaskOutput [code-review-task-id]

# 讀取 Contract Check 報告
TaskOutput [contract-check-task-id]

# 讀取 Documentation Check 報告
TaskOutput [documentation-check-task-id]
```

### 6. 整合結果

**讀取報告檔案**：

```bash
Read .claude/runtime/review-reports/${ISSUE_NUMBER}-code-review-${STATUS}.md
Read .claude/runtime/contract-checks/${ISSUE_NUMBER}-contract-check-${STATUS}.md
Read .claude/runtime/documentation-checks/${ISSUE_NUMBER}-doc-check-${STATUS}.json
```

**產出整合報告**：

```json
{
  "issueNumber": "$ARGUMENTS",
  "timestamp": "[ISO 8601]",
  "codeReview": {
    "status": "pass|fail",
    "critical": 0,
    "major": 2,
    "minor": 5,
    "reportPath": ".claude/runtime/review-reports/${ISSUE_NUMBER}-code-review-${STATUS}.md"
  },
  "contractCheck": {
    "status": "pass|fail",
    "issues": 1,
    "reportPath": ".claude/runtime/contract-checks/${ISSUE_NUMBER}-contract-check-${STATUS}.md"
  },
  "documentationCheck": {
    "status": "pass|fail",
    "errors": 0,
    "warnings": 3,
    "reportPath": ".claude/runtime/documentation-checks/${ISSUE_NUMBER}-doc-check-${STATUS}.json"
  },
  "overallStatus": "pass|needs_fix",
  "summary": "整體審查結果摘要"
}
```

**將整合報告寫入**：

```bash
Write .claude/runtime/review-reports/integrated-[timestamp].json
```

### 7. 判斷是否需要修復

**通過條件**（全部滿足）：
- Code Review 沒有 critical 或 major 問題
- Contract Check 通過
- Documentation Check 沒有 error（warning 可接受）

**需要修復**（任一條件）：
- Code Review 有 critical 或 major 問題
- Contract Check 發現不一致
- Documentation Check 有 error

---

## 修復循環（如需要）

### 8.1 收集所有問題

從 3 個報告中提取所有需要修復的問題：

```
問題清單：
1. [Code Review - Critical] src/app/xxx/xxx.service.ts:42 - SQL Injection 風險
2. [Contract Check] src/app/yyy/dto/yyy.dto.ts - 缺少 `email` 欄位
3. [Documentation] mobile/src/components/Button/Button.tsx - 缺少 Storybook Stories
...
```

### 8.2 Sonnet 執行修復

逐個問題修復：

```bash
# 1. 讀取相關檔案
Read [problem-file]

# 2. 分析問題
# ...

# 3. 執行修復
Edit [problem-file]

# 4. Commit 修復
git add [problem-file]
git commit -m "fix: [問題描述] (#$ARGUMENTS)

- [修復內容]

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

**每修復一個問題就 commit 一次**。

### 8.3 Opus 重新審查修復

修復完成後，重新調用 Opus Code Review：

**使用 Task tool**：

```
Task Name: "Re-review #$ARGUMENTS"
Subagent Type: "general-purpose"
Model: "opus"
Run in Background: false
```

**Prompt**：

```
你是 Code Review Agent（技術長）。

上一輪審查發現了 [count] 個問題，Sonnet 已執行修復。

請重新審查以下檔案，確認問題是否解決：
- [修復的檔案清單]

上一輪問題清單：
[從報告中提取]

檢查：
1. 原問題是否解決？
2. 修復是否引入新問題？
3. 修復是否符合最佳實踐？

產出報告：`.claude/runtime/review-reports/re-review-[timestamp].json`
```

### 8.4 判斷是否通過

- **通過** → 繼續步驟 9
- **仍有問題** → 回到步驟 8.2（最多重複 2 次）
- **Sonnet 無法修復** → Opus 親自修復

### 8.5 Opus 親自修復（如 Sonnet 失敗）

如果 Sonnet 嘗試 2 次仍無法解決：

1. **Opus 深入分析**：
   - 為什麼 Sonnet 修不好？
   - 是否涉及架構問題？
   - 是否需要修改 API Contract？

2. **Opus 親自動手修復**：
   - 使用 Read tool 深入了解程式碼
   - 使用 Edit tool 修改程式碼
   - 一次可以修改多個檔案（如果有必要）

3. **Commit 修改**：
   ```bash
   git add .
   git commit -m "fix: Opus 修復複雜問題 (#$ARGUMENTS)

   - [詳細修復內容]
   - [為什麼 Sonnet 無法修復]

   🤖 Generated with [Claude Code](https://claude.com/claude-code)
   Co-Authored-By: Claude Opus 4.5 <noreply@anthropic.com>"
   ```

4. **重新測試**：

   **後端測試**：
   ```bash
   # 單元測試 + 整合測試
   npm test

   # E2E 測試（Playwright）
   npm run test:e2e:pw
   ```

   **前端測試**：
   ```bash
   cd mobile && npm test
   ```

   ⚠️ **重要**：確保所有測試都通過，包括：
   - 後端單元測試和整合測試
   - 後端 Playwright E2E 測試
   - 前端單元測試和整合測試

---

## 9. Review 完成

### 9.1 告知用戶

```
✅ /review 通過

Code Review 結果：
- 審查檔案：[count]
- Code Review：通過（0 critical, 0 major, [minor_count] minor）
- Contract Check：通過（[checked_apis_count] APIs）
- Documentation Check：通過（[warnings_count] warnings）

整合報告：.claude/runtime/review-reports/integrated-[timestamp].json

正在自動執行 /ship...
```

### 9.2 自動執行 /ship

**使用 Skill tool** 調用 ship skill，傳入 issue_number：

```
Skill: "ship"
Arguments: "$ARGUMENTS"
```

---

## 停下來詢問用戶的情況

以下情況**必須停下來詢問用戶**：

1. **發現重大架構問題**：
   - Opus 判斷需要重新設計
   - 需要修改多個模組的介面
   - 需要修改 API Contract 的核心設計

2. **修復循環超過 2 次**：
   - Sonnet 修復 2 次仍失敗
   - Opus 修復後仍有問題
   - 可能需要重新設計

詢問格式：

```
⚠️ 發現重大問題，需要您確認

問題：[問題描述]

建議方案：[Opus 的建議]

影響範圍：[影響的模組和檔案]

是否繼續？
```

---

## 輸出檔案

所有報告存放在：

```
.claude/runtime/review-reports/
├── code-review-[timestamp].json       # Opus Code Review
├── integrated-[timestamp].json        # 整合報告
└── re-review-[timestamp].json         # 重審報告（如有）

.claude/runtime/contract-checks/
└── [timestamp].json                   # Contract Check

.claude/runtime/documentation-checks/
└── [timestamp].json                   # Documentation Check
```

---

## Commit Message 格式

**Code Review 修復**：

```
fix: 修復 Code Review 問題 (#$ARGUMENTS)

- [問題 1 修復內容]
- [問題 2 修復內容]

Code Review Issues: [critical_count] critical, [major_count] major

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>
```

**Contract 修復**：

```
fix: 修復 API Contract 不一致 (#$ARGUMENTS)

- [修復的 API 和欄位]

Contract Check Issues: [issue_count]

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>
```

**Documentation 修復**：

```
docs: 補充文檔 (#$ARGUMENTS)

- [新增的 JSDoc 或 Storybook Stories]

Documentation Issues: [error_count] errors, [warning_count] warnings

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>
```

---

## 原則

- ✅ 3 個 Subagents **真正並行執行**（單個訊息 3 個 Task tool）
- ✅ Opus 負責深度審查，Haiku 負責機械性檢查
- ✅ 發現問題自動修復（Sonnet），無法修復升級 Opus
- ✅ 每個修復獨立 commit，提供清晰的修復記錄
- ✅ 重大問題停下來詢問用戶，小問題自動修復
- ✅ 修復後重新審查，確保品質
- ❌ 不要過度修復（只修復審查發現的問題）
- ❌ 不要跳過檢查（即使時間緊迫）
