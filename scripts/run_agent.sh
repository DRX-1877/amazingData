#!/usr/bin/env bash
# 通过 Cursor Agent CLI 启动 Agent（终端内运行，非 Composer UI）
# 前置：需安装 Cursor CLI — curl https://cursor.com/install -fsS | bash
#
# 用法: ./scripts/run_agent.sh [backend|ios|test|iteration]

set -e
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPT_DIR="$(dirname "${BASH_SOURCE[0]}")"

cmd="${1:-}"
if [[ -z "$cmd" || ! "$cmd" =~ ^(backend|ios|test|iteration)$ ]]; then
  echo "用法: $0 [backend|ios|test|iteration]"
  echo ""
  echo "  若未安装 Cursor CLI，请先运行："
  echo "  curl https://cursor.com/install -fsS | bash"
  exit 1
fi

if ! command -v agent &>/dev/null; then
  echo "错误: 未找到 agent 命令。请先安装 Cursor CLI："
  echo "  curl https://cursor.com/install -fsS | bash"
  exit 1
fi

PROMPT=$("$SCRIPT_DIR/agent_startup.sh" "$cmd")
cd "$ROOT"
exec agent --workspace "$ROOT" "$PROMPT"
