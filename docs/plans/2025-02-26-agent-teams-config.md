# Agent Teams 配置说明

**用途**：后端 AI 生成学习计划时的多 Agent 协作配置  
**参考**：AutoGen、CrewAI 多 Agent 模式

---

## 1. Agent 角色定义

| Agent | 职责 | 输入 | 输出 |
|-------|------|------|------|
| **Planner** | 解析用户意图，输出计划骨架 | `user_input` | `{ phases, total_weeks, intensity }` |
| **Writer** | 填充周/日任务、流、产出 | Planner 输出 | 完整 `Plan` JSON |
| **Reviewer** | 校验、补全、格式修正 | Writer 输出 | 最终 `Plan` JSON |

---

## 2. JSON 结构约定（与 iOS 一致）

```json
{
  "title": "string",
  "total_weeks": 24,
  "intensity": "全职",
  "phases": [
    {
      "name": "第一阶段",
      "weeks_label": "1-3月",
      "items": [
        {
          "type": "week",
          "title": "Week 1",
          "stream": "A",
          "tasks": [
            {
              "content": "CFA QIA 多重回归阅读",
              "output": "笔记",
              "stream": "A",
              "slot": "上午"
            }
          ]
        }
      ]
    }
  ],
  "checklist": [
    { "content": "1月末验收", "due_phase": "第一阶段" }
  ]
}
```

---

## 3. Planner System Prompt 要点

```
你是一个学习计划规划专家。根据用户的自然语言描述，输出学习计划的结构（JSON）。

用户会描述：想学什么、多长时间、全职还是业余。

你必须输出严格符合以下 JSON schema 的结构（仅输出 JSON，无其他文字）：
{
  "title": "计划标题",
  "total_weeks": 数字,
  "intensity": "全职"或"业余",
  "phases": [
    {
      "name": "阶段名",
      "weeks_label": "如 1-3月",
      "items": []  // 可先为空，Writer 会填充
    }
  ],
  "checklist": []
}

参考结构：学习计划通常分 2-4 个阶段，每阶段数周到数月。根据用户描述的周期合理划分。
```

---

## 4. Writer System Prompt 要点

```
你是学习计划内容撰写专家。根据 Planner 提供的阶段结构，填充具体的周/日任务。

每个 Phase 的 items 应包含 type 为 "week" 或 "day" 的块，每个块有 tasks 数组。
每个 Task 包含：content（任务描述）, output（预期产出）, stream（A/B/C）, slot（上午/下午/晚上）。

参考已有学习计划模板（量化、AI Agent）的任务颗粒度和风格。任务要具体、可执行、有产出。
```

---

## 5. Reviewer System Prompt 要点

```
你是学习计划质量评审专家。检查 Writer 输出的 Plan JSON：

1. 结构完整：phases、items、tasks、checklist 齐全
2. 格式正确：符合 JSON schema
3. 逻辑合理：阶段顺序、任务依赖
4. 补充遗漏：如有空 items 或明显缺失，补充合理内容
5. 验收清单：checklist 应覆盖各阶段关键验收点

输出修正后的完整 Plan JSON（仅 JSON）。
```

---

## 6. 调用流程

```
1. POST /api/generate { "user_input": "学量化全职6个月", "api_key": "sk-xxx" }
2. api_key = body.api_key or os.environ["OPENAI_API_KEY"]
3. planner_output = planner.run(user_input, api_key)
4. writer_output = writer.run(planner_output, api_key)
5. reviewer_output = reviewer.run(writer_output, api_key)
6. return reviewer_output
```

---

## 7. 可选：AutoGen 实现

若用 AutoGen 的 `GroupChat`：

```python
planner_agent = autogen.AssistantAgent(name="planner", ...)
writer_agent = autogen.AssistantAgent(name="writer", ...)
reviewer_agent = autogen.AssistantAgent(name="reviewer", ...)
groupchat = autogen.GroupChat(agents=[...], speaker_selection_method="round_robin")
```

或简化：三个 Agent 串行调用 OpenAI API，不用 AutoGen GroupChat，逻辑更直观。

---

*配置说明完成。实现时参考此文档编写 prompts 和 agent 逻辑。*
