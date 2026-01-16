# /open Skill

**用途**：快速問題理解和 Issue 創建（取代內建 Plan Mode）

**為什麼不用內建 Plan Mode？**
- 內建 Plan Mode 有固定流程，會覆蓋我們的自定義流程
- 我們需要「Create Issue First」和快速交給 /design 的流程
- 內建 Plan Mode 會做過多研究，繞過設計階段

---

## 觸發時機

**何時使用 `/open`**：
- 用戶報告錯誤或問題
- 用戶提出新功能需求
- 用戶想要討論改進或重構
- 任何需要「規劃」的情況

**與內建 Plan Mode 的差異**：
- ✅ `/open` Skill：Create Issue First → 快速澄清 → 交給 /design
- ❌ 內建 Plan Mode (Shift+Tab)：深入研究 → 寫計畫文件 → 請求批准

---

## 輸入參數

**`$ARGUMENTS`**（可選）：用戶的問題描述或需求

**範例**：
```bash
/open 登入後過一段時間會被登出
/open
```

如果沒有提供參數，直接從用戶的前一條訊息中理解問題。

---

## ⚠️ 核心原則

### 1. Create Issue First

**收到問題立即開 Issue**（不是討論完才開）

### 2. 快速、輕量、5 分鐘內完成

**時間限制**：
- Step 1（創建 Issue）：1 分鐘
- Step 2（澄清問題）：0-3 分鐘（如果問題已清楚，跳過）
- Step 3（詢問用戶）：1 分鐘

**總計**：5 分鐘內完成整個 /open 流程

### 3. 不做深入研究（交給 /design）

**允許的行為**：
- ✅ 理解問題是什麼
- ✅ 澄清基本資訊（最多 1-2 個問題）
- ✅ 判斷 Issue 類型（bug/feature/enhancement）

**禁止的行為**：
- ❌ 搜尋程式碼（/design 的工作）
- ❌ WebSearch 業界做法（/design 的工作）
- ❌ WebFetch 官方文檔（/design 的工作）
- ❌ 提出多個解決方案（/design 的工作）
- ❌ 評估優缺點（/design 的工作）
- ❌ 定義 User Stories（/design 的工作）
- ❌ 定義驗證標準（/design 的工作）

**原則**：如果你想要搜尋、研究、提方案，那就不是 /open 的工作，應該交給 /design！

---

## 執行步驟

### Step 1：立即創建 Issue

⚠️ **這是第一步，不能跳過！**

#### 1.1 快速判斷 Issue 類型

根據問題描述快速判斷：

| 類型 | Label | 觸發詞 |
|------|-------|--------|
| Bug | `type:bug` | 錯誤、失敗、壞掉、無法、不能 |
| Feature | `type:feature` | 新功能、實作、加入、想要 |
| Enhancement | `type:enhancement` | 改進、優化、提升、更好 |
| Chore | `type:chore` | 升級、更新、維護、重構 |

**如果不確定**：預設使用 `type:feature`，之後可以調整。

#### 1.2 創建 Issue

```bash
gh issue create \
  --title "[簡短描述問題]" \
  --body "$(cat <<'EOF'
## 問題描述
[用戶的原始問題描述]

## 背景
[如果已知]

## 期望行為
[如果已知]

---

**建立方式**：透過 /open Skill 創建
**狀態**：待澄清和設計
EOF
)" \
  --label "type:xxx,status:draft"
```

**標題命名規則**：
- Bug：`[Bug] 簡短描述`（例如：`[Bug] 登入後會自動登出`）
- Feature：`[Feature] 簡短描述`（例如：`[Feature] 實作推送通知功能`）
- Enhancement：`[Enhancement] 簡短描述`（例如：`[Enhancement] 改進登入流程`）
- Chore：`[Chore] 簡短描述`（例如：`[Chore] 升級 React Native 到 0.75`）

#### 1.3 告知用戶

```markdown
✅ 已創建 Issue #xxx 追蹤此問題

**Issue 類型**：{type}
**當前狀態**：status:draft

接下來我會快速確認問題描述是否清楚，然後建議執行 /design 進行深入研究。
```

---

### Step 2：快速澄清問題（如需要）

⚠️ **重要：只做基本理解，不做深入研究！**

#### 2.1 判斷是否需要澄清

**問題描述已經清楚**（包含以下資訊）：
- 什麼問題 / 什麼需求
- （Bug）如何重現 / （Feature）為什麼需要
- 期望的結果

→ **跳過 Step 2，直接到 Step 3**

**問題描述不夠清楚**：
- 不確定具體是什麼問題
- 不知道如何重現（Bug）
- 不清楚期望行為

→ **繼續 Step 2.2**

#### 2.2 提出澄清問題（最多 1-2 個）

**只問基本資訊**，不要深挖：

**Bug 的澄清問題範例**：
```markdown
為了更好地理解這個問題，請問：

1. 這個問題是在什麼情況下發生的？（例如：登入後多久？特定操作後？）
2. 期望的行為是什麼？（例如：應該保持登入狀態）
```

**Feature 的澄清問題範例**：
```markdown
為了更好地理解這個需求，請問：

1. 這個功能的主要使用場景是什麼？（例如：誰會用？什麼時候用？）
2. 期望達成什麼目標？（例如：提升轉換率？改善用戶體驗？）
```

**時間限制**：最多問 1-2 個問題，不要連續問超過 2 輪。

#### 2.3 記錄澄清結果（如有）

如果用戶回答了澄清問題，記錄到 Issue：

```bash
gh issue comment #xxx --body "$(cat <<'EOF'
## 問題澄清

### 重現步驟
1. ...
2. ...

### 期望行為
...

### 補充資訊
...

---

**下一步**：建議執行 /design 進行深入研究和方案設計。
EOF
)"
```

---

### Step 3：詢問用戶下一步

⚠️ **重要：使用 AskUserQuestion 工具明確詢問**

**根據 Step 2 的執行情況，提供不同的選項**：

---

#### 情況 A：跳過了 Step 2（問題已清楚）

**先明確告訴用戶 AI 理解了什麼**：

```markdown
✅ 問題描述已經清楚

我理解的內容：
- 問題性質：[Bug/Feature/Enhancement/Chore]
- 核心問題：[一句話描述]
- [如果是 Bug] 重現場景：[用戶提供的場景]
- [如果是 Feature] 主要目標：[用戶想要達成的目標]

無需進一步澄清，可以直接開始設計階段。
```

**然後詢問下一步（只提供 2 個選項）**：

```typescript
AskUserQuestion({
  questions: [{
    question: "Issue 已創建且問題清楚，請選擇下一步行動？",
    header: "下一步",
    multiSelect: false,
    options: [
      {
        label: "開始設計（推薦）",
        description: "/design 會進行深入研究、技術方案設計、定義 User Stories 和驗證標準"
      },
      {
        label: "稍後處理",
        description: "Issue 保持 status:draft，稍後再處理"
      }
    ]
  }]
})
```

---

#### 情況 B：執行了 Step 2（問了澄清問題）

**詢問下一步（提供 3 個選項）**：

```typescript
AskUserQuestion({
  questions: [{
    question: "Issue 已創建，請選擇下一步行動？",
    header: "下一步",
    multiSelect: false,
    options: [
      {
        label: "開始設計（推薦）",
        description: "/design 會進行深入研究、技術方案設計、定義 User Stories 和驗證標準"
      },
      {
        label: "繼續澄清",
        description: "還有其他細節需要確認"
      },
      {
        label: "稍後處理",
        description: "Issue 保持 status:draft，稍後再處理"
      }
    ]
  }]
})
```

---

### Step 4：根據用戶選擇執行

#### 選項 A：開始設計

1. **更新 Issue 標籤**：
   ```bash
   gh issue edit #xxx --add-label "status:designing" --remove-label "status:draft"
   ```

2. **自動執行 /design**：
   ```markdown
   已更新 Issue #xxx 為 status:designing，正在執行 /design...
   ```

3. **使用 Skill tool 調用 /design**：
   ```
   Skill: "design"
   Arguments: "#xxx"
   ```

4. **/design 會進行**（這些都不是 /open 的工作）：
   - 深入研究（WebSearch + WebFetch + 程式碼搜尋）
   - 技術方案設計（多方案評估）
   - 定義 User Stories（Happy Path + Edge Cases）
   - 定義驗證標準和測試方法

#### 選項 B：繼續澄清

1. **詢問更多澄清問題**（仍限基本資訊）：
   - 最多再問 1 個問題
   - 不要超過 2 輪澄清

2. **記錄到 Issue comments**

3. **澄清完再次執行 Step 3**（詢問用戶）

#### 選項 C：稍後處理

1. **Issue 保持 `status:draft`**

2. **告知用戶**：
   ```markdown
   ✅ Issue #xxx 已記錄

   **當前狀態**：status:draft

   隨時可以執行 `/design #xxx` 開始深入研究和設計。

   或者直接執行 `/impl #xxx`（如果已經很清楚要做什麼）。
   ```

---

## 完成信號

/open Skill 完成時，會出現以下其中一種情況：

### 情況 1：自動執行 /design

```markdown
✅ /open 完成

**Issue**：#xxx
**下一步**：自動執行 /design

正在進行深入研究和方案設計...
```

然後 /design Skill 接手執行。

### 情況 2：等待用戶澄清

```markdown
✅ /open 暫停

**Issue**：#xxx
**當前狀態**：等待用戶提供更多資訊

請回答上面的澄清問題，我會記錄到 Issue 中。
```

用戶回答後，/open 繼續執行（回到 Step 3）。

### 情況 3：稍後處理

```markdown
✅ /open 完成

**Issue**：#xxx
**當前狀態**：status:draft

隨時可以執行 `/design #xxx` 或 `/impl #xxx` 繼續。
```

---

## 範例對話流程

### 範例 1：問題描述清楚（最快流程）

```markdown
用戶：
/open TestFlight 上登入後過一段時間就會被登出

---

AI：
✅ 已創建 Issue #181 追蹤此問題

**Issue 類型**：Bug
**當前狀態**：status:draft

✅ 問題描述已經清楚

我理解的內容：
- 問題性質：Bug
- 核心問題：登入後過一段時間會自動登出
- 重現場景：TestFlight 環境
- 期望行為：登入狀態應該保持

無需進一步澄清，可以直接開始設計階段。

[使用 AskUserQuestion 詢問下一步 - 只提供 2 個選項：開始設計、稍後處理]

---

用戶選擇：「開始設計」

---

AI：
已更新 Issue #181 為 status:designing，正在執行 /design...

[自動執行 /design #181]
```

**總時間**：< 2 分鐘
**關鍵改進**：明確告訴用戶 AI 理解了什麼，不提供「繼續澄清」選項

---

### 範例 2：需要澄清（標準流程）

```markdown
用戶：
/open 登入有問題

---

AI：
✅ 已創建 Issue #182 追蹤此問題

**Issue 類型**：Bug
**當前狀態**：status:draft

為了更好地理解這個問題，請問：

1. 具體是什麼問題？（例如：無法登入？登入後被登出？登入很慢？）
2. 是在什麼情況下發生的？

---

用戶：
是登入後過一段時間會自動登出，大概 1-2 小時

---

AI：
[記錄澄清結果到 Issue #182]

已記錄到 Issue #182。

[使用 AskUserQuestion 詢問下一步 - 提供 3 個選項：開始設計、繼續澄清、稍後處理]

---

用戶選擇：「開始設計」

---

AI：
已更新 Issue #182 為 status:designing，正在執行 /design...

[自動執行 /design #182]
```

**總時間**：< 5 分鐘
**關鍵差異**：因為執行了 Step 2（問了問題），所以提供「繼續澄清」選項

---

### 範例 3：稍後處理

```markdown
用戶：
/open 想要實作推送通知功能

---

AI：
✅ 已創建 Issue #183 追蹤此需求

**Issue 類型**：Feature
**當前狀態**：status:draft

需求描述已經清楚（實作推送通知功能），接下來建議執行 /design 進行深入研究。

[使用 AskUserQuestion 詢問下一步]

---

用戶選擇：「稍後處理」

---

AI：
✅ /open 完成

**Issue**：#183
**當前狀態**：status:draft

隨時可以執行 `/design #183` 開始深入研究和設計。
```

---

## ❌ 錯誤範例（Plan 做太多）

**錯誤**：/open 開始做 /design 的工作

```markdown
用戶：
/open TestFlight 上登入後過一段時間就會被登出

---

AI：
✅ 已創建 Issue #181。

讓我研究一下...

[搜尋程式碼] ← ❌ 錯誤！這是 /design 的工作
[Grep "token" src/] ← ❌ 錯誤！
[Read authStore.ts] ← ❌ 錯誤！

我發現可能的原因：
1. Access Token 過期時間太短 ← ❌ 錯誤！這是 /design 的分析
2. Refresh Token 刷新機制不穩定 ← ❌ 錯誤！

推薦方案：
- 延長 Token 時間 ← ❌ 錯誤！這是 /design 的方案設計
- 實作重試機制 ← ❌ 錯誤！

---

❌ 這樣就完全繞過了 /design，浪費了設計階段的價值！
```

**正確做法**：
```markdown
AI：
✅ 已創建 Issue #181 追蹤此問題

問題描述已經清楚，接下來建議執行 /design 進行深入研究。

[使用 AskUserQuestion 詢問下一步]

↓ 讓 /design 去做深入研究！
```

---

## 檢查清單

在執行 /open 時，確認以下項目：

- [ ] **Step 1 完成**：Issue 已創建（gh issue create）
- [ ] **快速判斷**：判斷了 Issue 類型（bug/feature/enhancement/chore）
- [ ] **澄清問題**（如需要）：最多問 1-2 個基本問題
- [ ] **沒有深入研究**：沒有搜尋程式碼、WebSearch、提方案
- [ ] **時間限制**：整個流程在 5 分鐘內完成
- [ ] **詢問用戶**：使用 AskUserQuestion 明確詢問下一步
- [ ] **執行下一步**：根據用戶選擇執行（通常是自動執行 /design）

---

## 原則

- ✅ **Create Issue First**：收到問題立即開 Issue
- ✅ **快速、輕量**：5 分鐘內完成
- ✅ **基本理解**：只理解問題是什麼，不深入研究
- ✅ **明確詢問**：使用 AskUserQuestion 詢問下一步
- ✅ **自動接續**：用戶選擇「開始設計」後自動執行 /design
- ❌ **不做深入研究**：搜尋、調查、方案設計都是 /design 的工作
- ❌ **不繞過設計**：確保 /design 的價值不被跳過
