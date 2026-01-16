# Runtime 報告命名規範

## 為什麼需要命名規範？

runtime/ 目錄的報告是**工作成果的一部分**，會提交到 Git 並長期保存。良好的命名規範讓我們能夠：

1. **快速定位**：透過 Issue 號碼找到相關報告
2. **理解內容**：從檔名就知道報告類型和狀態
3. **按順序查看**：同一個 Issue 的多個報告能按時間排序
4. **避免衝突**：清晰的命名避免覆蓋重要報告

---

## 命名格式

### 標準格式

```
{issue_number}-{report_type}-{sequence_or_status}.{ext}
```

**說明**：
- `{issue_number}`：GitHub Issue 號碼（例如：`165`、`170`）
- `{report_type}`：報告類型（見下方清單）
- `{sequence_or_status}`：序號或狀態（見下方說明）
- `{ext}`：副檔名（`.md`、`.json`、`.txt`）

### 範例

```
165-contract-check-pass.md
165-documentation-check-2026-01-11.md
170-error-report-2026-01-12T09-30-00.json
170-fix-attempt-1.json
170-fix-attempt-2.json
170-cto-diagnosis.md
170-code-review-pass.md
170-e2e-test-success.md
```

---

## 報告類型（report_type）

### 1. Error Collector (`error-report`)

**目錄**：`.claude/runtime/error-reports/`

**命名**：`{issue_number}-error-report-{timestamp}.json`

**範例**：
```
170-error-report-2026-01-12T09-30-00.json
```

**說明**：
- 使用 ISO 8601 時間戳（冒號改為橫線避免檔名問題）
- 同一個 Issue 可能有多次錯誤，用時間戳區分

---

### 2. Fix Agent (`fix-attempt`)

**目錄**：`.claude/runtime/fix-attempts/`

**命名**：`{issue_number}-fix-attempt-{attempt_number}.json`

**範例**：
```
170-fix-attempt-1.json
170-fix-attempt-2.json
```

**說明**：
- `attempt_number`：嘗試次數（1 或 2）
- Fix Agent 最多嘗試 2 次

---

### 3. CTO Agent (`cto-diagnosis`)

**目錄**：`.claude/runtime/diagnostics/`

**命名**：`{issue_number}-cto-diagnosis-{timestamp}.md`

**範例**：
```
170-cto-diagnosis-2026-01-12T10-00-00.md
```

**說明**：
- 如果同一個 Issue 需要多次 CTO 介入，用時間戳區分
- 通常一個 Issue 只會有一個 CTO 診斷報告

---

### 4. Code Review (`code-review`)

**目錄**：`.claude/runtime/review-reports/`

**命名**：`{issue_number}-code-review-{status}.md`

**範例**：
```
170-code-review-pass.md
170-code-review-fail.md
170-code-review-revised.md
```

**說明**：
- `status`：
  - `pass` - 審查通過
  - `fail` - 審查失敗（有問題需修復）
  - `revised` - 修復後重新審查

---

### 5. Contract Check (`contract-check`)

**目錄**：`.claude/runtime/contract-checks/`

**命名**：`{issue_number}-contract-check-{status}.md`

**範例**：
```
165-contract-check-pass.md
170-contract-check-fail.md
```

**說明**：
- `status`：
  - `pass` - 檢查通過
  - `fail` - 發現不一致

---

### 6. Documentation Check (`doc-check`)

**目錄**：`.claude/runtime/documentation-checks/`

**命名**：`{issue_number}-doc-check-{status}.{ext}`

**範例**：
```
165-doc-check-pass.json
170-doc-check-fail.json
170-doc-check-summary.txt
```

**說明**：
- JSON 格式：結構化報告
- TXT 格式：摘要或快速檢視
- Markdown 格式：詳細報告

---

### 7. E2E Test (`e2e-test`)

**目錄**：`.claude/runtime/e2e-reports/`

**命名**：`{issue_number}-e2e-test-{status}.md`

**範例**：
```
170-e2e-test-success.md
170-e2e-test-fail.md
170-e2e-test-flaky.md
```

**說明**：
- `status`：
  - `success` - 所有測試通過
  - `fail` - 測試失敗
  - `flaky` - 間歇性失敗
  - `env-error` - 環境問題

---

## 時間戳格式

當需要時間戳時，使用以下格式：

```
YYYY-MM-DDTHH-MM-SS
```

**範例**：`2026-01-12T09-30-00`

**說明**：
- 基於 ISO 8601，但將冒號改為橫線（避免檔名問題）
- 精確到秒
- 使用 UTC 或本地時間（在報告內容中註明時區）

---

## 特殊情況

### 多次執行同類型檢查

如果同一個 Issue 需要多次執行同類型檢查（例如修復後重新檢查），使用時間戳或序號：

```
170-contract-check-pass-v1.md
170-contract-check-pass-v2.md
```

或

```
170-contract-check-2026-01-12.md
170-contract-check-2026-01-13.md
```

### 整合報告

如果是整合多個檢查結果的報告：

```
170-review-integrated.md
170-ship-final-report.md
```

---

## 檔案類型選擇

| 格式 | 用途 | 優點 |
|------|------|------|
| `.json` | 結構化數據、程式解析 | 易於解析、標準格式 |
| `.md` | 詳細報告、人類閱讀 | 可讀性高、支援格式化 |
| `.txt` | 簡短摘要、日誌 | 簡單直接 |

**建議**：
- Error Collector、Fix Agent：使用 `.json`（結構化數據）
- CTO Diagnosis、Code Review、E2E Test：使用 `.md`（詳細報告）
- 快速摘要：使用 `.txt`

---

## 查找報告的方式

### 按 Issue 查找

```bash
# 查找 Issue #170 的所有報告
find .claude/runtime -name "170-*"

# 查找 Issue #170 的所有 JSON 報告
find .claude/runtime -name "170-*.json"
```

### 按類型查找

```bash
# 查找所有 Contract Check 報告
find .claude/runtime/contract-checks -name "*-contract-check-*"

# 查找所有失敗的報告
find .claude/runtime -name "*-fail.*"
```

### 按時間查找

```bash
# 查找 2026-01-12 的所有報告
find .claude/runtime -name "*2026-01-12*"

# 查看最近修改的報告
find .claude/runtime -type f -mtime -1
```

---

## 遷移現有文件

對於現有的不符合規範的文件，應該：

1. **重新命名**：按照新規範重新命名
2. **保留原始**：如果不確定對應的 Issue，保留原檔名並添加 `legacy-` 前綴
3. **記錄映射**：創建一個映射文件記錄舊檔名到新檔名的對應

**範例**：

```bash
# 重新命名
mv contract-check-report-165.md 165-contract-check-pass.md

# 保留但標記為舊版
mv review-final-report.md legacy-review-final-report.md
```

---

## 更新 Skills 和 Agent 指引

所有產生報告的地方都應該使用新的命名規範：

### Error Collector

```bash
Write .claude/runtime/error-reports/${ISSUE_NUMBER}-error-report-${TIMESTAMP}.json
```

### Fix Agent

```bash
Write .claude/runtime/fix-attempts/${ISSUE_NUMBER}-fix-attempt-${ATTEMPT_NUMBER}.json
```

### CTO Agent

```bash
Write .claude/runtime/diagnostics/${ISSUE_NUMBER}-cto-diagnosis-${TIMESTAMP}.md
```

### Contract Check

```bash
Write .claude/runtime/contract-checks/${ISSUE_NUMBER}-contract-check-${STATUS}.md
```

### Documentation Check

```bash
Write .claude/runtime/documentation-checks/${ISSUE_NUMBER}-doc-check-${STATUS}.json
```

### E2E Test Runner

```bash
Write .claude/runtime/e2e-reports/${ISSUE_NUMBER}-e2e-test-${STATUS}.md
```

---

## 維護規則

1. **新報告必須遵循規範**：所有新產生的報告都必須使用標準命名
2. **舊報告逐步遷移**：遇到舊報告時，視情況重新命名或標記
3. **文檔同步更新**：更新 Skills 和 Agent 指引中的檔名範例
4. **定期審查**：定期檢查 runtime/ 目錄，確保命名一致性

---

## 參考範例

### 完整的 Issue #170 報告集

```
.claude/runtime/
├── error-reports/
│   └── 170-error-report-2026-01-12T09-30-00.json
├── fix-attempts/
│   ├── 170-fix-attempt-1.json
│   └── 170-fix-attempt-2.json
├── diagnostics/
│   └── 170-cto-diagnosis-2026-01-12T10-00-00.md
├── review-reports/
│   └── 170-code-review-pass.md
├── contract-checks/
│   └── 170-contract-check-pass.md
├── documentation-checks/
│   └── 170-doc-check-pass.json
└── e2e-reports/
    └── 170-e2e-test-success.md
```

透過這個命名，我們可以：
- 快速找到 Issue #170 的所有報告
- 看出 Agent 協作流程（錯誤 → 修復嘗試 → CTO 診斷）
- 了解最終狀態（所有檢查都通過）
