#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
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
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
