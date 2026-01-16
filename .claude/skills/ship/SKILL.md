# /ship Skill

**用途**：完整驗證 + STATE 更新 + Merge + 部署

**觸發時機**：
- `/review` 完成後自動執行
- 或手動執行：`/ship #123`

---

## 輸入參數

**`$ARGUMENTS`**：GitHub Issue 號碼（例如：`123`）

---

## 執行步驟

### 1. 讀取 Issue 資訊

```bash
gh issue view $ARGUMENTS --json title,body,labels,milestone
```

從 Issue 資訊中獲取：
- Issue 標題
- 是否屬於某個 Epic（從 milestone 或 labels 判斷）
- Epic 號碼（如果有）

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

### 3. 執行所有測試

⚠️ **重要**：必須執行完整的測試套件，確保沒有破壞現有功能

---

#### 步驟 A：執行單元測試和整合測試（前台）

**後端測試**：
```bash
# 單元測試 + 整合測試
npm test
```

**前端測試**：
```bash
cd mobile && npm test
```

**檢查結果**：
- 所有測試是否通過？
- 是否有新的測試失敗？

⚠️ **重要**：前後端測試必須都通過

**如果測試失敗** → 跳到「測試失敗處理」（步驟 4）

---

#### 步驟 B：🚨 立即調用 E2E Test Runner（背景，Haiku）

**現在立即使用 Task tool，不能手動執行 E2E 測試！**

**Task tool 參數**：
- description: "E2E Test Runner #$ARGUMENTS"
- subagent_type: "general-purpose"
- model: "haiku"
- run_in_background: true
- prompt: "讀取 `.claude/agents/e2e-runner.md` 了解執行步驟。Issue #$ARGUMENTS。Working Directory: [當前 worktree 絕對路徑]。Test Scope: all。準備環境、執行所有 E2E 測試（Jest + Playwright）、處理 Flaky Test（重試 3 次）、產出報告到 `.claude/runtime/e2e-reports/`。"

**✅ 確認**：你是否已經使用 Task tool 調用 E2E Test Runner？
- YES → 等待 Subagent 完成，讀取 E2E 測試結果
- NO → **立即調用 Task tool，不要手動執行測試！**

**等待 E2E 測試完成**，讀取報告：

```bash
Read .claude/runtime/e2e-reports/${ISSUE_NUMBER}-e2e-test-${STATUS}.md
```

**如果 E2E 測試失敗** → 跳到「測試失敗處理」（步驟 4）

---

### 4. 測試失敗處理（強制 Agent 協作）

⚠️ **觸發條件**：
- 單元測試失敗
- E2E 測試失敗（非環境問題）

🚨 **強制委派流程（禁止手動修復）**

**測試失敗時，你必須立即停止所有手動操作，啟動 Agent 協作流程！**

- ❌ **禁止手動修復**：不能自己分析、不能自己寫 code、不能自己 debug
- ✅ **強制調用 Subagents**：必須使用 Task tool 調用以下 Subagents
- ⚠️ **違反此規則 = Skill 執行失敗**

**迭代修復流程**（與 /impl 共用）：

Error Collector → Fix Agent (×2) → CTO Agent

---

#### 步驟 A：創建報告目錄

```bash
mkdir -p .claude/runtime/error-reports .claude/runtime/fix-attempts .claude/runtime/diagnostics
```

---

#### 步驟 B：🚨 立即調用 Error Collector (Haiku, 背景)

**現在立即使用 Task tool，不能跳過！**

**Task tool 參數**：
- description: "收集測試錯誤資訊 #$ARGUMENTS (Ship)"
- subagent_type: "general-purpose"
- model: "haiku"
- run_in_background: true
- prompt: "讀取 `.claude/agents/error-collector.md` 了解你的職責。Issue #$ARGUMENTS 的測試失敗了（單元測試或 E2E 測試）。Test File: [失敗的測試檔案或 'E2E Test Suite']。Working Directory: [當前 worktree 絕對路徑]。執行測試、收集錯誤、產出報告到 `.claude/runtime/error-reports/`。"

**✅ 確認**：你是否已經使用 Task tool 調用 Error Collector？
- YES → 等待 Subagent 完成，讀取錯誤報告，繼續步驟 C
- NO → **立即調用 Task tool，不要手動收集錯誤！**

---

#### 步驟 C：🚨 立即調用 Fix Agent（第 1 次，Sonnet, 背景）

**現在立即使用 Task tool，不能跳過！**

**Task tool 參數**：
- description: "修復測試失敗 #$ARGUMENTS (Ship) - 嘗試 1"
- subagent_type: "general-purpose"
- model: "sonnet"
- run_in_background: true
- prompt: "讀取 `.claude/agents/fix-agent.md` 了解你的職責。Error Report: `.claude/runtime/error-reports/[最新的 report]`。Attempt Number: 1。Issue #$ARGUMENTS。Working Directory: [當前 worktree 絕對路徑]。分析錯誤、執行修復、測試、記錄嘗試到 `.claude/runtime/fix-attempts/`。"

**✅ 確認**：你是否已經使用 Task tool 調用 Fix Agent (Attempt 1)？
- YES → 等待 Subagent 完成，讀取修復結果
- NO → **立即調用 Task tool，不要手動修復！**

**判斷結果**：
- ✅ 成功 → 跳回步驟 3（重新執行測試）
- ❌ 失敗 → 繼續步驟 D
- 🔼 升級 → 跳到步驟 F

---

#### 步驟 D：🚨 立即調用 Fix Agent（第 2 次，Sonnet, 背景）

**現在立即使用 Task tool，不能跳過！**

**Task tool 參數**：與步驟 C 相同，但修改：
- description: "修復測試失敗 #$ARGUMENTS (Ship) - 嘗試 2"
- prompt 中的 "Attempt Number: 2"

**✅ 確認**：你是否已經使用 Task tool 調用 Fix Agent (Attempt 2)？
- YES → 等待 Subagent 完成，讀取修復結果
- NO → **立即調用 Task tool，不要手動修復！**

**判斷結果**：
- ✅ 成功 → 跳回步驟 3（重新執行測試）
- ❌ 失敗 → 繼續步驟 E

---

#### 步驟 E：判斷是否升級到 Opus

**升級條件**（任一）：
- Fix Agent 嘗試 2 次仍未解決
- Fix Agent 主動回報「Escalating to CTO」
- E2E 測試失敗（需判斷是產品 bug 還是測試 bug）

**如果滿足升級條件** → 繼續步驟 F

---

#### 步驟 F：🚨 立即調用 CTO Agent (Opus, 前台)

**現在立即使用 Task tool，不能跳過！**

**Task tool 參數**：
- description: "CTO 診斷並修復 #$ARGUMENTS (Ship)"
- subagent_type: "general-purpose"
- model: "opus"
- run_in_background: false
- prompt: "讀取 `.claude/agents/cto-agent.md` 了解你的職責。Error Report: `.claude/runtime/error-reports/[最新]`。Fix Agent Attempts: `.claude/runtime/fix-attempts/[attempt1, attempt2]`。Issue #$ARGUMENTS。Working Directory: [當前 worktree 絕對路徑]。深入診斷、判斷是否需要架構變更、親自修復、commit、測試、產出診斷報告到 `.claude/runtime/diagnostics/`。"

**✅ 確認**：你是否已經使用 Task tool 調用 CTO Agent？
- YES → 等待 Opus 完成診斷和修復
- NO → **立即調用 Task tool，不要手動修復！**

**判斷結果**：
- ✅ 成功 → 跳回步驟 3（重新執行測試）
- 🤔 需要用戶確認 → 停下來詢問用戶

---

### 5. STATE 文件更新檢查（強制）

⚠️ **重要**：STATE 文件必須與程式碼保持同步，這是 /ship 的核心職責之一

**逐項檢查並更新以下 STATE 文件**：

---

#### 5.1 檢查 `STATE/modules.md`

**需要更新的情況**：
- 新增了 Controller、Service、Repository
- 新增了前端 Component、Hook、Service
- 重新命名或移動了模組

**檢查方式**：

```bash
# 取得新增的檔案
git diff main...HEAD --name-only --diff-filter=A | grep -E "(controller|service|repository|component|hook)\.ts"

# 取得重新命名的檔案
git diff main...HEAD --name-status | grep "^R"
```

**更新 `STATE/modules.md`**：

```bash
# 讀取現有內容
Read STATE/modules.md

# 新增模組資訊
Edit STATE/modules.md
```

**Commit**：

```bash
git add STATE/modules.md
git commit -m "docs: 更新 modules.md - 新增 xxx 模組 (#$ARGUMENTS)

- 新增 [模組名稱]

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

#### 5.2 檢查 `STATE/tests.md`

**需要更新的情況**：
- 新增了 E2E 測試

**檢查方式**：

```bash
# 取得新增的 E2E 測試
git diff main...HEAD --name-only --diff-filter=A | grep -E "\.e2e-spec\.ts$"
```

**更新 `STATE/tests.md`**：

```bash
Read STATE/tests.md
Edit STATE/tests.md
```

**Commit**：

```bash
git add STATE/tests.md
git commit -m "docs: 更新 tests.md - 新增 xxx E2E 測試 (#$ARGUMENTS)

- 新增 [測試名稱]

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

#### 5.3 檢查 `STATE/api-contract.yaml`

**需要更新的情況**：
- 新增或修改了 API endpoints
- 修改了 Request/Response 格式

**檢查方式**：

```bash
# 檢查是否有修改 api-contract.yaml
git diff main...HEAD --name-only | grep "api-contract.yaml"
```

**如果有修改**：
- 確認 Contract 已在 /impl 階段更新
- 無需額外 commit（應該已經在 /impl 階段 commit 過）

**如果沒有修改但新增了 API**：
- ⚠️ **警告**：發現新增 API 但 Contract 未更新
- 停下來詢問用戶是否需要更新 Contract

---

#### 5.4 檢查 `STATE/decisions/`

**需要更新的情況**：
- 做出了重要技術決策
- 選擇了特定技術方案
- 做了架構設計的 trade-off

**判斷標準**：
- 影響多個模組的決策
- 選擇特定技術/框架/模式的理由
- 未來可能需要重新評估的決策

**如果需要創建 ADR**：

```bash
# 找到最新的 ADR 編號
ls STATE/decisions/ | grep -E "^[0-9]{4}" | sort | tail -1

# 創建新 ADR
Write STATE/decisions/[編號]-[標題].md
```

**ADR 格式**：

```markdown
# [編號] [標題]

## 狀態

已採用（[日期]）

## 背景

[為什麼需要做這個決策]

## 決策

[我們決定採用什麼方案]

## 後果

### 正面影響
- [好處 1]
- [好處 2]

### 負面影響
- [代價 1]
- [代價 2]

### 風險
- [風險 1]

## 替代方案

### 方案 A
- 優點：...
- 缺點：...
- 為什麼不選：...

### 方案 B
- ...

## 參考資料

- [相關連結或討論]
```

**Commit**：

```bash
git add STATE/decisions/[編號]-[標題].md
git commit -m "docs: 新增 ADR-[編號] - [標題] (#$ARGUMENTS)

記錄 [決策內容]

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

#### 5.5 檢查 `STATE/overview.md`

**需要更新的情況**：
- 新增了核心組件
- 改變了架構設計
- 移動了檔案位置或目錄結構

**檢查方式**：

```bash
# 檢查架構圖相關的變更
git diff main...HEAD --name-only | grep -E "(controller|service|repository|component)\.ts$" | wc -l
```

**如果新增超過 5 個檔案或改變目錄結構**：
- 考慮更新 overview.md 的架構圖
- 更新系統組件說明

**Commit**（如需要）：

```bash
git add STATE/overview.md
git commit -m "docs: 更新 overview.md - 反映 xxx 架構變更 (#$ARGUMENTS)

- [變更內容]

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

#### 5.6 檢查 `STATE/spec.md`

**需要更新的情況**：
- 新增了功能
- 修改了現有功能的行為

**更新方式**：

```bash
Read STATE/spec.md
Edit STATE/spec.md
```

**Commit**：

```bash
git add STATE/spec.md
git commit -m "docs: 更新 spec.md - 新增 xxx 功能 (#$ARGUMENTS)

- [功能描述]

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

### 6. Merge 到 develop

```bash
# 切換回主目錄
cd /Users/skylerchen/coding/luckSeeker

# 切換到 develop 分支
git checkout develop

# 拉取最新變更
git pull origin develop

# Merge 功能分支（使用 --no-ff 保留 merge commit）
git merge issue/$ARGUMENTS-xxx --no-ff -m "Merge issue/$ARGUMENTS-xxx into develop

Issue #$ARGUMENTS: [Issue 標題]

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"

# Push 到遠端
git push origin develop
```

**如果 merge 有衝突**：
- ⚠️ **停下來告知用戶**
- 展示衝突檔案
- 詢問如何解決

---

### 7. 檢查 Epic 完成狀態

**如果這個 Issue 屬於某個 Epic**：

```bash
# 取得 Epic 的所有子 Issues
gh issue list --milestone [epic-milestone] --state all --json number,state

# 或使用 label 查詢
gh issue list --label epic:[epic-number] --state all --json number,state
```

**判斷 Epic 是否完成**：
- 所有子 Issues 都已關閉？
- 如果是 → 詢問用戶是否關閉 Epic

**詢問格式**：

```
✅ Epic #[epic-number] 的所有子 Issues 已完成

子 Issues：
- #123 ✅
- #124 ✅
- #125 ✅

是否關閉 Epic #[epic-number]？
```

**如果用戶同意**：

```bash
gh issue close [epic-number] --comment "所有子 Issues 已完成，Epic 結束。

🤖 Generated with [Claude Code](https://claude.com/claude-code)"
```

---

### 8. 關閉 Issue

```bash
gh issue close $ARGUMENTS --comment "✅ Issue 已完成並 merge 到 develop

Commits:
[列出所有相關 commits]

STATE 文件更新：
[列出更新的 STATE 文件]

🤖 Generated with [Claude Code](https://claude.com/claude-code)"
```

---

### 9. 清理 Worktree

⚠️ **這是強制步驟，不能跳過！Worktree 必須在 /ship 完成時被清理。**

**為什麼強制清理？**
- Worktree 會佔用磁碟空間
- 遺留的 worktree 會造成混淆（用戶不知道哪些是進行中的）
- Issue 已關閉，worktree 不再需要

```bash
# 切換回主目錄（如果還在 worktree）
cd /Users/skylerchen/coding/luckSeeker

# 移除 worktree（強制模式）
git worktree remove ../luckSeeker-$ARGUMENTS --force
```

**驗證清理成功**（必須執行）：

```bash
# 列出所有 worktree，確認目標 worktree 已消失
git worktree list
```

**如果清理失敗**：
1. 檢查是否有檔案被鎖定
2. 使用 `rm -rf` 手動刪除目錄
3. 執行 `git worktree prune` 清理 Git 記錄
4. 再次驗證 `git worktree list`

---

### 10. 清空 current-task.md

```bash
Write .claude/current-task.md
```

**內容**：

```markdown
# 當前任務

（無進行中任務）

## 最近完成

- Issue #$ARGUMENTS - [Issue 標題]（[完成日期]）
```

---

### 11. Ship 完成

**告知用戶**：

```
✅ /ship 完成

Issue #$ARGUMENTS 已關閉：[Issue 標題]

執行摘要：
- 所有測試通過（單元測試 + E2E 測試）
- STATE 文件已更新：
  - modules.md
  - tests.md
  - [其他更新的文件]
- 已 merge 到 develop
- Worktree 已清理

Commits：
[列出所有 commits]

---

詢問：是否部署到 staging（merge develop → main）？
```

---

## 12. 部署到 Staging（可選）

**如果用戶同意部署**：

```bash
# 切換到 main 分支
git checkout main

# 拉取最新變更
git pull origin main

# Merge develop 到 main
git merge develop --no-ff -m "Deploy: Issue #$ARGUMENTS to staging

[Issue 標題]

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"

# Push 到遠端（觸發 Zeabur 部署）
git push origin main
```

**告知用戶**：

```
✅ 已部署到 Staging

Zeabur 部署進度：[部署 URL]

請在 staging 環境測試功能。
```

---

## 停下來詢問用戶的情況

以下情況**必須停下來詢問用戶**：

1. **Merge 衝突**：
   - develop 有其他變更導致衝突
   - 需要用戶決定如何解決

2. **發現 API Contract 未更新**：
   - 新增了 API 但 Contract 未更新
   - 詢問是否需要更新

3. **CTO Agent 判斷需要重大架構變更**：
   - 修復測試失敗時發現架構問題
   - 需要用戶確認設計變更

4. **修復循環超過 3 次**（包含 Opus）：
   - 可能需要重新設計
   - 請用戶介入

5. **Epic 所有子 Issues 完成**：
   - 詢問是否關閉 Epic

6. **部署決策**：
   - 詢問是否部署到 staging

---

## 輸出檔案

所有報告存放在：

```
.claude/runtime/e2e-reports/
├── [timestamp]-success.md         # E2E 測試成功
├── [timestamp]-fail.md            # E2E 測試失敗
└── [timestamp]-env-error.md       # 環境問題

.claude/runtime/error-reports/
└── [timestamp].json               # 測試失敗錯誤報告

.claude/runtime/fix-attempts/
├── [timestamp]-attempt1.json      # Fix Agent 第 1 次嘗試
└── [timestamp]-attempt2.json      # Fix Agent 第 2 次嘗試

.claude/runtime/diagnostics/
└── [timestamp].md                 # CTO Agent 診斷報告
```

---

## Commit Message 格式

**STATE 文件更新**：

```
docs: 更新 [文件名] - [變更內容] (#$ARGUMENTS)

- [詳細變更]

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>
```

**測試失敗修復**：

```
fix: 修復 [測試類型] 測試失敗 (#$ARGUMENTS)

- [修復內容]

[測試結果]

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>
```

**Merge Commit**：

```
Merge issue/$ARGUMENTS-xxx into develop

Issue #$ARGUMENTS: [Issue 標題]

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>
```

---

## 原則

- ✅ 執行完整測試套件，不跳過
- ✅ STATE 文件必須更新（強制檢查）
- ✅ 測試失敗時觸發迭代修復流程（與 /impl 共用）
- ✅ Epic 完成時自動檢查並詢問用戶
- ✅ 每個 STATE 文件更新獨立 commit
- ✅ Merge 使用 --no-ff 保留歷史
- ✅ Worktree 清理確保環境整潔
- ❌ 不要跳過測試（即使很小的改動）
- ❌ 不要忘記更新 STATE 文件
- ❌ 不要自動部署到 production（必須手動 release）
