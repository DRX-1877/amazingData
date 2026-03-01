# HANDOFF API 可执行任务清单

> 依据 `docs/plans/handoff-api-spec.md` 拆解。执行顺序按依赖排列；完成后在本文或 HANDOFF 中打勾。

---

## Phase H：HANDOFF API 服务

### H-1：项目与数据库（后端）

| # | 任务 | 验收 |
|---|------|------|
| H-1.1 | 新建 Python 项目目录（如 `handoff-api/`），FastAPI + SQLAlchemy + Pydantic | 能 `uvicorn` 启动、返回健康检查 |
| H-1.2 | 选定数据库（Postgres 或 SQLite），配置连接与迁移方式（Alembic 或手写 migration） | 能建表、可连接 |
| H-1.3 | 定义并创建表：`meta`（key-value 或单表存愿景、分工）、`phases`（id, phase_id 如 D-1, title, status, pr_url, note, assignee, created_at, updated_at）、`phase_tasks`（phase_id, content, done）、`current_tasks`（负责、任务描述、启动命令）、`launch_instructions`（agent_type, body）、`completion_log`（date, message） | 表结构与 spec 一致 |
| H-1.4 | 编写种子数据脚本：从当前 HANDOFF 内容初始化 meta、phases（D-1/D-2/E-1/E-2 等）、current_tasks、launch_instructions、若干 completion_log | 跑脚本后 DB 有可读数据 |

**负责**：后端 Agent 或你本人。**依赖**：无。

---

### H-2：读接口（后端）

| # | 任务 | 验收 |
|---|------|------|
| H-2.1 | `GET /api/handoff`：聚合 meta + current_tasks + phases（含 status/pr/note）+ completion_log 最近 N 条，返回单一 JSON | Agent 一次拉取即可拿到等价 HANDOFF |
| H-2.2 | `GET /api/handoff/current-tasks`：仅当前待办列表 | 看板/Agent 用 |
| H-2.3 | `GET /api/handoff/phases`：所有 Phase 及状态、PR、备注 | 看板用 |
| H-2.4 | `GET /api/handoff/completion-log`：分页（page, size） | 看板用 |
| H-2.5 | `GET /api/handoff/export?format=markdown`：根据当前 DB 生成与现有 HANDOFF 结构相近的 Markdown 字符串 | 可选；用于方案 B 同步 HANDOFF.md |

**负责**：后端。**依赖**：H-1 完成。

---

### H-3：写接口（后端）

| # | 任务 | 验收 |
|---|------|------|
| H-3.1 | `POST /api/handoff/phases`：创建 Phase（phase_id, title, assignee 等） | 功能迭代 Agent 发布新任务用 |
| H-3.2 | `PATCH /api/handoff/phases/{id}`：更新 Phase 描述等（不包含 status） | 功能迭代 Agent 修订任务用 |
| H-3.3 | `PATCH /api/handoff/phases/{id}/status`：更新 status、pr_url、note（待办/进行中/待审核/需修改/已完成） | 提交驱动 + 测试 Agent 用 |
| H-3.4 | `POST /api/handoff/phase-tasks`：为某 Phase 增加一条子项（如 checklist 一行） | 可选 |
| H-3.5 | `PATCH /api/handoff/current-tasks` 或 单独接口：更新当前待办表（替换/增删行） | 功能迭代 Agent 更新「当前待办」 |
| H-3.6 | `PATCH /api/handoff/launch-instructions`：按 agent_type 更新某条启动指令 | 功能迭代 Agent 用 |
| H-3.7 | `POST /api/handoff/completion-log`：追加一条 completion_log | 测试 Agent 或功能迭代 Agent 用 |

**负责**：后端。**依赖**：H-2 完成。

---

### H-4：GitHub 提交驱动（后端 + CI）

| # | 任务 | 验收 |
|---|------|------|
| H-4.1 | `POST /api/handoff/webhooks/github`：接收 GitHub Webhook payload；解析 event 类型（pull_request opened/synchronize/closed、merge）；从 PR title 或 commit message 解析 `[Phase X-Y]`；查 phases 表得到对应记录，调内部逻辑更新 status（opened → 待审核 + pr_url，merged → 已完成） | 本地用 ngrok 或 GitHub 配 Webhook 能触发并更新 DB |
| H-4.2 | 在 repo 中配置 GitHub Webhook，指向该接口；或改为 GitHub Actions：在 PR 创建/合并时用 curl 调 `PATCH .../phases/{id}/status`（需 Actions 能拿到 phase id 或通过 phase_id 查询） | PR 打开/合并后，看板/GET phases 能看到状态变化 |

**负责**：后端 + 你配置 Webhook/Actions。**依赖**：H-3 完成。

---

### H-5：网页看板（前端）

| # | 任务 | 验收 |
|---|------|------|
| H-5.1 | 单页 HTML+JS（或 FastAPI 挂模板）：调用 `GET /api/handoff` 或分别调 current-tasks、phases、completion-log | 页面能展示当前待办、Phase 列表（状态/PR/备注）、更新日志 |
| H-5.2 | 样式与布局：表格或卡片，状态用标签区分（待办/待审核/已完成等） | 可读即可 |
| H-5.3 | 部署：与 API 同域或配置 CORS；静态文件放你服务器或 CDN | 浏览器打开看板可见最新数据 |

**负责**：前端或全栈。**依赖**：H-2 可用。

---

### H-6：Agent 使用方式（文档 + 可选工具）

| # | 任务 | 验收 |
|---|------|------|
| H-6.1 | 文档：在 HANDOFF 或 docs 中写明「HANDOFF 以 API 为准」；给出 API base URL；说明功能迭代 Agent 通过 API 发布/更新任务，后端/iOS/测试 Agent 通过 `GET /api/handoff` 或 current-tasks 获取上下文 | 新 Agent 按文档即可对接 |
| H-6.2 | 可选：编写 CLI 或简单脚本（如 `handoff get`、`handoff set-phase-status D-1 待审核`），封装对 API 的调用，供 Agent 或人工使用 | 按需 |

**负责**：功能迭代 Agent 或你本人。**依赖**：H-2、H-3 可用。

---

### H-7：与 HANDOFF.md 的同步（可选）

| # | 任务 | 验收 |
|---|------|------|
| H-7.1 | 若选方案 B：定时任务或 CI 调用 `GET /api/handoff/export?format=markdown`，将返回内容写回 `docs/HANDOFF.md` 并 commit（需 token 与 git 配置） | 文件与 API 内容一致 |
| H-7.2 | 若选方案 A：在 `docs/HANDOFF.md` 顶部注明「真相源为 HANDOFF API，本文件仅供参考或不再更新」 | 避免误以为以文件为准 |

**负责**：你或功能迭代 Agent。**依赖**：H-2.5 与部署就绪。

---

## 执行顺序汇总

```mermaid
flowchart LR
    H1["H-1 项目与库"] --> H2["H-2 读接口"]
    H2 --> H3["H-3 写接口"]
    H2 --> H5["H-5 看板"]
    H3 --> H4["H-4 提交驱动"]
    H3 --> H6["H-6 Agent 文档"]
    H4 --> H7["H-7 同步 HANDOFF.md"]
```

| 阶段 | 任务 | 可并行 |
|------|------|--------|
| 1 | H-1 | - |
| 2 | H-2 | - |
| 3 | H-3、H-5（看板只读） | H-3 与 H-5 可并行 |
| 4 | H-4、H-6 | 可并行 |
| 5 | H-7 | 可选 |

---

## 当前待办建议

- **下一步**：执行 H-1（项目 + 数据库 + 种子数据），完成后执行 H-2（读接口），再 H-3（写接口）与 H-5（看板）。
- **负责**：由你或指定「后端 Agent」按本清单实现；功能迭代 Agent 负责 H-6 文档与后续用 API 发布任务。
