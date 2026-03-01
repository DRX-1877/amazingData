# Learning Plan App Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans or superpowers:subagent-driven-development to implement this plan task-by-task.

**Goal:** Build an iOS app + Python backend. iOS: template/AI generation, save, check-off, statistics. Backend: Agent Teams (Planner→Writer→Reviewer) for AI plan generation.

**Architecture:** iOS Tab-based + SwiftData. Backend: FastAPI + AutoGen multi-agent. iOS calls backend API for AI generation.

**Tech Stack:** iOS: Swift 5.9+, SwiftUI, SwiftData. Backend: Python, FastAPI, AutoGen, OpenAI.

**Design Ref:** `docs/plans/2025-02-26-learning-plan-app-design.md`

**Execution Mode:** Subagent-Driven Development — one implementer subagent per task, then spec reviewer, then code reviewer. No parallel implementers.

---

## Phase 0: Project Setup

### Task 0.1: Create Xcode project

**Files:**
- Create: `LearningPlanApp/` (new iOS App project)

**Steps:**
1. Create new Xcode project: File → New → Project → App
2. Product Name: `LearningPlanApp`
3. Interface: SwiftUI
4. Language: Swift
5. Storage: SwiftData
6. Include Tests: Yes
7. Place in `amazingData/LearningPlanApp/` or separate repo at `~/code/02-my-projects/LearningPlanApp/`

**Verify:** Project builds (⌘B)

---

## Phase 1: Data Models

### Task 1.1: Core models (Plan, Phase, PlanItem, Task, ChecklistItem)

**Files:**
- Create: `LearningPlanApp/LearningPlanApp/Models/Plan.swift`
- Create: `LearningPlanApp/LearningPlanApp/Models/Phase.swift`
- Create: `LearningPlanApp/LearningPlanApp/Models/Task.swift`
- Create: `LearningPlanApp/LearningPlanApp/Models/ChecklistItem.swift`

**Plan.swift:**
```swift
import Foundation
import SwiftData

@Model
final class Plan {
    var id: UUID
    var title: String
    var createdAt: Date
    var totalWeeks: Int
    var intensity: String  // "全职" | "业余"
    @Relationship(deleteRule: .cascade, inverse: \Phase.plan)
    var phases: [Phase] = []
    @Relationship(deleteRule: .cascade, inverse: \ChecklistItem.plan)
    var checklist: [ChecklistItem] = []

    init(title: String, totalWeeks: Int, intensity: String) {
        self.id = UUID()
        self.title = title
        self.createdAt = Date()
        self.totalWeeks = totalWeeks
        self.intensity = intensity
    }

    var completionRate: Double {
        let allTasks = phases.flatMap { $0.items.flatMap { $0.tasks } }
        let total = allTasks.count
        guard total > 0 else { return 0 }
        return Double(allTasks.filter { $0.isCompleted }.count) / Double(total)
    }
}
```

**Phase.swift:**
```swift
import Foundation
import SwiftData

@Model
final class Phase {
    var id: UUID
    var name: String
    var weeksLabel: String?
    @Relationship(deleteRule: .cascade, inverse: \PlanItem.phase)
    var items: [PlanItem] = []
    var plan: Plan?

    init(name: String, weeksLabel: String? = nil) {
        self.id = UUID()
        self.name = name
        self.weeksLabel = weeksLabel
    }
}
```

**Task.swift (as PlanItem + Task):**
```swift
import Foundation
import SwiftData

@Model
final class PlanItem {
    var id: UUID
    var type: String  // "week" | "day" | "taskBlock"
    var title: String
    @Relationship(deleteRule: .cascade, inverse: \Task.planItem)
    var tasks: [Task] = []
    var stream: String?
    var phase: Phase?

    init(type: String, title: String, stream: String? = nil) {
        self.id = UUID()
        self.type = type
        self.title = title
        self.stream = stream
    }
}

@Model
final class Task {
    var id: UUID
    var content: String
    var output: String?
    var stream: String?
    var slot: String?
    var isCompleted: Bool
    var lastCheckedDate: Date?
    var planItem: PlanItem?

    init(content: String, output: String? = nil, stream: String? = nil, slot: String? = nil) {
        self.id = UUID()
        self.content = content
        self.output = output
        self.stream = stream
        self.slot = slot
        self.isCompleted = false
    }
}
```

**ChecklistItem.swift:**
```swift
import Foundation
import SwiftData

@Model
final class ChecklistItem {
    var id: UUID
    var content: String
    var duePhase: String?
    var isCompleted: Bool
    var plan: Plan?

    init(content: String, duePhase: String? = nil) {
        self.id = UUID()
        self.content = content
        self.duePhase = duePhase
        self.isCompleted = false
    }
}
```

**Verify:** Add `@Model` classes to SwiftData container in App entry point. Build.

---

### Task 1.2: Configure SwiftData container

**Files:**
- Modify: `LearningPlanApp/LearningPlanApp/App/LearningPlanApp.swift` (or `@main` App file)

**Add:**
```swift
.modelContainer(for: [Plan.self, Phase.self, PlanItem.self, Task.self, ChecklistItem.self])
```

**Verify:** Build and run in Simulator.

---

## Phase 2: Template Service

### Task 2.1: Template data structure and Quant template

**Files:**
- Create: `LearningPlanApp/LearningPlanApp/Services/TemplateService.swift`
- Create: `LearningPlanApp/LearningPlanApp/Templates/QuantTemplate.swift`

**TemplateService:**
- Define `TemplateProtocol` with `generate(weeks: Int, intensity: String) -> Plan`
- `QuantTemplate` conforms, returns Plan with phases/items from `learning-plan-detailed.md` structure (simplified Week 1-6 for MVP)

**Verify:** Unit test or preview: `TemplateService().quantTemplate.generate(weeks: 24, intensity: "全职")` returns non-empty Plan.

---

## Phase 3: Basic UI

### Task 3.1: Tab structure and HomeView

**Files:**
- Create: `LearningPlanApp/LearningPlanApp/Views/ContentView.swift` (or modify default)
- Create: `LearningPlanApp/LearningPlanApp/Views/HomeView.swift`

**ContentView:** TabView with 4 tabs (首页, 新建, 计划 placeholder, 设置)
**HomeView:** List of plans from SwiftData `@Query`, "新建" button. Empty state when no plans.

**Verify:** Run in Simulator, see tabs and empty list.

---

### Task 3.2: NewPlanView (template only)

**Files:**
- Create: `LearningPlanApp/LearningPlanApp/Views/NewPlanView.swift`

**UI:** Picker for template (量化 / AI Agent), Picker for 周期 (3–12 月), Picker for 强度. "生成" button. On tap: call TemplateService, insert Plan into ModelContext, dismiss and navigate to PlanDetailView.

**Verify:** Generate a plan from template, see it in HomeView list.

---

### Task 3.3: PlanDetailView with task list and check-off

**Files:**
- Create: `LearningPlanApp/LearningPlanApp/Views/PlanDetailView.swift`

**UI:** Sections by Phase → PlanItem. Each Task has Checkbox (Toggle). ChecklistItem at bottom. Persist `isCompleted` via SwiftData.

**Verify:** Open a plan, check a task, close and reopen — checkbox persists.

---

## Phase 4: Statistics

### Task 4.1: Completion rate and streak

**Files:**
- Create: `LearningPlanApp/LearningPlanApp/Services/StatsService.swift`
- Modify: `LearningPlanApp/LearningPlanApp/Views/HomeView.swift`

**StatsService:** `completionRate(for plan: Plan)`, `currentStreak(plans: [Plan])` (based on Task.lastCheckedDate). On task toggle, set `lastCheckedDate = Date()`.

**HomeView:** Show completion % and streak in a card at top.

**Verify:** Create plan, check tasks, see stats update.

---

## Phase 5: Backend (Agent Teams API)

### Task 5.1: Python project setup

**Files:**
- Create: `learning-plan-api/` directory
- Create: `learning-plan-api/requirements.txt`
- Create: `learning-plan-api/main.py`

**requirements.txt:**
```
fastapi>=0.104.0
uvicorn>=0.24.0
openai>=1.0.0
autogen>=0.2.0
pydantic>=2.0.0
```

**main.py:** FastAPI app with `POST /api/generate` placeholder (returns empty JSON). Run with `uvicorn main:app --reload`.

**Verify:** `curl -X POST http://localhost:8000/api/generate -H "Content-Type: application/json" -d '{"user_input":"test"}'` returns 200.

---

### Task 5.2: Plan JSON schema (Pydantic)

**Files:**
- Create: `learning-plan-api/schemas/plan.py`

**Content:** Pydantic models for Plan, Phase, PlanItem, Task, ChecklistItem matching iOS SwiftData structure. Ensure JSON serialization matches.

**Verify:** Create sample Plan in Python, `model_dump_json()` produces valid structure.

---

### Task 5.3: Planner Agent

**Files:**
- Create: `learning-plan-api/agents/planner.py`
- Create: `learning-plan-api/prompts/planner.txt`

**planner.txt:** System prompt instructing LLM to output JSON with phases, weeks, parallel structure from user input (e.g. "学量化 6个月").

**planner.py:** `def run(user_input: str, api_key: str) -> dict`. Call OpenAI chat completion, parse JSON, return structure for Writer.

**Verify:** `run("学量化全职6个月", api_key)` returns dict with phases.

---

### Task 5.4: Writer Agent

**Files:**
- Create: `learning-plan-api/agents/writer.py`
- Create: `learning-plan-api/prompts/writer.txt`

**writer.py:** `def run(plan_structure: dict, api_key: str) -> dict`. Takes Planner output, fills in tasks, stream, output for each phase. Returns full Plan JSON.

**Verify:** Pass Planner output to Writer, get complete Plan with tasks.

---

### Task 5.5: Reviewer Agent

**Files:**
- Create: `learning-plan-api/agents/reviewer.py`
- Create: `learning-plan-api/prompts/reviewer.txt`

**reviewer.py:** `def run(plan_json: dict, api_key: str) -> dict`. Validates completeness, format, fixes issues. Returns final Plan JSON.

**Verify:** Pass Writer output to Reviewer, get validated Plan.

---

### Task 5.6: Wire agents in /api/generate

**Files:**
- Modify: `learning-plan-api/main.py`

**Endpoint:** `POST /api/generate` body: `{"user_input": str, "api_key": str | null}`. If api_key is None, use `os.environ.get("OPENAI_API_KEY")`. Flow: Planner → Writer → Reviewer. Return final JSON. Handle errors.

**Verify:** Full flow with real input returns valid Plan JSON.

---

## Phase 6: iOS AI Generation (calls backend)

### Task 6.1: Usage tracking and Keychain

**Files:**
- Create: `LearningPlanApp/LearningPlanApp/Services/UsageService.swift`
- Create: `LearningPlanApp/LearningPlanApp/Services/KeychainService.swift`

**UsageService:** UserDefaults `aiGenerationCount`, max 15, `canUseAI()`, `increment()`.  
**KeychainService:** `save/get/delete` for `openai_api_key` and `backend_url`.

**Verify:** UsageService.remaining() == 15. Keychain roundtrip works.

---

### Task 6.2: AIGenerationService (backend client)

**Files:**
- Create: `LearningPlanApp/LearningPlanApp/Services/AIGenerationService.swift`

**AIGenerationService:** `generate(userInput: String) async throws -> Plan`. POST to backend URL (from Keychain/default) with `user_input`, `api_key`. Parse JSON response into Plan/Phase/Task/ChecklistItem. Insert into ModelContext. Handle network/parse errors.

**Verify:** With backend running, generate plan from iOS, see it saved.

---

### Task 6.3: AI input in NewPlanView

**Files:**
- Modify: `LearningPlanApp/LearningPlanApp/Views/NewPlanView.swift`

**UI:** TextField for natural language. "AI 生成" button. If `UsageService.canUseAI()` false → alert "试用已用完，请配置 API Key 或后端". Else call AIGenerationService, show loading, on success insert Plan and dismiss. Increment UsageService.

**Verify:** AI generation works end-to-end.

---

## Phase 7: Settings and Export

### Task 7.1: SettingsView

**Files:**
- Create: `LearningPlanApp/LearningPlanApp/Views/SettingsView.swift`

**UI:** TextField for Backend URL (from Keychain, default e.g. `http://localhost:8000`). SecureField for API Key. "保存" button. Display "试用剩余: X 次". Optional: theme toggle (极简黑白).

**Verify:** Enter Backend URL + API Key, save, restart app — both persist. Remaining count displays.

---

### Task 7.2: Export to Markdown

**Files:**
- Create: `LearningPlanApp/LearningPlanApp/Services/ExportService.swift`
- Modify: `LearningPlanApp/LearningPlanApp/Views/PlanDetailView.swift`

**ExportService:** `exportToMarkdown(plan: Plan) -> String`. Format similar to `learning-plan-detailed.md`. Add ShareLink or share sheet in PlanDetailView.

**Verify:** Export a plan, paste into Notes — valid Markdown.

---

## Phase 8: Polish

### Task 8.1: Minimal black/white theme

**Files:**
- Create: `LearningPlanApp/LearningPlanApp/Resources/Theme.swift` (if needed)
- Modify: Views to use white background, black text, gray accents

**Verify:** App matches 极简黑白 style.

---

### Task 8.2: AI Agent template

**Files:**
- Create: `LearningPlanApp/LearningPlanApp/Templates/AIAgentTemplate.swift`

**Content:** Mirror structure of `learning-plan-ai-agent.md` (simplified for MVP).

**Verify:** Select AI Agent template, generate, see appropriate phases/tasks.

---

## Subagent-Driven Workflow (Recommended)

For each task:
1. **Dispatch Implementer** with full task text + context from this plan
2. Implementer completes, self-reviews, commits
3. **Dispatch Spec Reviewer** — confirms code matches spec
4. **Dispatch Code Reviewer** — approves quality
5. Mark task complete → next task

Ref: `superpowers:subagent-driven-development`

---

## Execution Handoff

Plan complete and saved to `docs/plans/2025-02-26-learning-plan-app-implementation.md`.

**Execution:** Use Subagent-Driven Development (one implementer per task, spec + code review after each).
