# HANDOFF API 技术方案

> 将 HANDOFF 从单文件改为「API + 数据库 + 网页看板」。Python 技术栈，部署在自有服务器。不再依赖 handoff.json；可视化由网页从 API 拉取数据。

---

## 1. 架构概览

```mermaid
flowchart TB
    subgraph clients [调用方]
        IterAgent["功能迭代 Agent"]
        BackendAgent["后端 Agent"]
        iOSAgent["iOS Agent"]
        TestAgent["测试 Agent"]
        CI["GitHub Actions"]
        Human["人 · 网页看板"]
    end

    subgraph server [自有服务器]
        API["HANDOFF API\nPython FastAPI"]
        DB[(Postgres 或 SQLite)]
    end

    IterAgent -->|"创建/更新任务"| API
    BackendAgent -->|"读任务、更新状态"| API
    iOSAgent --> API
    TestAgent --> API
    CI -->|"PR/Merge 触发"| API
    Human -->|"查看"| API

    API --> DB
```

- **唯一真相源**：数据库，通过 API 读写。
- **不再需要**：repo 内的 handoff.json；HANDOFF.md 可保留为「由 API 导出」的只读快照（可选）。
- **可视化**：网页看板直接调 API 展示，无需单独存一份文件。

---

## 2. 技术栈（Python）

| 层级 | 选型 | 说明 |
|------|------|------|
| API | FastAPI | 与现有 learning-plan-api 一致，易统一风格 |
| ORM / 数据层 | SQLAlchemy 2.0 + Pydantic | 结构化模型，便于做「按部分增删改查」 |
| 数据库 | Postgres（推荐）或 SQLite | 有服务器用 Postgres；本地/轻量可用 SQLite |
| 前端看板 | 静态 HTML+JS 或 FastAPI 挂模板 | 只读看板，调用同一 API |
| 部署 | 同机或 Docker | 与 learning-plan-api 同服或同栈均可 |

---

## 3. 数据模型（结构化拆分）

与当前 HANDOFF 内容对应，拆成可独立增删改的模块：

| 模块 | 说明 | API 用途 |
|------|------|----------|
| **meta** | 产品愿景、三句话、Agent 分工表 | 读/改（功能迭代 Agent） |
| **current_tasks** | 当前待办表（负责、任务、启动命令） | 读/列表/增删改 |
| **phases** | Phase 定义（如 D-1, D-2, E-1, E-2） | 读/列表/增/改 |
| **phase_tasks** | 某 Phase 下的具体 checklist（如「新建 reporter.py」） | 按 phase 查/增删改 |
| **task_status** | 每个 Phase 的状态、PR 链接、备注 | 读/改（含提交驱动更新） |
| **completion_log** | 更新日志（日期 + 说明） | 读/追加 |
| **launch_instructions** | 各 Agent 启动指令（后端/iOS/测试） | 读/改 |
| **sections** | 其他固定区块（完工流程、设计参考等） | 读/改 |

建议用「Phase」作为任务粒度，一条记录对应一个 Phase（如 D-1），包含：id、title、status、pr_url、note、assignee、created_at、updated_at 等。

---

## 4. API 设计（核心端点）

### 4.1 读（给 Agent / 看板用）

- `GET /api/handoff`  
  返回完整 HANDOFF 等价内容（JSON），便于 Agent 一次拉取。
- `GET /api/handoff/current-tasks`  
  当前待办列表。
- `GET /api/handoff/phases`  
  所有 Phase 及状态、PR、备注。
- `GET /api/handoff/export?format=markdown`  
  可选：导出为 Markdown，用于生成 HANDOFF.md 或备份。

### 4.2 写（功能迭代 Agent / 工具）

- `POST /api/handoff/phases`  
  新增 Phase（任务发布）。
- `PATCH /api/handoff/phases/{id}`  
  更新 Phase 描述、拆解、负责人等（不包含状态）。
- `POST /api/handoff/phase-tasks`  
  为某 Phase 增加子项（如 checklist 一行）。
- `PATCH /api/handoff/launch-instructions`  
  更新某类 Agent 的启动指令。

### 4.3 状态（提交驱动 + 测试 Agent）

- `PATCH /api/handoff/phases/{id}/status`  
  更新状态：`待办 | 进行中 | 待审核 | 需修改 | 已完成`；可带 `pr_url`、`note`。
- `POST /api/handoff/webhooks/github`  
  GitHub Webhook：根据 event（pull_request opened/closed、merge）解析 `[Phase X-Y]`，自动调 `PATCH .../status`（PR 打开 → 待审核，合并 → 已完成）。

### 4.4 日志

- `GET /api/handoff/completion-log`  
  分页查更新日志。
- `POST /api/handoff/completion-log`  
  追加一条（测试 Agent 合并后或功能迭代 Agent 收尾时调用）。

---

## 5. 提交驱动：谁调 API

- **PR 创建/更新**：GitHub Actions 或 Webhook 收到事件 → 解析 commit/PR title 中的 `[Phase D-1]` 等 → 调用 `PATCH /api/handoff/phases/{id}/status`，status=待审核，并写入 pr_url。
- **PR 合并**：同上，解析 merge 事件 → 同一接口，status=已完成；可选再调 `POST /api/handoff/completion-log` 记一条。
- **PR 关闭未合并**：status=需修改 或保持 待审核，依你约定。

不需要 handoff.json：状态只存在数据库，由 API 更新。

---

## 6. Agent 如何使用

- **功能迭代 Agent**：通过「HANDOFF 工具」调用 API：创建/更新 Phase、更新当前待办、更新启动指令、追加 completion-log。不再改 HANDOFF.md 文件。
- **后端 / iOS / 测试 Agent**：  
  - 读：`GET /api/handoff` 或 `GET /api/handoff/current-tasks` 作为启动上下文（可做成统一「读 HANDOFF」工具）。  
  - 写：仅测试 Agent 在合并后可选调 status + completion-log。

Agent 不必再读 HANDOFF.md 作为唯一 source；以 API 为 source。若需兼容「只读文件」的流程，可定时或按需用 `GET /api/handoff/export?format=markdown` 生成 HANDOFF.md 并提交到 repo。

---

## 7. 网页看板

- 前端：单页即可，调用上述 GET 接口（/handoff、/phases、/current-tasks、/completion-log）。
- 展示：当前待办、Phase 列表（状态、PR 链接、备注）、更新日志；可加简单筛选（按状态、负责）。
- 部署：与 API 同域或 CORS 放行；静态页可放你服务器或 GitHub Pages，只读 API。

不做可视化时也不需要 handoff.json；有 API 即可。

---

## 8. 与 HANDOFF.md 的同步

- **方案 A（推荐）**：HANDOFF.md 不再作为真相源。Agent 与 CI 只以 API 为准；repo 中可删除或仅保留「说明：请使用 HANDOFF API」。
- **方案 B（兼容）**：定时任务或 CI 调用 `GET /api/handoff/export?format=markdown`，将返回内容写回 `docs/HANDOFF.md` 并 commit，保证「看文件」的人与 API 一致。  
两种都不再需要 handoff.json；若选 B，HANDOFF.md 只是 API 的导出视图。

---

## 9. 实施顺序建议

1. 建库 + FastAPI 项目，实现数据模型与上述 API（先读后写，再 status + webhook）。
2. 实现 GitHub Webhook 或 Actions 调 API，完成「PR → 待审核、Merge → 已完成」。
3. 做网页看板（只读）。
4. 为各 Agent 提供「HANDOFF 工具」或 CLI，封装对 API 的调用。
5. 若选方案 B，再加 export 与写回 HANDOFF.md 的 job。

按此思路，即可用「API + 数据库 + 网页」替代 handoff.json，HANDOFF.md 与 API 的同步也由上述两种方案之一统一解决。
