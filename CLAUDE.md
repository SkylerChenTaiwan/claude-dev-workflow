# Claude 專案指引

## ⚠️ 重要：CLI 崩潰預防規則

**核心問題**：Claude Code CLI 在處理長字符串時會在錯誤的位置截斷 UTF-8 多字節字符，導致 panic。

**預防原則**：

1. **禁用特定字符**：
   - ✓ ✗ ☐ ☑ ☒ → 使用 ✅ ❌ [ ] [x]

2. **避免長字符串**：
   - 任何連續的全形字符串超過 20 個字都要分行或使用代碼塊
   - 技術名稱（如組合鍵）一定要用代碼塊包裹
   - 全形標點符號（尤其是 `）` `」` `」`）在長字符串結尾特別危險

3. **執行原則**：
   - 寧可多分行，不要冒險輸出長字符串
   - 技術術語用 code block 包裹

---

## 核心概念

| 維度 | 性質 | 位置 | 用途 |
|------|------|------|------|
| **STATE/** | 系統現況 | `STATE/` 目錄 | AI 了解系統狀態 |
| **GitHub Issues** | 任務追蹤 | GitHub | 任務管理 + 歷程 |
| **.snapshots/** | 程式碼結構 | `.snapshots/` 目錄 | 快速定位檔案 |

---

## 指令總覽

| 指令 | 類型 | 用途 | 產出 |
|------|------|------|------|
| `/open [問題描述]` | **Skill** | 快速問題理解 + Issue 創建（Create Issue First） | Issue (status:draft) |
| `/design #123` | **Skill** | 技術調研 + User Stories + 驗證標準設計 | 完整設計規格（更新 Issue body） |
| `/verify-design #123` | **Skill** | 研究複雜驗證場景的測試方法 | 驗證方法研究報告 |
| `/impl #123` | **Skill** | 實作（TDD + Agent 協作） | 程式碼 + 測試 |
| `/review #123` | **Skill** | Opus 審查 + 自動修復 | Code Review 通過 |
| `/ship #123` | **Skill** | 完整驗證 + STATE 更新 + 部署 | merge + 關閉 Issue |

⚠️ **重要**：不要使用內建 Plan Mode（Shift+Tab），請使用自定義的 `/open` Skill。內建 Plan Mode 會繞過我們的 Create Issue First 流程，且會做深入研究導致跳過 /design 階段。

### Skills vs Commands

- **Skills**（`.claude/skills/`）：使用 Task tool **強制調用 Subagents**，確保 Agent 協作流程真正執行
- **Commands**（`.claude/commands/`）：Markdown 指引，主 AI 閱讀後執行（不調用 Subagents）

### 工作流程（五階段全自動執行鏈）

⚠️ **核心原則：Create Issue First**

```
階段 1：快速問題理解（/open Skill）
  ├─ /open [問題描述]
  ├─ 【立即】創建 Issue (status:draft) ← Step 1，不等討論完！
  ├─ 快速澄清（如需要，最多 1-2 個問題，5 分鐘內完成）
  ├─ 使用 AskUserQuestion 詢問用戶下一步
  └─ 用戶選擇「開始設計」→ 更新為 status:designing，自動執行 /design
    ↓
階段 2：深入設計與研究（/design Skill）
  ├─ /design #123（自動觸發或手動執行）
  │   ├─ Research（WebSearch + WebFetch）
  │   ├─ 定義 User Stories（Happy Path + Edge Cases）
  │   ├─ 定義 Verification Criteria
  │   ├─ 初步定義 Verification Methods
  │   └─ 判斷是否需要 /verify-design
  ├─ /verify-design #123（Skill - 如需要，自動觸發）
  │   └─ 研究複雜驗證場景的測試方法
  ├─ 更新 Issue body（完整設計規格）
  └─ 【檢查點】用戶確認設計和驗證標準 → 更新為 status:ready
    ↓
階段 3：實作（Implementation）
  ├─ /impl #123（Skill - 手動執行或自動觸發）
  │   ├─ 檢查 status:ready
  │   ├─ 創建 Worktree（隔離環境）
  │   ├─ 紅燈 → 綠燈 → 重構（TDD 循環）
  │   ├─ E2E 測試撰寫
  │   ├─ 測試失敗 → 迭代修復流程（強制調用 Subagents）
  │   │   ├─ Error Collector（Haiku，背景）
  │   │   ├─ Fix Agent（Sonnet，2 次，背景）
  │   │   └─ CTO Agent（Opus，前台，診斷並親自修復）
  │   └─ 完成 ✓ → **自動執行 /review**
    ↓
階段 4：審查（Review）
  ├─ /review #123（Skill - 自動觸發）
  │   ├─ **並行調用 3 個 Subagents**（單個訊息 3 個 Task tool）
  │   │   ├─ Opus Code Review（前台，深度審查）
  │   │   ├─ Contract Check（Haiku，背景）
  │   │   └─ Documentation Check（Haiku，背景）
  │   ├─ 整合結果
  │   ├─ 發現問題 → Sonnet 修復 → Opus 重審
  │   └─ 通過 ✓ → **自動執行 /ship**
    ↓
階段 5：交付（Ship）
  ├─ /ship #123（Skill - 自動觸發）
  │   ├─ 執行所有測試（單元測試 + E2E 測試）
  │   ├─ 測試失敗 → 迭代修復流程（與 /impl 共用）
  │   ├─ **STATE 文件更新檢查**（強制）
  │   │   ├─ modules.md
  │   │   ├─ tests.md
  │   │   ├─ api-contract.yaml
  │   │   ├─ decisions/
  │   │   ├─ overview.md
  │   │   └─ spec.md
  │   ├─ Merge 到 develop
  │   ├─ Epic 完成檢查
  │   ├─ 清理 Worktree
  │   ├─ 關閉 Issue
  │   └─ 詢問用戶：是否部署到 staging？
```

**自動化邏輯**：
- `/open` → `/design` → `/impl` → `/review` → `/ship` **全自動執行**
- 只在以下情況停下來詢問用戶：
  - /open 完成（詢問是否開始設計）
  - /design 完成（詢問是否確認設計）
  - CTO Agent 判斷需要重大架構變更
  - 修復循環超過 3 次（包含 Opus）
  - Epic 所有子 Issues 完成（詢問是否關閉 Epic）
  - 部署決策（詢問是否部署到 staging）

**核心概念：三層驗證架構**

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
  ├─ 測試工具選擇（從 verification-toolkit.md 選擇）
  └─ 手動驗證步驟
```

---

## 會話開始檢查清單

**每次開始新對話時**，自動檢查以下項目（無需用戶提示）：

### 1. 檢查當前任務

```bash
# 檢查是否有進行中的任務
cat .claude/current-task.md
```

如果有未完成的任務，詢問用戶是否要繼續該任務。

### 2. 檢查 Worktree 狀態

```bash
# 列出所有 worktree
git worktree list
```

如果有 worktree 存在：
- 確認是否是當前要處理的 Issue
- 如果是其他 Issue 的 worktree，提醒用戶可能需要切換或清理

### 3. 確認當前分支

```bash
# 查看當前分支
git branch --show-current
```

確保在正確的分支上工作：
- `develop` - 日常開發整合分支
- `issue/xxx` - 功能開發分支（應該在對應的 worktree 中）

### 檢查清單範例

```
檢查結果：
✅ 當前任務：Issue #123 - 實作 xxx 功能
✅ Worktree：../luckSeeker-123（分支：issue/123-xxx）
✅ 當前分支：develop（主目錄）

是否要切換到 Worktree 繼續 Issue #123？
```

---

## 開始任務前

**必讀文件**：

```bash
# 1. 系統總覽
cat STATE/overview.md

# 2. 程式碼結構（找檔案位置）
cat .snapshots/index.json

# 3. 現有測試（確認要跑哪些 E2E）
cat STATE/tests.md
```

---

## 開 Issue 時

```bash
# 查看可用 labels
gh label list
```

### Labels 說明

| Label | 說明 |
|-------|------|
| `type:bug` | 程式有錯誤 |
| `type:feature` | 新功能 |
| `type:enhancement` | 改進現有功能 |
| `type:test` | 測試相關 |
| `type:refactor` | 重構 |
| `type:chore` | 維護工作 |
| `spike` | 需要探索和設計（使用 /plan + /design） |
| `epic` | 追蹤多個子 Issue |
| `status:ready` | 可開始 |
| `status:in-progress` | 進行中 |
| `status:blocked` | 被卡住（需註明原因） |
| `scope:frontend` | 前端 |
| `scope:backend` | 後端 |

**發現問題本質不同時**，立即更新 label 並註明原因。

---

## /open Skill 使用指引

⚠️ **重要**：使用自定義的 `/open` Skill，**不要使用內建 Plan Mode（Shift+Tab）**

內建 Plan Mode 會繞過我們的 Create Issue First 流程，且會做深入研究導致跳過 /design 階段。

---

### 核心原則

1. **Create Issue First**：收到問題立即開 Issue（不等討論完）
2. **快速、輕量**：5 分鐘內完成（Step 1: 1分鐘 + Step 2: 0-3分鐘 + Step 3: 1分鐘）
3. **不做深入研究**：交給 /design 處理

### 使用方式

```bash
/plan [問題描述]
```

**範例**：
```
/plan TestFlight 上登入後過一段時間就會被登出
/plan 想要實作推送通知功能
/plan 首頁載入很慢需要優化
```

### 執行流程

```
Step 1：立即創建 Issue
  ├─ 快速判斷 Issue 類型（bug/feature/enhancement/chore）
  ├─ 創建 Issue (status:draft)
  └─ 告知用戶

Step 2：快速澄清問題（如需要）
  ├─ 判斷是否需要澄清
  ├─ 最多問 1-2 個基本問題
  └─ 記錄澄清結果到 Issue comments

Step 3：詢問用戶下一步
  └─ 使用 AskUserQuestion 提供選項：
      ├─ 開始設計（推薦）→ 自動執行 /design
      ├─ 繼續澄清
      └─ 稍後處理
```

### 允許與禁止的行為

**允許**：
- ✅ 理解問題是什麼
- ✅ 澄清基本資訊（最多 1-2 個問題）
- ✅ 判斷 Issue 類型

**禁止**（這些都是 /design 的工作）：
- ❌ 搜尋程式碼
- ❌ WebSearch 業界做法
- ❌ WebFetch 官方文檔
- ❌ 提出多個解決方案
- ❌ 評估優缺點
- ❌ 定義 User Stories
- ❌ 定義驗證標準

### /plan vs /design 職責對照

| 任務 | /plan | /design |
|------|-------|---------|
| **創建 Issue** | ✅ 立即創建 | ❌ Issue 已存在 |
| **澄清問題** | ✅ 基本資訊（最多 1-2 個問題） | ✅ 深入澄清（如需要） |
| **搜尋程式碼** | ❌ 不搜尋 | ✅ 深入搜尋 |
| **WebSearch** | ❌ 不搜尋 | ✅ 業界做法 |
| **技術方案** | ❌ 不提方案 | ✅ 多方案評估 |
| **User Stories** | ❌ 不定義 | ✅ 含 Edge Cases |
| **時間限制** | ⏱️ 5 分鐘 | ⏱️ 需要多久就多久 |

### 範例對話流程

**最快流程（問題描述清楚）**：

```markdown
用戶：/plan TestFlight 上登入後過一段時間就會被登出

AI：
✅ 已創建 Issue #181 追蹤此問題

**Issue 類型**：Bug
**當前狀態**：status:draft

問題描述已經清楚，接下來建議執行 /design 進行深入研究。

[使用 AskUserQuestion 詢問下一步]

用戶選擇：「開始設計」

AI：
已更新 Issue #181 為 status:designing，正在執行 /design...

[自動執行 /design #181]
```

**總時間**：< 2 分鐘

### 詳細文檔

完整的 /open Skill 文檔請參考：`.claude/skills/open/SKILL.md`

---

## Agent 協作說明

本專案使用 **Agent 協作模式**，Skills 通過 Task tool **強制調用 Subagents**，確保協作流程真正執行。

### 核心架構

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
- **Task tool** 強制調用，不是「理解」而是「執行」

### Agent 角色

| Agent | 角色 | 職責 | 模型 | 執行方式 |
|-------|------|------|------|---------|
| **Error Collector** | 實習生 | 執行測試、收集錯誤資訊 | Haiku | 背景 |
| **Fix Agent** | 工程師 | 分析問題、嘗試修復（最多2次） | Sonnet | 背景 |
| **CTO Agent** | 技術長 | 診斷困難問題、親自修復、Code Review | Opus | 前台 |
| **Contract Check** | 實習生 | 檢查 API Contract 一致性 | Haiku | 背景 |
| **Documentation Check** | 實習生 | 檢查文檔完整性 | Haiku | 背景 |
| **E2E Test Runner** | 實習生 | 執行 E2E 測試 | Haiku | 背景 |

### 迭代修復流程（強制執行）

當測試失敗時，Skills **自動使用 Task tool 調用 Subagents**，觸發以下流程：

```
測試失敗
  ↓
[Step 1] Error Collector（Haiku）
  ├─ 執行測試
  ├─ 收集錯誤訊息、堆疊追蹤、相關程式碼
  └─ 產出結構化錯誤報告（JSON）
  ↓
[Step 2] Fix Agent（Sonnet）- 第 1 次嘗試
  ├─ 分析錯誤報告
  ├─ 判斷問題類型（簡單/邏輯/複雜）
  ├─ 執行修復
  └─ 重新測試
      ├─ 成功 → 結束
      └─ 失敗 → 繼續
  ↓
[Step 3] Fix Agent（Sonnet）- 第 2 次嘗試
  ├─ 調整策略，再次嘗試修復
  └─ 重新測試
      ├─ 成功 → 結束
      └─ 失敗 → 升級到 Opus
  ↓
[Step 4] CTO Agent（Opus）- 診斷並親自修復
  ├─ 閱讀 Sonnet 的嘗試記錄
  ├─ 深入分析問題根因
  ├─ 判斷是否需要修改設計（API、架構、資料結構）
  ├─ **親自動手修復**（不只是給建議）
  ├─ Commit 修改
  └─ 重新測試
      ├─ 成功 → 結束
      └─ 失敗 → 繼續診斷（Opus 不放棄）
```

**升級觸發條件**：
1. Sonnet 嘗試 2 次仍未解決
2. 錯誤涉及跨模組問題
3. 需要修改架構或 API Contract
4. E2E 測試失敗（需診斷是產品 bug 還是測試 bug）

### Agent 文件位置

所有 Agent 的詳細指引位於 `.claude/agents/` 目錄：
- `error-collector.md` - 自包含的 Subagent prompt（含輸入參數和完成信號）
- `fix-agent.md` - 自包含的 Subagent prompt
- `cto-agent.md` - 自包含的 Subagent prompt
- `contract-check.md` - 自包含的 Subagent prompt
- `documentation-check.md` - 自包含的 Subagent prompt
- `e2e-runner.md` - 自包含的 Subagent prompt

**重要**：每個 Agent 指引都是**自包含**的，可以直接作為 Subagent 的 prompt，包含：
- 明確的輸入參數表格
- 詳細的執行步驟
- 明確的完成信號格式
- 不依賴外部上下文

---

## 文檔管理策略

### 核心原則

**按性質分類，而非難易度**：

| 文件類型 | 存放位置 | 性質 | 更新方式 | 例子 |
|---------|---------|------|---------|------|
| **任務歷史** | GitHub Issues | 這個 Epic 如何規劃、如何實現 | 隨任務進行，完成後 close | Epic 設計規格、實作討論 |
| **系統狀態** | `STATE/` | 系統**當前**長什麼樣 | 隨系統演進**覆蓋更新** | API Contract、模組清單、架構圖 |
| **技術決策** | `STATE/decisions/` | **為什麼**這樣設計 | **累積式**，永不刪除 | ADR（選型理由、trade-offs） |

### Epic 設計文檔位置

**重要**：**所有 Epic 設計都寫在 GitHub Issue body**

- ✅ **所有設計內容都在 Issue body**（使用 `<details>` 折疊）
- ✅ **無論設計多長，都寫在 Issue body**
- ✅ **沒有 epics/ 或 archived/ 目錄**
- ❌ **不創建外部文件**（如 `STATE/developing/xxx.md`）

**Epic Issue body 結構**：

```markdown
## 摘要
[一句話描述]

## 背景
[詳細背景]

---

<details>
<summary>📐 技術設計規格（點擊展開）</summary>

### API Contract 變更
...

### 資料結構變更
...

### 架構設計
...

### 實作策略
...

### 測試策略
...

### 風險與注意事項
...

</details>

---

## 子 Issues
- [ ] #xxx 子任務 1
- [ ] #xxx 子任務 2
```

**完成後**：
- Epic 關閉即可
- 無需歸檔設計文件（已在 Issue body）
- STATE/ 文件只記錄系統當前狀態

---

## Hooks 與自動化

本專案使用 Hooks 減少手動操作，提升開發效率。

### Claude Code Hooks

位於 `.claude/hooks/`：

| Hook | 觸發時機 | 用途 |
|------|---------|------|
| `auto-format.sh` | Edit/Write 後 | 自動格式化 TypeScript/JavaScript |
| `update-snapshot-if-needed.sh` | 新增模組後 | 自動更新 `.snapshots/index.json` |

### Git Hooks

位於 `.git/hooks/`：

| Hook | 觸發時機 | 用途 | 阻塞 |
|------|---------|------|-----|
| `pre-commit` | commit 前 | 格式化 staged files | ✅ |
| `post-commit` | commit 後 | 背景執行相關測試 | ❌ |
| `pre-push` | push 前 | 執行所有測試 | ✅ |

### GitHub Actions Workflows

位於 `.github/workflows/`：

| Workflow | 觸發時機 | 用途 |
|----------|---------|------|
| `check-state-sync.yml` | Issue 關閉 | 智能檢查 STATE 文件是否同步（使用 `scripts/detect-new-tests.sh` 區分新增測試 vs 修改測試） |
| `update-snapshot.yml` | PR merge | 自動更新 snapshot |

**智能測試檢查邏輯**：
- `scripts/detect-new-tests.sh` 分析 commit 的測試變更
- 計算測試案例的**淨增加量**（新增數 - 移除數）
- 只有真正新增測試（淨增加 > 0 或新增測試檔案）才要求更新 `STATE/tests.md`
- 避免修改測試、修復 mock 等維護性變更的誤報

### 自動化原則

- ✅ 使用 Hooks 自動執行重複性任務
- ✅ Hook 失敗不阻塞主流程（除了 pre-commit 和 pre-push）
- ✅ AI 主動讀取上下文，而非依賴 Hook 提醒
- ❌ 不使用 Hook 重複已在 Git 的工作（如備份）

---

## TDD 規則

### /plan 和 /design 階段

在 /plan 和 /design 階段就定義：
1. **驗收條件**：明確列出「什麼情況算完成」
2. **測試案例**：具體的測試場景，包含輸入和預期輸出
3. **測試類型**：
   - 單元測試：純邏輯、計算、轉換
   - 整合測試：Service + Repository + DB
   - E2E 測試：完整 API 流程

### 實作階段（/impl）

**前置要求**（Issue 必須包含）：
- **驗收條件**：明確的完成標準
- **測試策略**：具體要寫哪些測試
- **測試檔案**：預計建立或修改的測試檔案路徑

**嚴格執行紅燈 → 綠燈 → 重構**：

1. **先寫測試**（紅燈）
   - 單元測試（TDD 標準流程）
   - E2E 測試（由 Sonnet 撰寫，確保端到端流程正確）
2. **跑測試確認失敗**：確保測試有效
3. **實作程式碼**：讓測試通過（綠燈）
4. **測試失敗處理**：
   - 自動觸發迭代修復流程
   - Haiku → Sonnet（2次）→ Opus（診斷並親自修復）
5. **重構**：改善程式碼品質，測試仍綠燈
6. **Commit**：每完成一個循環就 commit

### 審查階段（/review）

- Opus Code Review（邏輯、架構、安全）
- Contract Check（API 一致性）
- Documentation Check（JSDoc、Storybook）
- 發現問題自動修復（Sonnet）→ Opus 重審

### 驗證階段（/ship）

- 執行所有測試（單元測試 + E2E 測試）
- 測試失敗 → 迭代修復流程
- 通過 → merge + 更新 STATE

### 原則

- **測試是「按模組」不是「按 Issue」**
- **E2E 測試由 Sonnet 在 /impl 階段撰寫**（不只執行）
- **想不清楚怎麼測試 = 條件不夠具體，要回到 /design 重新討論**
- **沒有測試案例的 Issue 不能開始 /impl**
- **測試失敗時信任 Agent 協作機制**，讓 Haiku → Sonnet → Opus 自動處理

---

## 文件撰寫規範

> **重要**：所有新增的組件和模組都必須撰寫文檔，這不是可選項。

### 實作階段（/impl）必須撰寫的文件

#### 後端開發

| 文件類型 | 何時撰寫 | 範例 |
|---------|---------|------|
| **JSDoc 註解** | 每個 Controller、Service、Repository | 說明類別職責、方法用途、參數 |
| **單元測試** | 每個方法（TDD 先寫測試） | `*.spec.ts` |
| **整合測試** | Service + Repository | `*.integration-spec.ts` |
| **API Contract** | 新增或修改 API 前 | `STATE/api-contract.yaml` |

#### 前端開發

| 文件類型 | 何時撰寫 | 範例 |
|---------|---------|------|
| **JSDoc 註解** | 每個組件、Hook、Utils | 說明組件用途、props、使用範例 |
| **Storybook Stories** | 每個 UI 組件 | `*.stories.tsx`（至少 2 個場景） |
| **組件清單** | 新增組件後 | 更新 `src/components/README.md` |
| **單元測試** | 每個 Hook、Utils | `*.test.tsx` |

### JSDoc 撰寫規範

```typescript
/**
 * [一句話描述組件/類別/方法的用途]
 *
 * [可選的詳細說明]
 *
 * @example
 * // 簡單的使用範例
 * const result = myFunction(param);
 */
export function myFunction(param: string): string {
  // ...
}

interface Props {
  /** prop1 的說明 */
  prop1: string;

  /**
   * prop2 的說明
   * @default 10
   */
  prop2?: number;
}
```

### Storybook Stories 撰寫規範

每個 UI 組件必須包含：
1. **Default** - 預設狀態
2. **至少一個變體** - Loading/Error/Disabled/WithData 等

```typescript
// ComponentName.stories.tsx
import type { Meta, StoryObj } from '@storybook/react';
import { ComponentName } from './ComponentName';

const meta: Meta<typeof ComponentName> = {
  title: 'Category/ComponentName',
  component: ComponentName,
};

export default meta;
type Story = StoryObj<typeof ComponentName>;

export const Default: Story = {
  args: { /* 預設 props */ },
};

export const Loading: Story = {
  args: { /* Loading 狀態 */ },
};
```

### 文件檢查清單（/impl 完成前）

**後端**：
- [ ] 所有新增的類別都有 JSDoc 註解
- [ ] 所有 public 方法都有說明和 `@example`
- [ ] 單元測試覆蓋率 > 80%
- [ ] 整合測試涵蓋主要流程
- [ ] API Contract 已更新（如有新增/修改 API）

**前端**：
- [ ] 所有組件都有 JSDoc 註解和 `@example`
- [ ] 所有 UI 組件都有 Storybook Stories（至少 2 個場景）
- [ ] `components/README.md` 已更新組件清單
- [ ] 自訂 Hook 和 Utils 有單元測試
- [ ] 設計令牌（`theme/tokens.ts`）的新增項目有註解說明

### 文件存放位置

完整的文件組織指南請參考：`STATE/developing/documentation-guide.md`

**快速參考**：
- 系統級文件：`STATE/` 目錄（長期保留）
- 開發中文件：`STATE/developing/` 目錄（Epic 完成後歸檔）
- 前端專案文件：`mobile/docs/` 目錄（長期保留）
- 組件文檔：組件旁邊（`.tsx` + `.stories.tsx` + `README.md`）

### 原則

- **先寫文檔，再寫程式碼**：JSDoc 和測試是 TDD 的一部分
- **文檔是給人看的**：用清晰的語言和範例，不要只寫型別
- **Storybook 是活文檔**：設計師和其他開發者會用它查看組件
- **沒有文檔的程式碼不能 merge**：PR review 會檢查文檔完整性

---

## Contract 規則

- `STATE/api-contract.yaml` 是 API 唯一來源
- 開發中的 contract 在 `STATE/developing/xxx.md`
- 改 API 先改 contract，再改程式碼
- `/check` 時 Contract 測試驗證一致性

---

## STATE 文件更新規則

STATE 文件必須與程式碼保持同步，以下是各階段的更新責任：

### /plan 和 /design 階段

| 文件 | 更新時機 |
|------|---------|
| `api-contract.yaml` | 新增或修改 API endpoints |
| `overview.md` | 新增核心組件、改變架構設計 |
| `decisions.md` | 做出重要技術決策 |

### /impl 階段

| 文件 | 更新時機 |
|------|---------|
| `api-contract.yaml` | 實作 API 時確認 Contract 正確 |
| `decisions/` | 實作中做出重大技術決策時創建 ADR |

### /ship 階段（強制檢查）

| 文件 | 檢查項目 |
|------|---------|
| `modules.md` | 新增的 Controller、Service、Repository、Hook、Page |
| `tests.md` | 新增的 E2E 測試 |
| `api-contract.yaml` | API 變更是否已記錄 |
| `decisions/` | 重大決策是否已記錄（ADR） |
| `overview.md` | 架構變更是否已反映 |
| `spec.md` | 功能變更是否已記錄 |

**/ship Skill 會強制檢查以上所有文件**，每個更新獨立 commit。

### 重構後

| 文件 | 更新時機 |
|------|---------|
| `overview.md` | 移動檔案位置、改變目錄結構 |
| `modules.md` | 重新命名或移動模組 |

### 原則

- **先改文件，再改程式碼**（Contract-first）
- **/ship 階段強制檢查** STATE 文件（不會遺漏）
- 發現文件與程式碼不符時，**立即修正**
- 每個 STATE 文件更新獨立 commit

---

## 資料庫操作規則

> 根據專案使用的 ORM/資料庫調整此段落

### 禁止的操作

以下操作會導致資料遺失，**任何情況下都禁止執行**：

- 清空整個資料庫
- 破壞性 SQL（DROP TABLE, TRUNCATE 等）
- 無 WHERE 條件的 DELETE

### 需要用戶確認的操作

以下操作可能影響現有資料，**必須先詢問用戶確認**：

- 刪除 column（會遺失該欄位所有資料）
- 刪除 table（會遺失該表格所有資料）
- 修改 column 類型（可能導致資料轉換失敗）
- 重新命名 column/table（可能破壞現有程式碼）

### Production 環境規則

1. **絕對禁止**直接操作 production 資料庫
2. 所有變更必須透過 migration 檔案
3. Migration 檔案必須經過 code review
4. 部署前必須在 staging 環境測試
5. 重大變更需要資料備份計畫


---

## 分工判斷

**值得分的條件**（必須同時滿足）：

| 條件 | 說明 |
|------|------|
| 真正獨立 | 可以各自完成 |
| 不衝突 | 不改同一個檔案 |
| 有時間效益 | 分了更快 |

**不值得分的情況**：任務很小、強依賴、改同檔案

---

## 階段分離

- 設計、實作、驗證分開對話
- 每個 command 只讀必要的文件
- `/clear` 後用 command 接續

### /clear 後如何接續

| 資訊 | 來源 |
|------|------|
| 任務資訊 | `gh issue view #123` |
| 本地進度 | `.claude/current-task.md` |
| 系統規格 | `STATE/` 目錄 |

---

## 語言原則

**思考用英文，溝通用繁體中文**

所有用戶會看到的內容使用繁體中文：
- 對話、註解、Commit、文件、Issue/PR

> 根據團隊語言習慣調整此段落

---

## Git 工作流程

### 分支策略

```
develop (日常開發) → main (staging/production)
```

| 分支 | 用途 | 部署環境 |
|------|------|---------|
| `develop` | 日常開發整合 | 本地 |
| `main` | production/staging | 根據專案設定 |
| `issue/xxx` | 功能開發 | 本地 |

### 分支命名

```
issue/123-fix-login-error    # 一般 Issue
wp/001-feature-name          # Epic 的子任務
```

### Commit 格式

```
<動作>: <簡短描述> (#123)

- 變更項目 1
- 變更項目 2

🤖 Generated with [Claude Code](https://claude.com/claude-code)
Co-Authored-By: Claude <noreply@anthropic.com>
```

### 日常開發流程

```bash
# 1. 從 develop 建立功能分支
git checkout develop && git pull
git checkout -b issue/123-xxx

# 2. 開發完成後 merge 回 develop
git checkout develop && git pull
git merge issue/123-xxx --no-ff
git push origin develop

# 3. 關閉 Issue
gh issue close 123
```

### 部署流程

```bash
# 確認 develop 穩定後，merge 到 main
git checkout main && git pull
git merge develop --no-ff
git push origin main

# 部署到 production（根據專案的 CI/CD 設定）
# - 可能是自動觸發
# - 或需要手動 release
```

---

## 快速參考

### 關鍵文件位置

| 文件 | 位置 |
|------|------|
| 系統總覽 | `STATE/overview.md` |
| API Contract | `STATE/api-contract.yaml` |
| 功能規格 | `STATE/spec.md` |
| 測試清單 | `STATE/tests.md` |
| 決策記錄（索引） | `STATE/decisions.md` |
| 決策記錄（ADR） | `STATE/decisions/` |
| 模組清單 | `STATE/modules.md` |
| 程式碼結構 | `.snapshots/index.json` |
| 當前任務 | `.claude/current-task.md` |
| **Agent 指引** | `.claude/agents/`（自包含的 Subagent prompts） |
| **Skills**（impl/review/ship） | `.claude/skills/`（使用 Task tool 調用 Subagents） |
| **Commands**（自定義指令） | `.claude/commands/`（Markdown 指引） |
| **舊 Commands（歸檔）** | `.claude/archive/commands/`（參考用） |

### 關鍵指令

```bash
# Issue 管理
gh issue list
gh issue view 123
gh label list

# Git
git checkout -b issue/123-xxx
git worktree add ../${PROJECT_NAME}-123 -b issue/123-xxx
```
