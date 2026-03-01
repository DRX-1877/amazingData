# HANDOFF 工作流：提交驱动 + Agent 驱动

## 核心分工

| 更新类型 | 由谁驱动 | 触发方式 | 更新内容 |
|----------|----------|----------|----------|
| **任务发布** | 功能迭代 Agent | 人工/Agent 执行 | 新增 Phase、任务描述、拆解、分配 |
| **状态流转** | Git 事件 | PR / Merge | 待审核、已完成 |

---

## 流程图

```mermaid
flowchart TB
    subgraph agent_driven [Agent 驱动 · 任务发布]
        IterAgent["功能迭代 Agent"]
        Create["创建/更新任务\nPhase 描述、拆解、分配"]
        handoff_data["handoff.json\n任务定义"]
    end

    subgraph commit_driven [提交驱动 · 状态更新]
        PR["PR 提交"] -->|"解析 [Phase D-1]"| Status1["状态 → 待审核"]
        Merge["PR 合并"] -->|"解析 merge"| Status2["状态 → 已完成"]
    end

    subgraph storage [存储]
        handoff_data
        Status1 --> handoff_data
        Status2 --> handoff_data
    end

    IterAgent --> Create
    Create --> handoff_data
```

---

## 状态机

```mermaid
stateDiagram-v2
    [*] --> 待办: Agent 创建任务
    待办 --> 进行中: Agent 分配
    进行中 --> 待审核: PR 提交 (commit 含 [Phase X-Y])
    待审核 --> 需修改: 审核失败
    需修改 --> 待审核: 修订后重新提交 PR
    待审核 --> 已完成: PR 合并
```

---

## 触发规则

| Git 事件 | 解析方式 | 状态变更 |
|----------|----------|----------|
| PR 被创建/更新 | commit message 含 `[Phase D-1]` | → 待审核 |
| PR 被合并 | merge commit 或 PR 关联 | → 已完成 |
| PR 被关闭(未合并) | - | → 需修改（或保持待审核） |

---

## 数据流总览

```mermaid
flowchart LR
    subgraph input [输入]
        A1["功能迭代 Agent\n创建/发布任务"]
        A2["PR 提交\n→ 待审核"]
        A3["PR 合并\n→ 已完成"]
    end

    subgraph core [核心]
        JSON["handoff.json"]
    end

    subgraph output [输出]
        MD["HANDOFF.md"]
        Web["网页看板"]
    end

    A1 --> JSON
    A2 --> JSON
    A3 --> JSON
    JSON --> MD
    JSON --> Web
```
