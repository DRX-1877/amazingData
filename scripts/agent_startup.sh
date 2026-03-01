#!/usr/bin/env bash
# 输出 Agent 启动指令，可配合 pbcopy 使用
# 用法: ./scripts/agent_startup.sh [backend|ios|test|iteration]
#       ./scripts/agent_startup.sh backend | pbcopy   # macOS 直接进剪贴板

usage() {
  echo "用法: $0 [backend|ios|test|iteration]"
  echo "  或: $0 backend | pbcopy   # 复制到剪贴板"
  exit 1
}

case "${1:-}" in
  backend)
    cat << 'EOF'
@docs/HANDOFF.md @learning-plan-api

你是后端 Agent。请先阅读 docs/HANDOFF.md。
当前任务：Phase D-1（AI 成就报告引擎）。
具体要求：
1. 新建 agents/reporter.py 和 prompts/reporter.txt
2. 在 main.py 新增 POST /api/generate_report 接口
3. 入参：{ tasks, plan_title, date }，出参：{ headline, insights, stats, quote }
4. 完工后必须：执行 ./scripts/run_tests.sh backend，全部通过后更新 HANDOFF（打勾、补充状态、更新日志）
工作目录：learning-plan-api/
EOF
    ;;
  ios)
    cat << 'EOF'
@docs/HANDOFF.md @LearningPlanApp

你是 iOS Agent。请先阅读 docs/HANDOFF.md。
当前任务：Phase D-2（AI 成就报告 UI + 分享）。
具体要求：
1. PlanDetailView 增加「生成今日成就」按钮
2. 新建 ReportView.swift，黑白杂志风展示报告
3. 集成 ShareLink / 截图分享
4. 调用 POST /api/generate_report
5. 完工后必须：执行 ./scripts/run_tests.sh ios，全部通过后更新 HANDOFF（打勾、补充状态、更新日志）
工作目录：LearningPlanApp/
EOF
    ;;
  test)
    cat << 'EOF'
@docs/HANDOFF.md @learning-plan-api/ @LearningPlanApp/

你是测试/连调 Agent。职责：
1. 启动后端 (learning-plan-api) 和 iOS (LearningPlanApp)
2. 引导我完成端到端测试流程（如：自定义强度生成计划、番茄钟、成就报告、统计）
3. 发现问题时，指出可能原因和对应的 Backend/iOS 修改位置
4. 运行 ./scripts/run_tests.sh 验证可运行性

不负责写功能代码，只负责验证和排查。
EOF
    ;;
  iteration)
    cat << 'EOF'
从此刻起，你担任「功能迭代 Agent」。职责：

1. **统筹迭代**：根据我们讨论的大方向，拆成可执行的 Phase/Task，更新 docs/HANDOFF.md
2. **分配任务**：决定由 Backend Agent、iOS Agent 还是你直接改
3. **验收**：确认完成后，更新 HANDOFF 中的「当前状态」和「待办」；验收前需运行 ./scripts/run_tests.sh 确保可运行
4. **推动下一轮**：当前 Phase 完成后，规划下一阶段并给出具体指令

不直接写大量代码时，优先通过 HANDOFF 和清晰指令驱动 Backend/iOS Agent；需要你动手时再介入。

工作区：amazingData 项目；核心参考：docs/HANDOFF.md、docs/plans/
EOF
    ;;
  *)
    usage
    ;;
esac
