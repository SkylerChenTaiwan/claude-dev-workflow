#!/bin/bash
# PostToolUse Hook - 自動更新 Snapshot
#
# 觸發時機：Write 或 Edit 工具執行後
# 用途：當新增或修改模組文件時，自動更新 .snapshots/index.json

file_path="$1"

# 檢查是否為結構性變更（新增 Controller/Service/Repository/Component）
if [[ "$file_path" =~ (controller|service|repository|component).*\.(ts|tsx)$ ]]; then
  # 在背景更新 snapshot（不阻塞）
  (npm run update-snapshots 2>&1 | tee ~/.claude/snapshot-update.log) &

  echo "📸 Snapshot 更新已在背景執行（查看日誌：~/.claude/snapshot-update.log）"
fi

# 不阻塞流程
exit 0
