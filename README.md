# Incrementally Modernizing Legacy Monoliths via Strangler Fig Pattern (Hiện đại hóa Hệ thống Monolith Cũ bằng Mẫu Strangler Fig)

> **Category / Danh mục:** Backend & API Architecture | **Repository:** `vbc-official/api-legacy-monolith-strangler` | **License:** MIT

- **EN:** Plans and executes low-risk incremental migration of legacy monoliths using the Strangler Fig pattern, edge routing, anti-corruption layers, dual-write/CDC sync, and shadow traffic.
- **VI:** **Hiện đại hóa Hệ thống Monolith Cũ bằng Mẫu Strangler Fig** - Lập kế hoạch và thực thi di chuyển từng phần hệ thống monolith cũ ít rủi ro bằng mẫu Strangler Fig, định tuyến tại edge, lớp chống tham nhũng, đồng bộ dual-write/CDC và shadow traffic.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Incrementally Modernizing Legacy Monoliths via Strangler Fig Pattern** (**Hiện đại hóa Hệ thống Monolith Cũ bằng Mẫu Strangler Fig**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Migrating a tightly coupled legacy monolith (PHP, Rails, Java, legacy Node/Python) to modern services without a risky big-bang rewrite.
- Extracting high-change or high-scale bounded contexts (auth, billing, search, notifications) incrementally.
- Establishing safe parity verification and instant rollback paths during traffic cutover.

**Sample Prompts (EN / VI):**
- *"Use `api-legacy-monolith-strangler` to execute Incrementally Modernizing Legacy Monoliths via Strangler Fig Pattern for my current project."*
- *"Áp dụng skill `api-legacy-monolith-strangler` (Hiện đại hóa Hệ thống Monolith Cũ bằng Mẫu Strangler Fig) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Incrementally Modernizing Legacy Monoliths via Strangler Fig Pattern."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Incrementally intercept at the edge: place an API gateway/reverse proxy in front of the monolith and route one slice (route or domain) at a time.
- Anti-Corruption Layer (ACL): translate legacy schemas, naming, and quirks at the boundary so the new service stays clean.
- Reversible cutovers: support dark-launching, shadow traffic comparison, and canary routing with instant rollback to the monolith.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Legacy Inventory** | Target endpoints/domains, database tables, shared sessions/auth, and coupling points. |
| **Edge Proxy** | API Gateway or reverse proxy (Envoy, Kong, Nginx, Cloudflare, AWS ALB) capable of path/header routing. |
| **Data Ownership Plan** | How the extracted service reads/writes data during transition (API bridge, CDC/Debezium, or shared DB with schema boundary). |
| **Parity Criteria** | Response diffing rules, latency/error budgets, and rollback triggers. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Legacy Inventory": "<Target endpoints/domains, database tables, share>",
  "Edge Proxy": "<API Gateway or reverse proxy (Envoy, Kong, Nginx>",
  "Data Ownership Plan": "<How the extracted service reads/writes data duri>",
  "Parity Criteria": "<Response diffing rules, latency/error budgets, a>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Identify Seams and Select First Vertical Slice
  - Map domain boundaries and dependencies; pick a cohesive, high-value, low-coupling slice (avoid starting with the most entangled core table).
  - Introduce an edge proxy in front of the monolith if one does not already exist, routing 100% of traffic to the monolith initially.

### Step 2: Build Anti-Corruption Layer and Shared Auth Bridge
  - Ensure the new service validates the exact same session/JWT tokens as the monolith so users experience seamless auth.
  - Isolate legacy data formats behind an ACL adapter so legacy column names and status codes do not pollute the new domain model.

### Step 3: Synchronize Data Safely During Transition
  - Start by syncing legacy DB writes to the new service's datastore via CDC (Debezium) or outbox events.
  - Avoid uncontrolled bidirectional dual-writes; designate a single source of truth for each entity at every phase.

### Step 4: Verify Parity with Shadow Traffic and Canary Cutover
  - Mirror read traffic (shadow/dark traffic) to the new service asynchronously and diff status codes, payloads, and latencies against the monolith.
  - Shift live traffic gradually (1% -> 10% -> 50% -> 100%) using weighted routing or feature flags, keeping instant proxy rollback ready.

### Step 5: Decommission Legacy Code and Data Paths
  - Once 100% traffic is stable on the new service for the burn-in window, switch writes exclusively to the new service.
  - Remove dead routes, sync bridges, and deprecated tables from the monolith.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Never do a big-bang cutover without shadow read verification or canary percentage rollout.
- Maintain a single writer (source of truth) per table/entity at every migration stage to prevent split-brain data corruption.
- Every cutover step must have a tested < 1-minute rollback via proxy route or feature flag.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Allowing the new service and monolith to both write to the same tables with different business rules, causing silent data divergence.
- [!] Sharing internal database tables across both services permanently, creating a distributed monolith.
- [!] Rewriting the entire system for 12 months before shipping any production traffic.

### Verification Checklist
- [ ] Domain seam map and phased Strangler Fig cutover plan.
- [ ] Edge proxy routing config with instant rollback capability.
- [ ] Anti-Corruption Layer and single-writer data sync strategy.
- [ ] Shadow/canary parity report and legacy decommission checklist.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/api-legacy-monolith-strangler.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\api-legacy-monolith-strangler` (Windows) or `~/.gemini/config/plugins/api-legacy-monolith-strangler` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/api-legacy-monolith-strangler/` into `.agents/skills/api-legacy-monolith-strangler` or `.claude/skills/api-legacy-monolith-strangler`.

### Repository Layout / Cấu trúc tệp
```text
api-legacy-monolith-strangler/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/api-legacy-monolith-strangler/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
