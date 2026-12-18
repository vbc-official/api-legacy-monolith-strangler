---
name: api-legacy-monolith-strangler
description: >-
  Use when: Migrating a tightly coupled legacy monolith (PHP, Rails, Java, legacy Node/Python) to modern services without a risky big-bang rewrite. Plans and executes low-risk incremental migration of legacy monoliths using the Strangler Fig pattern, edge routing, anti-corruption layers, dual-write/CDC sync, and shadow traffic. Produces: Domain seam map and phased Strangler Fig cutover plan. | Kích hoạt khi cần: Hiện đại hóa Hệ thống Monolith Cũ bằng Mẫu Strangler Fig - Lập kế hoạch và thực thi di chuyển từng phần hệ thống monolith cũ ít rủi ro bằng mẫu Strangler Fig, định tuyến tại edge, lớp chống tham nhũng, đồng bộ dual-write/CDC và shadow traffic..
---

# Incrementally Modernizing Legacy Monoliths via Strangler Fig Pattern (Hiện đại hóa Hệ thống Monolith Cũ bằng Mẫu Strangler Fig)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Backend & API Architecture | **Repository:** `vbc-official/api-legacy-monolith-strangler`
> **VI Summary:** Lập kế hoạch và thực thi di chuyển từng phần hệ thống monolith cũ ít rủi ro bằng mẫu Strangler Fig, định tuyến tại edge, lớp chống tham nhũng, đồng bộ dual-write/CDC và shadow traffic.

## 1. When to Use / Khi nào kích hoạt
- Migrating a tightly coupled legacy monolith (PHP, Rails, Java, legacy Node/Python) to modern services without a risky big-bang rewrite.
- Extracting high-change or high-scale bounded contexts (auth, billing, search, notifications) incrementally.
- Establishing safe parity verification and instant rollback paths during traffic cutover.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Incrementally intercept at the edge: place an API gateway/reverse proxy in front of the monolith and route one slice (route or domain) at a time.
- Anti-Corruption Layer (ACL): translate legacy schemas, naming, and quirks at the boundary so the new service stays clean.
- Reversible cutovers: support dark-launching, shadow traffic comparison, and canary routing with instant rollback to the monolith.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Legacy Inventory** | Target endpoints/domains, database tables, shared sessions/auth, and coupling points. |
| **Edge Proxy** | API Gateway or reverse proxy (Envoy, Kong, Nginx, Cloudflare, AWS ALB) capable of path/header routing. |
| **Data Ownership Plan** | How the extracted service reads/writes data during transition (API bridge, CDC/Debezium, or shared DB with schema boundary). |
| **Parity Criteria** | Response diffing rules, latency/error budgets, and rollback triggers. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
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

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Never do a big-bang cutover without shadow read verification or canary percentage rollout.
- Maintain a single writer (source of truth) per table/entity at every migration stage to prevent split-brain data corruption.
- Every cutover step must have a tested < 1-minute rollback via proxy route or feature flag.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Allowing the new service and monolith to both write to the same tables with different business rules, causing silent data divergence.
- [!] Sharing internal database tables across both services permanently, creating a distributed monolith.
- [!] Rewriting the entire system for 12 months before shipping any production traffic.

### Verification Checklist
- [ ] Domain seam map and phased Strangler Fig cutover plan.
- [ ] Edge proxy routing config with instant rollback capability.
- [ ] Anti-Corruption Layer and single-writer data sync strategy.
- [ ] Shadow/canary parity report and legacy decommission checklist.
