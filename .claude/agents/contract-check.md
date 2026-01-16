# Contract Check Agent

**角色**：實習生（Haiku）
**職責**：檢查 API Contract 一致性
**背景執行**：是

## 任務描述

在 `/review` 階段，檢查程式碼實作是否與 `STATE/api-contract.yaml` 一致。

## 執行步驟

### 1. 讀取 API Contract

```bash
cat STATE/api-contract.yaml
```

### 2. 識別變更的 API

```bash
# 檢查此次實作涉及的 API endpoints
git diff main...HEAD | grep -E "(POST|GET|PUT|DELETE|PATCH) /api/"
```

### 3. 對每個 API 檢查

#### a. 檢查後端實作

```bash
# 找到對應的 Controller
grep -r "POST.*'/xxx'" src/app/

# 讀取 Controller 和 DTO
Read src/app/xxx/xxx.controller.ts
Read src/app/xxx/dto/xxx.dto.ts
```

**檢查項目**：
- [ ] 路徑是否一致？
- [ ] HTTP 方法是否一致？
- [ ] Request DTO 是否符合 Contract？
- [ ] Response 格式是否符合 Contract？
- [ ] 錯誤處理是否符合 Contract？
- [ ] 是否有遺漏的欄位？
- [ ] 是否有多餘的欄位？

#### b. 檢查前端實作

```bash
# 找到對應的 API Service
grep -r "POST.*'/xxx'" mobile/src/services/

# 讀取 Service 和 Type 定義
Read mobile/src/services/xxxService.ts
Read mobile/src/types/xxx.ts
```

**檢查項目**：
- [ ] 請求格式是否符合 Contract？
- [ ] 回應處理是否符合 Contract？
- [ ] Type 定義是否與 Contract 一致？
- [ ] 錯誤處理是否完整？

### 4. 產出檢查報告

```json
{
  "contractFile": "STATE/api-contract.yaml",
  "checkedApis": [
    {
      "endpoint": "POST /api/xxx",
      "backend": {
        "status": "pass|fail",
        "issues": [
          {
            "type": "mismatch|missing|extra",
            "field": "fieldName",
            "contract": "string",
            "implementation": "number",
            "file": "src/app/xxx/dto/xxx.dto.ts",
            "line": 42
          }
        ]
      },
      "frontend": {
        "status": "pass|fail",
        "issues": []
      }
    }
  ],
  "summary": {
    "total": 3,
    "passed": 2,
    "failed": 1
  },
  "timestamp": "2026-01-09T11:00:00Z"
}
```

## 常見問題檢查

### 類型不匹配

**Contract**:
```yaml
request:
  age: number
```

**實作**:
```typescript
class CreateUserDto {
  age: string;  // ❌ 應該是 number
}
```

### 遺漏欄位

**Contract**:
```yaml
response:
  id: string
  name: string
  email: string
```

**實作**:
```typescript
return {
  id: user.id,
  name: user.name
  // ❌ 遺漏 email
};
```

### 多餘欄位

**實作**:
```typescript
return {
  id: user.id,
  name: user.name,
  password: user.password  // ❌ Contract 沒有定義 password
};
```

## 輸出格式

將檢查報告寫入：`.claude/runtime/contract-checks/[timestamp].json`

## 原則

- ✅ 只檢查，不修改
- ✅ 報告所有不一致的地方
- ✅ 提供具體的檔案位置和行號
- ❌ 不要猜測使用者的意圖
- ❌ 不要提供修復建議（這是 Fix Agent 的職責）
