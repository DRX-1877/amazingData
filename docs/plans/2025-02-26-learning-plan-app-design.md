# 学习计划应用 · 设计文档

**日期**：2025-02-26  
**平台**：iOS（原生 Swift + SwiftUI）  
**状态**：设计已确认

---

## 1. 产品定位

将「主题 → 阶段 → 周/日任务 → 验收清单」的学习计划生成思路做成 iOS 应用，支持模板快速生成与 AI 自然语言生成，并支持保存、打卡、统计。

---

## 2. 核心功能

| 功能 | 说明 |
|------|------|
| **模板生成** | 内置「量化」「AI Agent」等模板，选模板、填周期/强度，一键生成 |
| **AI 生成** | 用户输入自然语言（如「学量化全职 6 个月」），调用 LLM API 生成计划 |
| **保存与浏览** | 计划持久化到本地，可列表浏览、进入详情 |
| **任务打卡** | 任务/验收项可勾选完成 |
| **统计** | 完成率、连续打卡天数（streak） |

---

## 3. 技术选型

- **平台**：iOS（Swift + SwiftUI）
- **持久化**：SwiftData
- **网络**：URLSession
- **AI 生成**：后端 Python 服务（AutoGen/CrewAI 多 Agent），iOS 调用后端 API
- **安全**：Keychain（API Key、后端 URL）

---

## 4. 应用架构

```
┌─────────────────────────────────────────────────────────────────┐
│  Tab 1: 首页                                                      │
│  - 计划列表（最近/全部）                                           │
│  - 统计卡片（完成率、当前 streak）                                  │
│  - 新建入口                                                       │
├─────────────────────────────────────────────────────────────────┤
│  Tab 2: 计划详情（导航进入）                                        │
│  - 阶段 → 周/日 → 任务列表                                         │
│  - 任务/验收项可勾选                                               │
├─────────────────────────────────────────────────────────────────┤
│  Tab 3: 新建                                                      │
│  - 模板选择（量化 / AI Agent）+ 参数（周期、强度）                  │
│  - AI 输入框：自然语言描述                                         │
├─────────────────────────────────────────────────────────────────┤
│  Tab 4: 设置                                                      │
│  - API Key 配置（用完后引导）                                      │
│  - 试用额度展示（剩余次数）                                         │
│  - 主题（极简黑白）                                                │
└─────────────────────────────────────────────────────────────────┘
```

---

## 5. 数据模型

```
Plan
├── id: UUID
├── title: String
├── createdAt: Date
├── totalWeeks: Int
├── intensity:全职 | 业余
├── phases: [Phase]
├── checklist: [ChecklistItem]
└── (computed) completionStats

Phase
├── id: UUID
├── name: String
├── weeks: String?  // "1-3月" or "Week 1-2"
└── items: [PlanItem]

PlanItem
├── id: UUID
├── type: week | day | taskBlock
├── title: String
├── tasks: [Task]
└── stream: A | B | C? (optional)

Task
├── id: UUID
├── content: String
├── output: String?
├── stream: String?
├── slot: String?
└── isCompleted: Bool

ChecklistItem
├── id: UUID
├── content: String
├── duePhase: String?
└── isCompleted: Bool
```

---

## 6. 生成逻辑

### 模板生成
- 模板定义为 JSON 或 Swift 内嵌结构
- 参数：周期（月）、强度、是否并行
- 填充参数后生成 Plan 实例

### AI 生成（Agent Teams 架构）

采用 **后端 Python 服务**，多 Agent 协作生成计划：

```
iOS 用户输入
      │
      ▼
┌─────────────────────────────────────────────────────────────┐
│  后端 API (FastAPI)                                          │
│  POST /api/generate  { "user_input": "...", "api_key": "?" }  │
└─────────────────────────────────────────────────────────────┘
      │
      ▼
┌──────────────┐    ┌──────────────┐    ┌──────────────┐
│  Planner     │───▶│  Writer      │───▶│  Reviewer    │
│  阶段划分    │    │  周/日任务   │    │  校验补全    │
└──────────────┘    └──────────────┘    └──────────────┘
      │
      ▼
  JSON Plan 结构
      │
      ▼
 iOS 解析 → SwiftData 保存
```

| Agent | 职责 | 输出 |
|-------|------|------|
| **Planner** | 解析用户输入，输出阶段划分、周期、依赖 | JSON schema: phases, weeks, parallel |
| **Writer** | 按 Planner 结构填充具体任务、流、产出 | 完整 tasks, checklist |
| **Reviewer** | 校验完整性、格式、逻辑，必要时修正 | 最终 JSON Plan |

**技术**：Python + AutoGen（或 CrewAI）+ OpenAI API  
**部署**：用户本地运行或自部署到 VPS；可选提供默认演示后端（试用 15 次）

---

## 7. 试用额度与配置

| 模式 | 说明 |
|------|------|
| **默认后端（可选）** | 应用内置默认 API URL，指向演示服务；每设备 15 次试用（后端按 device_id 计数） |
| **自建后端** | 用户在设置中配置「后端 URL」，运行自己的 Python 服务（需在 env 中配置 OPENAI_API_KEY）；不占用试用 |
| **带 Key 请求** | 用户配置 API Key 后，请求时通过 Header 传给后端使用；适用于默认后端试用用尽后 |

**设置页**：后端 URL、API Key、试用剩余次数

---

## 8. 统计规则

- **完成率**：`已勾选任务数 / 总任务数`，按计划计算
- **Streak**：连续 N 天至少勾选 1 个任务（按任务 lastCheckedDate 聚合到日）

---

## 9. 导出

- 导出为 Markdown（与现有 learning-plan 格式一致）
- 通过 Share Sheet 分享到其他 App

---

## 10. 设计风格

- 极简黑白风（参考 learning-plan.html）
- 系统字体（SF Pro）或 Noto Sans SC
- 白底、黑字、灰阶层次

---

## 11. 项目结构建议

### iOS 项目

```
LearningPlanApp/
├── LearningPlanApp.xcodeproj
├── LearningPlanApp/
│   ├── App/
│   ├── Models/
│   ├── Views/
│   ├── Services/
│   │   ├── TemplateService.swift
│   │   ├── AIGenerationService.swift   // 调用后端 API
│   │   ├── UsageService.swift
│   │   └── KeychainService.swift
│   └── Templates/
└── LearningPlanAppTests/
```

### 后端项目（Python）

```
learning-plan-api/
├── pyproject.toml / requirements.txt
├── main.py                 # FastAPI 入口
├── agents/
│   ├── planner.py         # Planner Agent
│   ├── writer.py          # Writer Agent
│   └── reviewer.py         # Reviewer Agent
├── schemas/
│   └── plan.py             # Pydantic 模型
└── prompts/
    ├── planner.txt
    ├── writer.txt
    └── reviewer.txt
```

---

## 12. 依赖

- **iOS**：无第三方 Swift 依赖；系统框架 SwiftUI, SwiftData, Foundation, Security
- **后端**：FastAPI, AutoGen（或 CrewAI）, OpenAI Python SDK

---

## 13. 开发流程：Subagent-Driven Development

执行实现计划时，采用 **Subagent-Driven Development**：

- 每个 Task 由 Implementer subagent 完成
- 完成后依次进行 Spec Reviewer、Code Reviewer
- 通过后再进入下一 Task
- 不并行执行 Implementer（避免冲突）

详见 `superpowers:subagent-driven-development` skill。

---

*设计确认完成。详见实现计划文档。*
