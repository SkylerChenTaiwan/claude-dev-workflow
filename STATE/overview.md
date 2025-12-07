# 系統總覽

> 最後更新：YYYY-MM-DD

## 專案簡介

<!-- 簡短描述專案目的和核心功能 -->

**專案名稱**：[Your Project Name]
**專案描述**：[Brief description of what this project does]

## 技術棧

| 層級 | 技術 |
|------|------|
| 前端 | <!-- e.g., React, Next.js, Vue --> |
| 後端 | <!-- e.g., Node.js, NestJS, Express --> |
| 資料庫 | <!-- e.g., PostgreSQL, MongoDB --> |
| ORM | <!-- e.g., Prisma, TypeORM --> |
| 測試 | <!-- e.g., Jest, Playwright --> |

## 專案結構

```
project-root/
├── src/
│   ├── app/           # Application layer
│   ├── domain/        # Domain layer (business logic)
│   └── infra/         # Infrastructure layer
├── e2e/               # E2E tests
├── STATE/             # Project state documentation
└── .snapshots/        # Code structure snapshots
```

## 架構說明

<!-- 描述專案採用的架構模式 -->

### 分層架構

| 層級 | 職責 | 範例 |
|------|------|------|
| UI | 使用者介面 | Pages, Components |
| Application | 協調業務邏輯 | Services, Controllers |
| Domain | 業務規則 | Policies, Calculators |
| Infrastructure | 外部依賴 | Repositories, API Clients |

## 核心模組

<!-- 列出專案的核心模組和其職責 -->

| 模組 | 職責 | 位置 |
|------|------|------|
| <!-- ModuleName --> | <!-- Description --> | <!-- Path --> |

## 開發指引

### 環境設置

```bash
# 安裝依賴
npm install

# 啟動開發伺服器
npm run dev

# 執行測試
npm test
```

### 開發流程

1. 閱讀 `CLAUDE.md` 了解開發規範
2. 使用 `/plan` 開始規劃任務
3. 使用 `/impl` 實作功能
4. 使用 `/check` 驗證實作
5. 使用 `/close` 完成 merge

## 待辦事項

<!-- 列出專案層級的待辦事項 -->

- [ ] <!-- Todo item 1 -->
- [ ] <!-- Todo item 2 -->
