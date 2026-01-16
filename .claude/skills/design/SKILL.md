# /design Skill

**用途**：技術調研 + User Stories 定義 + 驗證標準設計

**觸發時機**：
- Plan Mode 完成後，用戶選擇「創建 Issue 並開始設計」
- 或手動執行：`/design #123`

---

## 輸入參數

**`#170`**：GitHub Issue 號碼（例如：`123`）

---

## 職責

1. **Research**（技術調查）
   - WebSearch 業界做法
   - WebFetch 官方文檔
   - 搜尋已知問題和坑

2. **定義 User Stories**（三層）
   - Happy Paths（正常流程）
   - Alternative Paths（替代流程）
   - **Edge Cases**（邊緣情況）← 重點！

3. **定義 Verification Criteria**
   - 每個 Story 的驗收條件

4. **初步定義 Verification Methods**
   - 簡單場景：直接定義
   - 複雜場景：標記 `needs-verify-design`

5. **判斷是否需要 /verify-design**
   - 有複雜場景 → 自動呼叫
   - 全部簡單 → 直接進入用戶確認

6. **用戶確認**
   - 使用 AskUserQuestion 呈現設計和驗證標準
   - 確認後自動呼叫 /impl

---

## 執行步驟

### 1. 讀取 Issue 資訊

```bash
gh issue view #170 --json title,body,labels,assignees
```

**確認以下資訊**：
- Issue 標題和描述
- 需求背景
- 目標和範圍
- 相關的 Scope（frontend/backend）

如果 Issue 資訊不足，標記為 `status:needs-clarification` 並停止。

---

### 2. Research（技術調查）

**目標**：了解業界最佳實踐、官方建議、常見坑

#### 2.1 WebSearch 業界做法

針對功能關鍵字進行搜尋：

```bash
# 範例：登入功能
WebSearch "React Native login best practices 2026"
WebSearch "NestJS authentication best practices 2026"
WebSearch "JWT vs Session authentication pros cons"
```

**搜尋重點**：
- 業界最佳實踐
- 常見錯誤和坑
- 效能考量
- 安全性考量

#### 2.2 WebFetch 官方文檔

如果涉及特定技術，閱讀官方文檔：

```bash
# 範例：使用 Expo SecureStore
WebFetch "https://docs.expo.dev/versions/latest/sdk/securestore/" \
  "how to use SecureStore for storing tokens"
```

#### 2.3 搜尋已知問題

在專案中搜尋相關程式碼和問題：

```bash
# 搜尋相關功能
Grep "authService" --type ts --output_mode files_with_matches

# 搜尋相關測試
Grep "auth.*spec" --type ts --output_mode files_with_matches
```

#### 2.4 產出研究報告

將研究結果整理為 Issue comment：

```markdown
## 技術調研報告

### 業界最佳實踐
- [來源 1]：建議...
- [來源 2]：建議...

### 技術選型
- **方案 A**：優點... 缺點...
- **方案 B**：優點... 缺點...
- **推薦**：方案 A，原因...

### 已知問題和坑
- [問題 1]：...解決方法...
- [問題 2]：...解決方法...

### 相關專案程式碼
- `src/app/auth/` - 現有認證邏輯
- `test/auth.e2e-spec.ts` - 現有測試

### 參考資料
- [標題](URL)
- [標題](URL)
```

使用以下指令新增 comment：

```bash
gh issue comment #170 --body "$(cat <<'EOF'
... 研究報告內容 ...
EOF
)"
```

---

### 3. 定義 User Stories（三層）

**重要**：使用 Gherkin 格式（Given-When-Then）

#### 3.1 Happy Paths（正常流程）

**定義**：用戶按照預期路徑使用功能

**範例**：
```gherkin
Story 1: 成功登入
Given 用戶在登入頁
And 用戶已註冊帳號
When 用戶輸入正確的 email 和密碼
And 點擊「登入」按鈕
Then 系統驗證帳密
And 返回 Access Token 和 Refresh Token
And 導航到首頁
And 顯示「歡迎回來」訊息
```

#### 3.2 Alternative Paths（替代流程）

**定義**：用戶使用替代方式或遇到常見錯誤

**範例**：
```gherkin
Story 2: 密碼錯誤
Given 用戶在登入頁
When 用戶輸入錯誤密碼
And 點擊「登入」按鈕
Then 顯示「帳號或密碼錯誤」
And 清空密碼欄位
And 不會導航
```

#### 3.3 Edge Cases（邊緣情況）⚠️ 重點！

**定義**：極端情況、異常情況、邊界條件

**範例**：
```gherkin
Story 3: 網路斷線時登入
Given 用戶在登入頁
And 網路已斷線
When 用戶輸入帳密並點擊登入
Then 顯示「網路錯誤，請檢查連線」
And 提供重試按鈕
And App 不會崩潰

Story 4: 登入時 Token 過期
Given 用戶已登入
And Refresh Token 已過期
When 用戶操作需要認證的功能
Then 自動導航到登入頁
And 顯示「登入已過期，請重新登入」

Story 5: 輸入極長密碼（10000 字）
Given 用戶在登入頁
When 用戶輸入 10000 字的密碼
And 點擊「登入」按鈕
Then 顯示「密碼長度不能超過 100 字」
And 不會發送請求
And 不會崩潰

Story 6: 併發登入（同一帳號同時登入）
Given 用戶在兩個裝置上
When 兩個裝置同時登入同一帳號
Then 兩個裝置都成功登入
And 舊的 Token 仍然有效（或被撤銷，視設計而定）
```

**Edge Cases 檢查清單**：
- [ ] 網路錯誤（斷線、超時、慢速）
- [ ] 極端輸入（空值、超長字串、特殊字元）
- [ ] 併發操作（Race Condition）
- [ ] 邊界條件（最小值、最大值、零、負數）
- [ ] 認證過期（Token 過期）
- [ ] 第三方服務失敗（OAuth、推送通知）
- [ ] 裝置限制（記憶體不足、儲存空間不足）

---

### 4. 定義 Verification Criteria（驗證標準）

**目標**：為每個 User Story 定義明確的驗收條件

**範例**（Story 3: 網路斷線時登入）：

```markdown
### Verification Criteria

✅ 偵測到網路錯誤
✅ 顯示友善錯誤訊息「網路錯誤，請檢查連線」
✅ 提供「重試」按鈕
✅ 點擊重試後重新嘗試登入
✅ App 不會崩潰
✅ 不會顯示技術性錯誤訊息（如 "Network Error: ECONNREFUSED"）
```

**原則**：
- 每個條件必須是可測試的
- 使用「✅」標記條件（方便驗證）
- 避免模糊的描述（例如：「正常運作」）

---

### 5. 初步定義 Verification Methods（驗證方法）

**目標**：定義如何測試每個 User Story

#### 5.1 簡單場景 → 直接定義

**範例**（Story 1: 成功登入）：

```markdown
### Verification Methods

**單元測試**（Jest）：
- 檔案：`src/app/auth/auth.service.spec.ts`
- 測試：`should return tokens when login successful`
- Mock：`UserRepository.findByEmail()`

**整合測試**（Jest + TestContainers）：
- 檔案：`src/app/auth/auth.integration-spec.ts`
- 測試：`should login with real database`
- 環境：PostgreSQL (TestContainers)

**E2E 測試**（Playwright）：
- 檔案：`test/auth.e2e-spec.ts`
- 測試：`POST /auth/login should return 200 and tokens`
```

#### 5.2 複雜場景 → 標記 `needs-verify-design`

**範例**（Story 3: 網路斷線時登入）：

```markdown
### Verification Methods

⚠️ **需要研究** (`needs-verify-design`)

**問題**：如何模擬網路斷線？

**待研究**：
- 後端：如何 Mock 網路錯誤？
- 前端：如何模擬網路斷線？
- Mobile E2E：是否需要手動測試？

**初步方案**：
- 單元測試：Mock Service Worker (MSW)
- E2E 測試（後端）：Playwright route.abort()
- E2E 測試（Mobile）：手動測試（自動化困難）
```

#### 5.3 產出驗證方法摘要

```markdown
## 驗證方法摘要

### 自動化測試
- 單元測試：10 個（Jest）
- 整合測試：5 個（Jest + TestContainers）
- E2E 測試（後端）：8 個（Playwright）
- E2E 測試（Mobile）：3 個（Maestro）

### 手動驗證
- 推送通知測試（需實體裝置）
- 網路斷線測試（Mobile）

### 需要研究（`needs-verify-design`）
- Story 3: 網路斷線測試方法
- Story 6: 併發測試方法
```

---

### 6. 判斷是否需要 /verify-design

**檢查條件**：
```bash
# 計算標記 needs-verify-design 的數量
count=$(grep -c "needs-verify-design" design-draft.md)
```

**判斷邏輯**：
- `count > 0` → 需要 /verify-design
- `count == 0` → 跳過，直接進入用戶確認

**如果需要 /verify-design**：

```markdown
偵測到 {count} 個複雜驗證場景需要研究，自動執行 /verify-design...
```

**使用 Skill tool 調用 /verify-design**：

```
Skill: "verify-design"
Arguments: "#170"
```

**等待 /verify-design 完成**，然後繼續下一步。

---

### 7. 更新 Issue Body

**目標**：將設計規格寫入 Issue body

#### 7.1 生成 Issue Body 內容

使用以下格式：

```markdown
# Issue #170: [Issue 標題]

## 需求描述
[從原始 Issue body 複製]

## 技術方案
[Research 結果摘要]

---

## User Stories

### Happy Paths

#### Story 1: 成功登入
（Gherkin 格式 Given-When-Then）

**Verification Criteria:**
✅ 條件 1
✅ 條件 2

**Verification Methods:**
1. 單元測試：工具、Mock、檔案路徑
2. E2E 測試：工具、環境、檔案路徑

### Alternative Paths

#### Story 2: 密碼錯誤
（同上）

### Edge Cases

#### Story 3: 網路斷線時登入
（同上）

---

## 測試覆蓋總結
- Happy Paths: X 個 Stories → Y 個測試
- Alternative Paths: X 個 Stories → Y 個測試
- Edge Cases: X 個 Stories → Y 個測試
- 總計：Z 個自動化測試，N 項手動驗證

## 測試工具需求
- Jest（已安裝）
- Mock Service Worker（需安裝）
- k6（需安裝）

---

## 參考資料
- [標題](URL)
- [標題](URL)
```

#### 7.2 更新 Issue

```bash
# 將設計規格寫入臨時文件
cat > /tmp/issue-body.md <<'EOF'
... Issue body 內容 ...
EOF

# 更新 Issue
gh issue edit #170 --body-file /tmp/issue-body.md
```

#### 7.3 更新 Issue 標籤

```bash
# 移除 status:draft 或 status:designing
# 加上 status:ready
gh issue edit #170 --remove-label "status:draft" --remove-label "status:designing" --add-label "status:ready"
```

---

### 8. 用戶確認設計

⚠️ **重要：先呈現設計摘要，再詢問用戶！**

---

#### 步驟 A：呈現設計摘要（必須先輸出）

**在詢問前，必須先輸出以下內容**：

```markdown
# ✅ 設計完成 - Issue #{ISSUE_NUMBER}

## 📊 研究結論

### 技術調研摘要
[總結 WebSearch 和 WebFetch 的研究成果]
- 業界做法：[1-2 句話總結]
- 官方建議：[1-2 句話總結]
- 已知問題：[如果有]

### 解決方案
[一段話說明選擇的技術方案和理由]

---

## 📝 User Stories（{總數} 個）

### Happy Paths（{數量} 個）
1. [Story 標題] - [一句話描述]
2. [Story 標題] - [一句話描述]

### Alternative Paths（{數量} 個）
1. [Story 標題] - [一句話描述]

### Edge Cases（{數量} 個）
1. [Story 標題] - [一句話描述]

---

## ✓ 驗證方法（{總數} 個測試）

### 自動化測試
- 單元測試：{數量} 個
- 整合測試：{數量} 個
- E2E 測試：{數量} 個

### 測試工具
- [列出使用的測試工具，例如：Jest、Playwright、Mock Service Worker]

### 手動驗證（如有）
- [列出需要手動驗證的項目]

---

## 📋 實作策略

### 實作順序
1. [第一步做什麼]
2. [第二步做什麼]
3. [第三步做什麼]

### 預估工作量
- 預估 Commit 數：[數量] 個
- 預估測試數：[數量] 個

---

完整設計規格已寫入 Issue #{ISSUE_NUMBER} 的 body，可以點擊查看完整細節。
```

---

#### 步驟 B：詢問用戶下一步

**只有在輸出完設計摘要後，才能使用 AskUserQuestion**：

```typescript
AskUserQuestion({
  questions: [{
    question: "設計規格已完成（見上方摘要），請確認是否開始實作？",
    header: "確認設計",
    multiSelect: false,
    options: [
      {
        label: "開始實作（推薦）",
        description: "自動執行 /impl，開始 TDD 實作"
      },
      {
        label: "修改設計",
        description: "需要調整設計規格"
      },
      {
        label: "稍後處理",
        description: "Issue 已標記為 status:ready，稍後執行 /impl"
      }
    ]
  }]
})
```

#### 8.1 選項 A：開始實作

```bash
# 自動執行 /impl
```

使用 Skill tool：

```
Skill: "impl"
Arguments: "#170"
```

#### 8.2 選項 B：修改設計

```markdown
請告訴我需要修改哪些部分？

- User Stories？
- Verification Criteria？
- Verification Methods？
- 技術方案？
```

根據用戶反饋修改設計，然後再次執行步驟 7 和 8。

#### 8.3 選項 C：稍後處理

```markdown
✅ 設計完成

Issue #{ISSUE_NUMBER} 已標記為 `status:ready`，隨時可以執行 `/impl #{ISSUE_NUMBER}` 開始實作。

設計摘要（見上方完整內容）：
- 研究結論：[一句話總結技術方案]
- User Stories：{總數} 個（Happy Paths: {數量}, Edge Cases: {數量}）
- 自動化測試：{總數} 個（單元測試 + 整合測試 + E2E 測試）
- 實作策略：[一句話總結實作順序]

完整設計規格已寫入 Issue body，研究報告已附加在 Issue comments。
```

---

## 停下來詢問用戶的情況

以下情況**必須停下來詢問用戶**：

1. **Issue 資訊不足**：
   - 需求描述不清楚
   - 缺少關鍵資訊
   - 標記為 `status:needs-clarification`

2. **技術方案選擇**：
   - 多個方案都可行，需要用戶決定
   - 使用 AskUserQuestion 提供選項

3. **設計完成後**：
   - 使用 AskUserQuestion 確認是否開始實作

4. **需要修改設計**：
   - 用戶選擇「修改設計」
   - 詢問需要修改的部分

---

## 輸出格式

### 研究報告（Issue Comment）

```markdown
## 技術調研報告

### 業界最佳實踐
...

### 技術選型
...

### 已知問題和坑
...

### 相關專案程式碼
...

### 參考資料
...
```

### 設計規格（Issue Body）

```markdown
# Issue #170: [標題]

## 需求描述
...

## 技術方案
...

---

## User Stories

### Happy Paths
...

### Alternative Paths
...

### Edge Cases
...

---

## 測試覆蓋總結
...

## 測試工具需求
...

---

## 參考資料
...
```

---

## 原則

- ✅ **必須先呈現設計摘要，再詢問用戶**：用戶需要知道研究結論、User Stories、驗證方法才能決定是否開始實作
- ✅ **重視 Edge Cases**：這是最容易忽略的部分
- ✅ **Verification Methods 要具體**：工具、檔案路徑、Mock 策略
- ✅ **複雜場景標記 needs-verify-design**：不要憑空想像測試方法
- ✅ **使用 Gherkin 格式**：Given-When-Then 清晰易讀
- ✅ **研究要全面**：業界做法 + 官方文檔 + 專案現狀
- ❌ **不要跳過用戶確認**：設計完成後必須詢問用戶
- ❌ **不要假設用戶需求**：資訊不足時停下來詢問
- ❌ **不要直接問「要不要開始實作」**：必須先呈現設計摘要
