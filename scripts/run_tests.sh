#!/usr/bin/env bash
# Learning Plan App 统一测试入口
# 用法: ./scripts/run_tests.sh [backend|ios|all]
# 默认: all

set -e
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

MODE="${1:-all}"

run_backend_tests() {
  echo ">>> 后端测试 (learning-plan-api)"
  cd "$ROOT/learning-plan-api"
  pip install -q pytest httpx 2>/dev/null || true
  pytest test_main.py -v
  cd "$ROOT"
}

run_ios_tests() {
  echo ">>> iOS 测试 (LearningPlanApp)"
  cd "$ROOT/LearningPlanApp"
  xcodebuild test \
    -scheme LearningPlanApp \
    -destination 'platform=iOS Simulator,name=iPhone 16' \
    -derivedDataPath build \
    -quiet \
    2>&1 | (command -v xcpretty >/dev/null 2>&1 && xcpretty || cat)
  cd "$ROOT"
}

case "$MODE" in
  backend) run_backend_tests ;;
  ios)    run_ios_tests ;;
  all)
    run_backend_tests
    run_ios_tests
    ;;
  *)
    echo "用法: $0 [backend|ios|all]"
    exit 1
    ;;
esac

echo ""
echo ">>> 全部测试通过"
