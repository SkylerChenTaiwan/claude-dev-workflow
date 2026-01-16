#!/bin/bash
# PostToolUse Hook - 自動格式化
#
# 觸發時機：Edit 或 Write 工具執行後
# 用途：自動格式化 TypeScript/JavaScript 文件

file_path="$1"

# 檢查文件是否存在
if [ ! -f "$file_path" ]; then
  exit 0
fi

# 只格式化 TypeScript/JavaScript 文件
if [[ "$file_path" =~ \.(ts|tsx|js|jsx)$ ]]; then
  # 執行 Prettier 格式化
  npx prettier --write "$file_path" 2>/dev/null || true

  # 執行 ESLint 自動修復
  npx eslint --fix "$file_path" 2>/dev/null || true
fi

# 不阻塞流程
exit 0
