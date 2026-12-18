#!/usr/bin/env python3
"""Python runner and input validator for api-legacy-monolith-strangler."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "050",
  "slug": "api-legacy-monolith-strangler",
  "title": "Incrementally Modernizing Legacy Monoliths via Strangler Fig Pattern",
  "description": "Plans and executes low-risk incremental migration of legacy monoliths using the Strangler Fig pattern, edge routing, anti-corruption layers, dual-write/CDC sync, and shadow traffic.",
  "category": "Backend & API Architecture",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Legacy Inventory",
      "detail": "Target endpoints/domains, database tables, shared sessions/auth, and coupling points."
    },
    {
      "field": "Edge Proxy",
      "detail": "API Gateway or reverse proxy (Envoy, Kong, Nginx, Cloudflare, AWS ALB) capable of path/header routing."
    },
    {
      "field": "Data Ownership Plan",
      "detail": "How the extracted service reads/writes data during transition (API bridge, CDC/Debezium, or shared DB with schema boundary)."
    },
    {
      "field": "Parity Criteria",
      "detail": "Response diffing rules, latency/error budgets, and rollback triggers."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Identify Seams and Select First Vertical Slice",
      "actions": [
        "Map domain boundaries and dependencies; pick a cohesive, high-value, low-coupling slice (avoid starting with the most entangled core table).",
        "Introduce an edge proxy in front of the monolith if one does not already exist, routing 100% of traffic to the monolith initially."
      ]
    },
    {
      "stepTitle": "Build Anti-Corruption Layer and Shared Auth Bridge",
      "actions": [
        "Ensure the new service validates the exact same session/JWT tokens as the monolith so users experience seamless auth.",
        "Isolate legacy data formats behind an ACL adapter so legacy column names and status codes do not pollute the new domain model."
      ]
    },
    {
      "stepTitle": "Synchronize Data Safely During Transition",
      "actions": [
        "Start by syncing legacy DB writes to the new service's datastore via CDC (Debezium) or outbox events.",
        "Avoid uncontrolled bidirectional dual-writes; designate a single source of truth for each entity at every phase."
      ]
    },
    {
      "stepTitle": "Verify Parity with Shadow Traffic and Canary Cutover",
      "actions": [
        "Mirror read traffic (shadow/dark traffic) to the new service asynchronously and diff status codes, payloads, and latencies against the monolith.",
        "Shift live traffic gradually (1% -> 10% -> 50% -> 100%) using weighted routing or feature flags, keeping instant proxy rollback ready."
      ]
    },
    {
      "stepTitle": "Decommission Legacy Code and Data Paths",
      "actions": [
        "Once 100% traffic is stable on the new service for the burn-in window, switch writes exclusively to the new service.",
        "Remove dead routes, sync bridges, and deprecated tables from the monolith."
      ]
    }
  ],
  "rules": [
    "Never do a big-bang cutover without shadow read verification or canary percentage rollout.",
    "Maintain a single writer (source of truth) per table/entity at every migration stage to prevent split-brain data corruption.",
    "Every cutover step must have a tested < 1-minute rollback via proxy route or feature flag."
  ],
  "pitfalls": [
    "Allowing the new service and monolith to both write to the same tables with different business rules, causing silent data divergence.",
    "Sharing internal database tables across both services permanently, creating a distributed monolith.",
    "Rewriting the entire system for 12 months before shipping any production traffic."
  ],
  "checklist": [
    "Domain seam map and phased Strangler Fig cutover plan.",
    "Edge proxy routing config with instant rollback capability.",
    "Anti-Corruption Layer and single-writer data sync strategy.",
    "Shadow/canary parity report and legacy decommission checklist."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
