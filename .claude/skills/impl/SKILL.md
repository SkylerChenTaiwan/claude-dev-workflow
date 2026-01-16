# /impl Skill

**用途**：TDD 實作 + Agent 協作 + E2E 測試撰寫

**觸發時機**：
- `/breakdown` 完成後執行：`/impl #123`
- 或直接針對小任務執行

---

## 輸入參數

**`$ARGUMENTS`**：GitHub Issue 號碼（例如：`123`）

---

## ⚠️ 核心原則：嚴格 TDD

**紅燈 → 綠燈 → 重構**，不能跳過任何步驟！

1. **先寫測試**（紅燈）
2. **執行測試，確認紅燈**（⚠️ 如果沒有紅燈，測試可能寫錯！）
3. **實作程式碼**（讓測試通過）
4. **執行測試，確認綠燈**
5. **重構**（改善程式碼品質）
6. **Commit**（每個循環都 commit）

**測試失敗時**：
- ❌ **絕對禁止手動修復**
- ✅ **強制使用 Task tool 調用 Subagents（不是建議，是強制）**
- ✅ **必須執行完整的 Agent 協作流程**：Error Collector → Fix Agent (×2) → CTO Agent
- ⚠️ **如果你選擇手動修復而不調用 Task tool，這違反了 Skill 的核心設計**

---

## 執行步驟

### 1. 讀取 Issue 資訊

```bash
gh issue view $ARGUMENTS --json title,body,labels,assignees
```

從 Issue 資訊中獲取：
- Issue 標題
- 驗收條件
- 測試策略
- 相關的 Scope（frontend/backend）

### 2. 檢查當前狀態

```bash
# 檢查當前分支
git branch --show-current

# 檢查是否已有對應的 worktree
git worktree list | grep "luckSeeker-$ARGUMENTS"
```

**如果 worktree 已存在**：
- 詢問用戶是否繼續使用現有 worktree
- 或移除舊的 worktree 重新開始

### 3. 創建 Worktree（隔離環境）

**為什麼需要 Worktree？**
- 隔離開發環境，避免 AI 上下文衝突
- 每個 Issue 獨立工作目錄
- 可以同時處理多個 Issue

```bash
# 從 develop 創建新分支和 worktree
git worktree add ../luckSeeker-$ARGUMENTS -b issue/$ARGUMENTS-[標題-slug]

# 切換到 worktree
cd ../luckSeeker-$ARGUMENTS
```

**Worktree 命名規則**：
- 目錄：`../luckSeeker-{issue_number}`
- 分支：`issue/{issue_number}-{title-slug}`

### 4. TDD 循環（核心流程）

⚠️ **重要**：每個功能點都必須嚴格執行以下循環

---

#### 步驟 A：先寫測試（紅燈）

**不能先寫實作！必須先寫測試！**

1. **確認測試類型**：
   - 單元測試：純邏輯、計算、轉換
   - 整合測試：Service + Repository + DB
   - E2E 測試：完整 API 流程

2. **撰寫測試**：
   ```bash
   # 後端測試
   Write src/app/xxx/xxx.spec.ts

   # 或整合測試
   Write src/app/xxx/xxx.integration-spec.ts

   # 或 E2E 測試
   Write test/xxx.e2e-spec.ts
   ```

3. **測試內容必須包含**：
   - 測試描述（describe/it）
   - 測試資料（arrange）
   - 執行動作（act）
   - 斷言（assert）

**檢查點 1**：測試是否完整？是否涵蓋驗收條件？

---

#### 步驟 B：執行測試，確認紅燈

**這是最關鍵的步驟！**

```bash
# 執行測試
npm test -- [test-file-path]
```

**預期結果**：
- ✅ **測試失敗**（紅燈）→ 正常，繼續
- ❌ **測試通過**（綠燈）→ **警告！測試可能寫錯！**

**如果測試意外通過（綠燈）**：
```
⚠️ 警告：測試在沒有實作的情況下通過了！

可能原因：
1. 測試斷言寫錯（例如：expect(result).toBe(undefined) 而不是檢查實際值）
2. 測試沒有真正測試目標功能
3. 功能已經存在（需確認是否重複開發）

請檢查測試，確保測試真正驗證了目標功能。
```

**檢查點 2**：測試是否真的失敗了（紅燈）？

---

#### 步驟 C：實作程式碼（讓測試通過）

**現在可以寫實作了！**

1. **最小化實作**：只寫讓測試通過的程式碼，不要過度設計

2. **撰寫實作**：
   ```bash
   # 後端
   Write src/app/xxx/xxx.controller.ts
   Write src/app/xxx/xxx.service.ts
   Write src/app/xxx/dto/xxx.dto.ts

   # 前端
   Write mobile/src/components/Xxx/Xxx.tsx
   Write mobile/src/hooks/useXxx.ts
   ```

3. **遵循專案規範**：
   - JSDoc 註解（class 和 public 方法）
   - 錯誤處理
   - 型別定義

**檢查點 3**：實作是否最小化？是否過度設計？

---

#### 步驟 D：執行測試，確認綠燈

```bash
# 執行測試
npm test -- [test-file-path]
```

**預期結果**：
- ✅ **測試通過**（綠燈）→ 正常，繼續
- ❌ **測試失敗**（紅燈）→ 觸發 Agent 協作流程（見下方）

**如果測試失敗** → 跳到「測試失敗處理（Agent 協作）」

---

#### 步驟 E：重構（改善程式碼品質）

**測試通過後，可以安心重構**：

1. **重構目標**：
   - 消除重複程式碼
   - 改善命名
   - 簡化邏輯
   - 提取共用方法

2. **重構規則**：
   - **測試必須保持綠燈**
   - 不改變行為，只改善結構
   - 小步前進，每次重構後都跑測試

3. **重構範例**：
   ```typescript
   // Before
   if (user.age >= 18 && user.age < 65) { ... }

   // After
   if (isWorkingAge(user.age)) { ... }
   ```

**執行測試確認重構沒有破壞功能**：
```bash
npm test -- [test-file-path]
```

---

#### 步驟 F：Commit

**每完成一個 TDD 循環就 commit**：

```bash
git add .
git commit -m "<type>: <簡短描述> (#$ARGUMENTS)

- [實作內容]

測試：[測試檔案名稱]

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

**Commit 類型**：
- `feat` - 新功能
- `fix` - 修復 bug
- `refactor` - 重構
- `test` - 新增或修改測試

---

### 5. 測試失敗處理（強制 Agent 協作）

⚠️ **觸發條件**：
- 步驟 D（綠燈階段）測試失敗
- 重構後測試失敗

🚨 **強制委派流程（禁止手動修復）**

**測試失敗時，你必須立即停止所有手動操作，啟動 Agent 協作流程！**

- ❌ **禁止手動修復**：不能自己分析、不能自己寫 code、不能自己 debug
- ✅ **強制調用 Subagents**：必須使用 Task tool 調用以下 Subagents
- ⚠️ **違反此規則 = Skill 執行失敗**

---

#### 步驟 A：創建報告目錄

```bash
mkdir -p .claude/runtime/error-reports .claude/runtime/fix-attempts .claude/runtime/diagnostics
```

---

#### 步驟 B：🚨 立即調用 Error Collector (Haiku, 背景)

**現在立即使用 Task tool，不能跳過！**

**Task tool 參數**：
- description: "收集測試錯誤資訊 #$ARGUMENTS"
- subagent_type: "general-purpose"
- model: "haiku"
- run_in_background: true
- prompt: "讀取 `.claude/agents/error-collector.md` 了解你的職責。Issue #$ARGUMENTS 的測試失敗了，測試檔案：[失敗的測試檔案路徑]。Working Directory: [當前 worktree 絕對路徑]。執行測試、收集錯誤、產出報告到 `.claude/runtime/error-reports/`。"

**✅ 確認**：你是否已經使用 Task tool 調用 Error Collector？
- YES → 等待 Subagent 完成，讀取錯誤報告，繼續步驟 C
- NO → **立即調用 Task tool，不要手動收集錯誤！**

---

#### 步驟 C：🚨 立即調用 Fix Agent（第 1 次，Sonnet, 背景）

**現在立即使用 Task tool，不能跳過！**

**Task tool 參數**：
- description: "修復測試失敗 #$ARGUMENTS - 嘗試 1"
- subagent_type: "general-purpose"
- model: "sonnet"
- run_in_background: true
- prompt: "讀取 `.claude/agents/fix-agent.md` 了解你的職責。Error Report: `.claude/runtime/error-reports/[最新的 report]`。Attempt Number: 1。Issue #$ARGUMENTS。Working Directory: [當前 worktree 絕對路徑]。分析錯誤、執行修復、測試、記錄嘗試到 `.claude/runtime/fix-attempts/`。"

**✅ 確認**：你是否已經使用 Task tool 調用 Fix Agent (Attempt 1)？
- YES → 等待 Subagent 完成，讀取修復結果
- NO → **立即調用 Task tool，不要手動修復！**

**判斷結果**：
- ✅ 成功 → 跳回步驟 4（TDD 循環）
- ❌ 失敗 → 繼續步驟 D
- 🔼 升級 → 跳到步驟 F

---

#### 步驟 D：🚨 立即調用 Fix Agent（第 2 次，Sonnet, 背景）

**現在立即使用 Task tool，不能跳過！**

**Task tool 參數**：與步驟 C 相同，但修改：
- description: "修復測試失敗 #$ARGUMENTS - 嘗試 2"
- prompt 中的 "Attempt Number: 2"

**✅ 確認**：你是否已經使用 Task tool 調用 Fix Agent (Attempt 2)？
- YES → 等待 Subagent 完成，讀取修復結果
- NO → **立即調用 Task tool，不要手動修復！**

**判斷結果**：
- ✅ 成功 → 跳回步驟 4（TDD 循環）
- ❌ 失敗 → 繼續步驟 E

---

#### 步驟 E：判斷是否升級到 Opus

**升級條件**（任一）：
- Fix Agent 嘗試 2 次仍未解決
- Fix Agent 主動回報「Escalating to CTO」

**如果滿足升級條件** → 繼續步驟 F

---

#### 步驟 F：🚨 立即調用 CTO Agent (Opus, 前台)

**現在立即使用 Task tool，不能跳過！**

**Task tool 參數**：
- description: "CTO 診斷並修復 #$ARGUMENTS"
- subagent_type: "general-purpose"
- model: "opus"
- run_in_background: false
- prompt: "讀取 `.claude/agents/cto-agent.md` 了解你的職責。Error Report: `.claude/runtime/error-reports/[最新]`。Fix Agent Attempts: `.claude/runtime/fix-attempts/[attempt1, attempt2]`。Issue #$ARGUMENTS。Working Directory: [當前 worktree 絕對路徑]。深入診斷、判斷是否需要架構變更、親自修復、commit、測試、產出診斷報告到 `.claude/runtime/diagnostics/`。"

**✅ 確認**：你是否已經使用 Task tool 調用 CTO Agent？
- YES → 等待 Opus 完成診斷和修復
- NO → **立即調用 Task tool，不要手動修復！**

**判斷結果**：
- ✅ 成功 → 跳回步驟 4（TDD 循環）
- 🤔 需要用戶確認 → 停下來詢問用戶

---

### 6. E2E 測試撰寫

**在所有單元測試和整合測試完成後，撰寫 E2E 測試**：

1. **確認 E2E 測試範圍**（從 Issue 的測試策略）

2. **撰寫 E2E 測試**：
   ```bash
   Write test/xxx.e2e-spec.ts
   ```

3. **E2E 測試內容**：
   - 完整的 API 流程
   - 包含資料庫設置和清理
   - 包含認證和授權測試

4. **執行 E2E 測試**：
   ```bash
   npm run test:e2e -- test/xxx.e2e-spec.ts
   ```

5. **E2E 測試失敗** → 觸發 Agent 協作流程

6. **E2E 測試通過** → Commit

---

### 7. 撰寫文檔

**在實作完成後，補充文檔**：

#### 後端文檔

- **JSDoc 註解**：所有 public class 和 method
- **API Contract**：如有新增或修改 API，更新 `STATE/api-contract.yaml`

#### 前端文檔

- **JSDoc 註解**：所有組件、Hook、Utils
- **Storybook Stories**：所有 UI 組件（至少 2 個場景）

**文檔檢查清單**：
- [ ] 所有新增的類別都有 JSDoc 註解
- [ ] 所有 public 方法都有說明和 `@example`
- [ ] UI 組件都有 Storybook Stories
- [ ] API Contract 已更新（如適用）

---

### 8. 最終檢查

**在結束 /impl 前，確認以下項目**：

```bash
# 1. 執行所有測試
npm test

# 2. 檢查 Git 狀態
git status

# 3. 查看 Commit 歷史
git log --oneline -5
```

**檢查清單**：
- [ ] 所有測試通過（單元測試 + 整合測試 + E2E 測試）
- [ ] 所有變更已 commit
- [ ] Commit message 符合格式
- [ ] 文檔完整（JSDoc + Storybook）
- [ ] 沒有未追蹤的文件（除了運行時文件）

---

### 9. 實作完成

#### 9.1 更新 current-task.md

```bash
Write .claude/current-task.md
```

**內容**：

```markdown
## Issue #$ARGUMENTS - [Issue 標題]

**狀態**：/impl 完成，等待 /review

**Commits**：
- [commit-hash] - [commit-message]
- [commit-hash] - [commit-message]

**Agent 協作記錄**（如有）：
- Error Collector 執行次數：[count]
- Fix Agent 修復次數：[count]
- CTO Agent 介入：[是/否]

**測試狀態**：
- 單元測試：[count] 通過
- 整合測試：[count] 通過
- E2E 測試：[count] 通過

**下一步**：自動執行 /review
```

#### 9.2 告知用戶

```
✅ /impl 完成

Issue #$ARGUMENTS：[Issue 標題]

實作摘要：
- Commits：[count] 個
- 測試：[total] 個全部通過
- Agent 協作：[如有使用，說明次數]

Worktree：../luckSeeker-$ARGUMENTS
分支：issue/$ARGUMENTS-xxx

正在自動執行 /review...
```

#### 9.3 自動執行 /review

**使用 Skill tool** 調用 review skill，傳入 issue_number：

```
Skill: "review"
Arguments: "$ARGUMENTS"
```

---

## 停下來詢問用戶的情況

以下情況**必須停下來詢問用戶**：

1. **測試意外通過（沒有紅燈）**：
   - 警告測試可能寫錯
   - 詢問用戶是否檢查測試

2. **CTO Agent 判斷需要重大架構變更**：
   - 說明變更的影響範圍
   - 詢問用戶是否同意變更

3. **修復循環超過 3 次**（包含 Opus）：
   - 可能需要重新設計
   - 請用戶介入檢查

---

## Commit Message 格式

**功能實作**：

```
feat: 實作 xxx 功能 (#$ARGUMENTS)

- [具體實作內容]

測試：[測試檔案名稱]

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>
```

**測試修復**：

```
fix: 修復測試失敗 (#$ARGUMENTS)

- [修復內容]

Agent：[使用的 Agent 和次數]

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>
```

**重構**：

```
refactor: 重構 xxx (#$ARGUMENTS)

- [重構內容]

測試：保持綠燈

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>
```

---

## 原則

- ✅ **嚴格執行 TDD**：紅燈 → 綠燈 → 重構，不能跳過
- ✅ **紅燈檢查點**：測試必須先失敗，否則警告
- ✅ **測試失敗強制調用 Subagents**：不能手動修復
- ✅ **每個 TDD 循環都 commit**：保持清晰的提交歷史
- ✅ **最小化實作**：只寫讓測試通過的程式碼
- ✅ **文檔完整**：JSDoc + Storybook（前端）
- ❌ **不要過度設計**：避免提前優化
- ❌ **不要跳過測試**：所有功能都必須有測試
