# Agent 协作交接文档

> **用途**：功能迭代 Agent、iOS Agent 与后端 Agent 的协作入口。先读此文档，再动手。

**HANDOFF 以 API 为准**：当 HANDOFF API 服务已部署时，任务与状态以 API 为准。功能迭代 Agent 通过 API 发布/更新任务与 Phase 状态；后端/iOS/测试 Agent 通过 `GET {API_BASE}/handoff` 或 `GET {API_BASE}/handoff/current-tasks` 获取当前待办与上下文。API 项目与说明见 `handoff-api/`，本地默认 base URL：`http://127.0.0.1:8000`。

---

## 当前待办（Next Up）

| 负责 | 任务 | 启动命令 |
|------|------|----------|
| — | Phase D、E 已完成 | 待功能迭代 Agent 分配下一轮任务 |

**前置状态**：Phase D（成就报告）、Phase E（导师验收）已完成。核心功能闭环：学习计划 → 打卡 → 番茄钟 → 今日成就报告 → AI 验收。

---

## 产品愿景：「今天学什么」

**用户原话：**
> "这个 app 可以叫今天学什么 一方面为已经知道想学什么的人规划学习路径 一方面也可以为迷茫的人 推荐可以学习的东西 主打一个学习的东西能有产出 当有人问提你今天做了什么的时候 能甩出一个报告 告诉他们 你没有虚度光影"
>
> "然后我要在这个app里面的证明我的ai agent编程能力 然后要有设计感 要能分享"

**三句话概括：**
1. 学习必须导向产出，拒绝虚假努力。
2. App 本身就是 AI Agent 编程能力的硬核名片。
3. 极具设计感的成就报告，一键分享证明自己。

**详细愿景文档：** `docs/plans/2026-02-26-ai-agent-learning-app-vision.md`

---

## Agent 分工

| Agent | 职责 | 工作区 |
|-------|------|--------|
| **功能迭代 Agent** | 统筹迭代、拆任务、分配、验收、推动下一轮 | `docs/` |
| **iOS Agent** | SwiftUI、SwiftData、前端交互与展示 | `LearningPlanApp/` |
| **后端 Agent** | FastAPI、Agent 工作流、数据分析与生成 | `learning-plan-api/` |

---

## 完工流程（必执行）

> **所有 Agent 完成任务后，必须按以下顺序执行，否则视为未完成。**

### 1. 运行测试脚本

```bash
# 一键运行（后端 pytest + iOS xcodebuild test）
./scripts/run_tests.sh
```

或分步执行：

```bash
# 后端
cd learning-plan-api && pytest test_main.py -v

# iOS（需 Xcode）
cd LearningPlanApp && xcodebuild test -scheme LearningPlanApp -destination 'platform=iOS Simulator,name=iPhone 16' -derivedDataPath build 2>&1 | xcpretty || true
```

**若测试失败**：修复后再跑，直到全部通过。

### 2. 更新 HANDOFF

- 将对应任务的 `[ ]` 改为 `[x]`
- 在「当前状态」中补充本次完成内容
- 在「更新日志」末尾新增一行

---

## 设计参考

- 产品愿景：`docs/plans/2026-02-26-ai-agent-learning-app-vision.md`
- UX 改版计划（Phase F 已完成）：`docs/plans/` 下 UX Revamp 相关文档
- 初始实现计划：`docs/plans/2025-02-26-learning-plan-app-implementation.md`
- 初始设计文档：`docs/plans/2025-02-26-learning-plan-app-design.md`
- Agent 配置：`docs/plans/2025-02-26-agent-teams-config.md`
- UI 描述文档：`docs/learning-plan-app-description-for-ui.md`

---

## 当前状态 (2026-03-01)

### iOS 已完成 (`LearningPlanApp/`)
- **数据模型**：Plan, Phase, PlanItem, Task (含 `output`、`timeSpentMinutes`、`lastCheckedDate`), ChecklistItem
- **视图**：
  - `ContentView`：路由分流（无计划→ExploreView，有计划→TabView+HomeView）
  - `ExploreView`：学习方向卡片墙 + 自由输入框（新用户首屏 + 老用户创建入口）
  - `OnboardingPromiseView`：承诺屏（动态演示动画 + 产出导向 + 对比文案 + CTA）
  - `HomeView`：学习数据仪表盘（热力图 + 统计大数 + 进度条计划列表）
  - `PlanModeView`：Guide Agent 对话（支持 `topic` 预填参数）
  - `NewPlanView`：模板选择 + 周期/强度配置
  - `PlanDetailView`：阶段→任务层级 + 打卡 + 「生成今日成就」+ 「AI 验收」
  - `PomodoroView`：番茄钟计时
  - `ReportView`：今日成就报告（黑白杂志风 + ShareSheet 分享/保存）
  - `VerifyChatView`：AI 导师验收对话（多轮直到 is_complete）
- **服务**：TemplateAPIService、PlanModeService、ReportService、VerifyService
- **设计系统**：Theme（黑白极简杂志风）、HapticManager、L10n 本地化 (en + zh-Hans)
- **已对接 API**：`GET /api/templates`、`POST /api/generate`、`POST /api/chat/guide`、`POST /api/generate_report`、`POST /api/chat/verify`

### 后端已完成 (`learning-plan-api/`)
- **框架**：FastAPI + CORS
- **API**：`GET /api/templates`、`POST /api/generate`、`POST /api/chat/guide`、`POST /api/generate_report`、`POST /api/chat/verify`、`GET /health`
- **模板引擎**：`TemplateBase` 抽象类 + `quant`、`ai_agent` 两套内置模板
- **AI 动态生成（Multi-Agent 工作流）**：
  - `agents/planner.py`：读取用户自然语言 → 输出计划骨架 JSON
  - `agents/writer.py`：接收骨架 → 填充具体 Task
  - `agents/reviewer.py`：审核并修正最终 JSON
  - `agents/guide.py`：互动式多轮引导问答，收集用户学习信息
  - `agents/reporter.py`：今日成就报告 Agent，提炼 Insight、生成 headline/quote
  - `agents/interviewer.py`：导师验收 Agent，针对性提问、多轮对话 until is_complete
- **模型选择**：支持 `model_choice` 参数，可选 `deepseek`（默认）/ `doubao` / `zhipu`
- **Phase A**：`GenerateRequest` 已支持 `hours_per_day`、`hours_per_week`；`intensity=custom` 时模板忽略 hours，由 iOS 存储
- **数据模型**：`schemas/plan.py` (Pydantic)，与 iOS SwiftData 结构对齐
- **部署**：已上线，GitHub Actions 自动部署到腾讯云服务器
  - **线上地址**：`http://42.193.176.27:8000`
  - **仓库**：`git@github.com:DRX-1877/learning-plan-api.git`
  - **已配置 Secrets**：`DEEPSEEK_API_KEY`、`DOUBAO_API_KEY`、`DOUBAO_MODEL_ENDPOINT`、`SERVER_*`

### 已决定放弃
- ~~极客控制台 / 双面板透明工作流~~ — 用户认为纯炫技无实际价值

---

## Phase F：UX 改版（已完成）

> **目标**：重构 UX 流程，新用户走"卡片墙→承诺屏→Guide Agent"，老用户首屏为设计感极强的学习仪表盘。

| 任务 | 内容 | 状态 |
|------|------|------|
| F-1 | `ExploreView.swift` 卡片墙（方向卡片 + 自由输入） | 已完成 |
| F-2 | `OnboardingPromiseView.swift` 承诺屏（动画 + 对比 + CTA） | 已完成 |
| F-3 | `HomeView.swift` 改版为数据仪表盘（热力图 + 统计 + 进度条） | 已完成 |
| F-4 | `ContentView.swift` 路由分流（无计划→ExploreView，有计划→TabView） | 已完成 |
| F-5 | `PlanModeView.swift` 支持 `topic` 预填参数 | 已完成 |

**UX 流程：**
- 新用户（无计划）：ExploreView（卡片墙）→ 点击卡片/输入 → OnboardingPromiseView（承诺屏）→ PlanModeView（Guide Agent 对话，topic 预填）→ 生成计划
- 老用户（有计划）：HomeView（仪表盘）→ 右上角 + → ExploreView（卡片墙）→ 同上

---

## 新功能迭代计划

以下是基于产品愿景，需要新增的两大核心功能模块：

### Phase D：AI 成就报告引擎（分享为王）

> **目标**：用户打卡学习后，AI Agent 自动提炼产出精华，生成一张极具设计感的「今日成就卡片」，供一键保存/分享。

#### D-1：后端 — 报告生成 API + Agent
- [x] `learning-plan-api/agents/reporter.py`：新建 Reporter Agent，接收用户今日完成的 Task 列表（含 content、output、timeSpentMinutes），提炼核心 Insight、总结学习成果
- [x] `learning-plan-api/prompts/reporter.txt`：Reporter 的 System Prompt
- [x] `learning-plan-api/main.py`：新增 `POST /api/generate_report` 接口
  - 入参：`{ tasks: [{content, output, time_spent}], plan_title, date }`
  - 出参：`{ headline, insights: [str], stats: {total_time, tasks_done, ...}, quote }`
- [x] MVP 阶段返回结构化 JSON，由 iOS 原生渲染

#### D-2：iOS — 成就报告 UI + 分享
- [x] `PlanDetailView` 增加「生成今日成就」按钮（仅当有今日完成的 Task 时显示）
- [x] 新建 `ReportView.swift`：展示 AI 返回的报告内容，延续黑白杂志风
  - 大标题 headline
  - 数据统计区（完成任务数、总用时、完成率）
  - AI 提炼的核心 Insight 列表
  - 底部金句/鼓励语
- [x] 集成 ShareSheet（截图分享），支持保存到相册 / 分享到社交平台
- [x] 调用 `POST /api/generate_report`，处理加载态和错误态

### Phase E：AI 导师问答验收（交互为王）

> **目标**：学完后不只是打勾，而是让 AI Agent 扮演"导师/面试官"角色，对用户进行灵魂拷问。用户的回答过程本身就是高质量产出。

#### E-1：后端 — 导师问答 API + Agent
- [x] `learning-plan-api/agents/interviewer.py`：新建 Interviewer Agent，根据 Task 内容生成针对性的验收问题
- [x] `learning-plan-api/prompts/interviewer.txt`：Interviewer 的 System Prompt（定义提问风格：严厉但幽默的面试官）
- [x] `learning-plan-api/main.py`：新增 `POST /api/chat/verify` 接口
  - 入参：`{ task_content, task_output, history: [{role, content}] }`
  - 出参：`{ reply, is_complete, score?, summary? }`
  - 支持多轮对话：前端每次把历史 messages 传回
  - 当 Agent 认为验收完成时，返回 `is_complete: true` + 评价摘要

#### E-2：iOS — 导师问答 UI
- [x] `PlanDetailView` 的任务行增加「AI 验收」按钮（完成打卡后出现）
- [x] 新建 `VerifyChatView.swift`：类 Chat 的对话界面（Sheet 弹出）
  - 显示 Agent 的提问
  - 用户输入回答
  - 多轮交互，直到 `is_complete: true`
  - 完成后将 Agent 的评价摘要回填至 Task 的 `output` 字段
- [x] 调用 `POST /api/chat/verify`，处理加载态和错误态

---

## 迭代优先级建议

| 优先级 | Phase | 理由 |
|--------|-------|------|
| 1 | **D (报告引擎)** | 直接击中"甩出报告证明没虚度光阴"的核心痛点，分享属性强，见效快 |
| 2 | **E (导师问答)** | 交互体验升级，硬核证明 Agent 编程能力，但依赖 D 的产出数据 |

---

## 启动命令

### 方式一：命令行直接启动（推荐）

需先安装 Cursor CLI：`curl https://cursor.com/install -fsS | bash`

```bash
# 后端 Agent（在终端内运行，交互式）
./scripts/run_agent.sh backend

# iOS Agent
./scripts/run_agent.sh ios

# 测试/连调 Agent
./scripts/run_agent.sh test

# 功能迭代 Agent
./scripts/run_agent.sh iteration
```

### 方式二：复制到 Composer（编辑器内）

在项目根目录执行，将输出粘贴到 Composer 输入框：

```bash
# 输出指令
./scripts/agent_startup.sh backend

# macOS 一键复制到剪贴板
./scripts/agent_startup.sh backend | pbcopy
```

---

## 后端 Agent 启动指令

```text
@docs/HANDOFF.md @learning-plan-api

你是后端 Agent。请先阅读 docs/HANDOFF.md。
当前 Phase D、E 已完成。根据「当前待办」或功能迭代 Agent 分配执行新任务。
完工后必须：执行 ./scripts/run_tests.sh backend，全部通过后更新 HANDOFF（打勾、补充状态、更新日志）
工作目录：learning-plan-api/
```

---

## iOS Agent 启动指令

```text
@docs/HANDOFF.md @LearningPlanApp

你是 iOS Agent。请先阅读 docs/HANDOFF.md。
当前 Phase D、E 已完成。根据「当前待办」或功能迭代 Agent 分配执行新任务。
完工后必须：执行 ./scripts/run_tests.sh ios，全部通过后更新 HANDOFF（打勾、补充状态、更新日志）
工作目录：LearningPlanApp/
```

---

## 更新日志

| 日期 | 更新 |
|------|------|
| 2026-03-01 | Phase D、E 全部完成：成就报告（ReportView + ShareSheet）、导师验收（VerifyChatView + POST /api/chat/verify）；当前待办置空，待下一轮迭代 |
| 2026-02-27 | 新增「完工流程」：Agent 必须跑 ./scripts/run_tests.sh 通过后再更新 HANDOFF；Backend/iOS 启动指令已加入此要求 |
| 2025-02-26 | 初始创建，Phase A/B/C 待办 |
| 2026-02-26 | 产品愿景升级为「今天学什么」；新增 Phase D（报告引擎）、Phase E（导师问答）；放弃极客控制台方案；更新 Agent 启动指令 |
| 2026-02-27 | 后端已部署上线（http://42.193.176.27:8000）；Phase A 完成（custom intensity + hours 支持）；`/api/chat/guide` 联调验证通过（豆包）；CI/CD pipeline 搭建完成 |
| 2026-02-26 | Phase F（UX 改版）完成：新增 ExploreView（卡片墙）、OnboardingPromiseView（承诺屏）；HomeView 改为仪表盘（热力图+统计）；ContentView 路由分流；PlanModeView 支持 topic 预填 |
