# /verify-design Skill

**用途**：研究複雜驗證場景的測試方法

**觸發時機**：
- `/design` 發現複雜場景時自動觸發
- 或手動執行：`/verify-design #123`

---

## 輸入參數

**`#170`**：GitHub Issue 號碼（例如：`123`）

---

## 職責

研究標記為 `needs-verify-design` 的複雜驗證場景，產出具體的測試方法。

**研究流程**：
1. 讀取 Issue body，找出標記 `needs-verify-design` 的場景
2. 對每個場景：
   - 定義問題
   - WebSearch 調查測試方法
   - 評估方案（可行性、自動化程度、成本、可靠性）
   - 選擇最適合的工具組合
   - 產出具體測試方法
3. 更新 Issue body
4. 產出研究報告（Issue comment）

---

## 執行步驟

### 1. 讀取 Issue Body

```bash
gh issue view #170 --json body --jq '.body'
```

**尋找標記 `needs-verify-design` 的場景**：

```bash
# 提取所有標記的場景
grep -A 10 "needs-verify-design" issue-body.md
```

**確認以下資訊**：
- 場景描述（User Story）
- 需要研究的問題
- 初步方案（如有）

---

### 2. 對每個場景進行研究

#### 2.1 定義問題

**範例**：
```markdown
## 場景：網路斷線時登入

### 問題定義
如何模擬網路斷線情況，以測試 App 的錯誤處理？

### 測試層級
- 單元測試：Service 層如何處理網路錯誤？
- 整合測試：完整流程如何處理網路錯誤？
- E2E 測試（後端）：API 如何回應網路錯誤？
- E2E 測試（Mobile）：用戶在網路斷線時的體驗？

### 關鍵問題
- 如何 Mock 網路錯誤？
- 如何在 E2E 測試中模擬斷線？
- Mobile 測試是否需要手動？
```

---

#### 2.2 WebSearch 調查測試方法

**搜尋策略**：
- 先搜尋通用方法
- 再搜尋特定技術棧的方法
- 最後搜尋已知問題和坑

**範例搜尋**：

```bash
# 通用方法
WebSearch "how to test network offline scenarios 2026"

# 特定技術棧
WebSearch "Mock Service Worker network error Jest"
WebSearch "Playwright simulate network failure"
WebSearch "React Native test network offline"

# 工具評估
WebSearch "MSW vs nock network mocking comparison"
```

**記錄搜尋結果**：
```markdown
### 搜尋結果

#### 方法 1：Mock Service Worker (MSW)
- **來源**：[MSW 官方文檔](https://mswjs.io/)
- **適用**：單元測試、整合測試
- **原理**：攔截 HTTP 請求，回傳錯誤
- **優點**：不需修改程式碼、支援 Node.js 和瀏覽器
- **缺點**：需要安裝額外套件

#### 方法 2：Playwright route.abort()
- **來源**：[Playwright 文檔](https://playwright.dev/docs/network)
- **適用**：E2E 測試（後端）
- **原理**：攔截網路請求並中止
- **優點**：Playwright 內建、無需額外套件
- **缺點**：僅限 E2E 測試

#### 方法 3：手動測試
- **適用**：Mobile E2E 測試
- **原理**：手動關閉網路，測試 App
- **優點**：最接近真實情況
- **缺點**：無法自動化、耗時
```

---

#### 2.3 WebFetch 深入了解工具

**針對候選工具，深入閱讀文檔**：

```bash
# 範例：深入了解 MSW
WebFetch "https://mswjs.io/docs/api/setup-server" \
  "how to mock network error with MSW in Jest tests"
```

**記錄工具細節**：
```markdown
### MSW 詳細資訊

#### 安裝
\`\`\`bash
npm install -D msw@latest
\`\`\`

#### 設定（Node.js / Jest）
\`\`\`typescript
// src/test/mocks/handlers.ts
import { http, HttpResponse } from 'msw';

export const handlers = [
  http.post('/auth/login', () => {
    return HttpResponse.error();
  }),
];

// src/test/setup.ts
import { setupServer } from 'msw/node';
import { handlers } from './mocks/handlers';

export const server = setupServer(...handlers);

beforeAll(() => server.listen());
afterEach(() => server.resetHandlers());
afterAll(() => server.close());
\`\`\`

#### 使用範例
\`\`\`typescript
it('should handle network error', async () => {
  server.use(
    http.post('/auth/login', () => HttpResponse.error())
  );

  await expect(authService.login('user', 'pass'))
    .rejects.toThrow('Network error');
});
\`\`\`
```

---

#### 2.4 讀取 `STATE/verification-toolkit.md`

**檢查工具包是否已包含該工具**：

```bash
# 搜尋工具
Grep "Mock Service Worker" STATE/verification-toolkit.md
```

**如果已包含**：
- 參考工具包中的資訊
- 補充特定場景的使用方法

**如果未包含**：
- 考慮是否要加入工具包（通用工具才加入）
- 產出研究報告時說明這是特定場景的工具

---

#### 2.5 評估方案

**評估框架**：

| 方案 | 可行性 | 自動化程度 | 成本 | 可靠性 | 維護成本 | 推薦度 |
|------|--------|-----------|------|--------|---------|--------|
| MSW | ✅ 高 | ✅ 完全自動化 | 🟡 中（需安裝） | ✅ 高 | ✅ 低 | ⭐⭐⭐⭐⭐ |
| Playwright route.abort() | ✅ 高 | ✅ 完全自動化 | ✅ 低（內建） | ✅ 高 | ✅ 低 | ⭐⭐⭐⭐⭐ |
| 手動測試 | ✅ 高 | ❌ 無法自動化 | ✅ 低 | 🟡 中（人為因素） | ❌ 高 | ⭐⭐⭐ |

**評估說明**：
```markdown
### 方案評估

#### 推薦組合：MSW + Playwright + 手動測試

**單元測試**（MSW）：
- ✅ 測試 Service 層錯誤處理
- ✅ 快速、可靠、易於維護
- ✅ 完全自動化

**E2E 測試（後端）**（Playwright）：
- ✅ 測試完整 API 流程
- ✅ Playwright 內建功能，無需額外套件
- ✅ 完全自動化

**E2E 測試（Mobile）**（手動）：
- 🟡 測試真實用戶體驗
- ❌ 無法自動化（Maestro 難以模擬網路狀態）
- 🟡 建議：僅在 release 前手動測試

**總結**：
- 開發階段：自動化測試（MSW + Playwright）
- Release 前：手動測試（Mobile）
```

---

#### 2.6 產出具體測試方法

**格式**：

```markdown
## Verification Methods（更新版）

### 單元測試（Jest + MSW）

**工具**：Mock Service Worker (MSW)

**檔案**：`src/app/auth/auth.service.spec.ts`

**設定**（如尚未設定）：
\`\`\`typescript
// src/test/mocks/handlers.ts
import { http, HttpResponse } from 'msw';

export const handlers = [
  http.post('/auth/login', () => HttpResponse.error()),
];

// src/test/setup.ts
import { setupServer } from 'msw/node';
import { handlers } from './mocks/handlers';

export const server = setupServer(...handlers);

beforeAll(() => server.listen());
afterEach(() => server.resetHandlers());
afterAll(() => server.close());
\`\`\`

**測試案例**：
\`\`\`typescript
describe('AuthService - Network Error Handling', () => {
  it('should throw network error when login fails', async () => {
    server.use(
      http.post('/auth/login', () => HttpResponse.error())
    );

    await expect(authService.login('user@example.com', 'password'))
      .rejects
      .toThrow('Network error');
  });

  it('should retry login when network error occurs', async () => {
    let callCount = 0;
    server.use(
      http.post('/auth/login', () => {
        callCount++;
        if (callCount < 3) {
          return HttpResponse.error();
        }
        return HttpResponse.json({ token: 'abc123' });
      })
    );

    const result = await authService.loginWithRetry('user@example.com', 'password');
    expect(result.token).toBe('abc123');
    expect(callCount).toBe(3);
  });
});
\`\`\`

### E2E 測試（後端）（Playwright）

**工具**：Playwright route.abort()

**檔案**：`test/auth.e2e-spec.ts`

**測試案例**：
\`\`\`typescript
describe('Auth E2E - Network Error', () => {
  it('should return 500 when login service is unavailable', async ({ page, context }) => {
    await context.route('**/auth/login', route => route.abort());

    const response = await page.request.post('/auth/login', {
      data: { email: 'user@example.com', password: 'password' }
    });

    expect(response.status()).toBe(500);
    expect(await response.json()).toMatchObject({
      error: 'Service unavailable'
    });
  });
});
\`\`\`

### E2E 測試（Mobile）（手動）

**工具**：手動測試

**測試步驟**：
1. 在 iOS 模擬器或實體裝置上啟動 App
2. 導航到登入頁
3. **關閉網路**（iOS：設定 → Wi-Fi/行動數據 關閉）
4. 輸入帳密並點擊「登入」
5. **驗證**：
   - 顯示「網路錯誤，請檢查連線」
   - 提供「重試」按鈕
   - App 不會崩潰
6. **重新開啟網路**
7. 點擊「重試」
8. **驗證**：登入成功

**頻率**：Release 前手動測試

**自動化計畫**：
- 目前：手動測試
- 未來：研究 Maestro + Network Condition Profile（iOS）
```

---

### 3. 更新 Issue Body

**流程**：
1. 讀取當前 Issue body
2. 找到標記 `needs-verify-design` 的場景
3. 替換為詳細的測試方法
4. 移除 `needs-verify-design` 標記
5. 更新 Issue

**範例**（替換前後對比）：

**替換前**：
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

**替換後**：
```markdown
### Verification Methods

**單元測試**（Jest + MSW）：
... [詳細測試方法] ...

**E2E 測試（後端）**（Playwright）：
... [詳細測試方法] ...

**E2E 測試（Mobile）**（手動）：
... [詳細測試步驟] ...
```

**執行更新**：
```bash
# 將更新後的 Issue body 寫入臨時文件
cat > /tmp/updated-issue-body.md <<'EOF'
... 更新後的 Issue body ...
EOF

# 更新 Issue
gh issue edit #170 --body-file /tmp/updated-issue-body.md
```

---

### 4. 產出研究報告

**新增 Issue comment**，記錄研究過程和結果：

```markdown
## 驗證方法研究報告

### 研究場景
- Story 3: 網路斷線時登入
- Story 6: 併發操作測試

---

### Story 3: 網路斷線時登入

#### 問題定義
如何模擬網路斷線情況，以測試 App 的錯誤處理？

#### 調查方法

**WebSearch**：
- "Mock Service Worker network error Jest"
- "Playwright simulate network failure"
- "React Native test network offline"

**關鍵發現**：
- MSW 可以攔截 HTTP 請求並回傳錯誤
- Playwright 有內建的 route.abort() 功能
- Mobile E2E 自動化網路模擬困難，建議手動測試

#### 方案評估

| 方案 | 可行性 | 自動化 | 成本 | 可靠性 | 推薦度 |
|------|--------|--------|------|--------|--------|
| MSW | ✅ | ✅ | 🟡 | ✅ | ⭐⭐⭐⭐⭐ |
| Playwright | ✅ | ✅ | ✅ | ✅ | ⭐⭐⭐⭐⭐ |
| 手動測試 | ✅ | ❌ | ✅ | 🟡 | ⭐⭐⭐ |

#### 推薦方案
**組合策略**：MSW（單元測試）+ Playwright（E2E 後端）+ 手動測試（Mobile Release）

**理由**：
- 開發階段完全自動化
- Release 前手動驗證真實用戶體驗

#### 測試方法詳細
（已更新至 Issue body）

#### 參考資料
- [MSW 官方文檔](https://mswjs.io/)
- [Playwright Network Mocking](https://playwright.dev/docs/network)

---

### Story 6: 併發操作測試

... [同樣格式] ...

---

## 總結

所有標記 `needs-verify-design` 的場景已完成研究，Issue body 已更新詳細測試方法。

**新增工具需求**：
- Mock Service Worker (MSW) - 需安裝

**自動化覆蓋**：
- ✅ 單元測試：完全自動化
- ✅ E2E（後端）：完全自動化
- 🟡 E2E（Mobile）：部分手動

**下一步**：執行 `/impl` 開始實作
```

**執行新增 comment**：
```bash
gh issue comment #170 --body "$(cat <<'EOF'
... 研究報告內容 ...
EOF
)"
```

---

### 5. 完成並回報

```markdown
✅ 驗證方法研究完成

已研究 {X} 個複雜場景的測試方法：
- Story 3: 網路斷線時登入
- Story 6: 併發操作測試

Issue #170 已更新：
- ✅ 移除 `needs-verify-design` 標記
- ✅ 補充詳細測試方法
- ✅ 新增研究報告（Issue comment）

**新增工具需求**：
- Mock Service Worker (MSW)

**Issue 狀態**：已確認為 `status:ready`，可執行 `/impl #170`
```

---

## 停下來詢問用戶的情況

以下情況**必須停下來詢問用戶**：

1. **無法找到可行方案**：
   - 場景過於複雜，現有工具無法測試
   - 需要用戶決定是否調整需求或接受手動測試

2. **需要安裝新工具**：
   - 如果新工具成本高或有學習曲線
   - 詢問用戶是否同意安裝

3. **方案取捨**：
   - 多個方案各有優劣
   - 需要用戶根據專案狀況決定

---

## 輸出格式

### 研究報告（Issue Comment）

```markdown
## 驗證方法研究報告

### 研究場景
...

### [場景名稱]

#### 問題定義
...

#### 調查方法
...

#### 方案評估
...

#### 推薦方案
...

#### 參考資料
...

---

## 總結
...
```

### 更新 Issue Body

移除 `needs-verify-design` 標記，補充詳細測試方法。

---

## 原則

- ✅ **深入調查**：不只搜尋，要實際讀文檔
- ✅ **評估全面**：考慮可行性、成本、維護性
- ✅ **提供範例**：具體的程式碼範例
- ✅ **記錄參考資料**：方便未來查閱
- ✅ **組合策略**：單一工具可能不夠，考慮組合使用
- ❌ **不要憑空想像**：所有方案都要有來源
- ❌ **不要選擇過度複雜的方案**：優先選擇簡單可靠的工具
