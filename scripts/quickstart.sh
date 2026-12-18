#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="050"
SKILL_SLUG="api-legacy-monolith-strangler"
REPO_URL="https://github.com/vbc-official/api-legacy-monolith-strangler.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Legacy Inventory" "Target endpoints/domains, database tables, shared sessions/auth, and coupling points."
  printf '  - %s: %s\n' "Edge Proxy" "API Gateway or reverse proxy (Envoy, Kong, Nginx, Cloudflare, AWS ALB) capable of path/header routing."
  printf '  - %s: %s\n' "Data Ownership Plan" "How the extracted service reads/writes data during transition (API bridge, CDC/Debezium, or shared DB with schema boundary)."
  printf '  - %s: %s\n' "Parity Criteria" "Response diffing rules, latency/error budgets, and rollback triggers."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Domain seam map and phased Strangler Fig cutover plan."
  printf '%s\n' "2. [ ] Edge proxy routing config with instant rollback capability."
  printf '%s\n' "3. [ ] Anti-Corruption Layer and single-writer data sync strategy."
  printf '%s\n' "4. [ ] Shadow/canary parity report and legacy decommission checklist."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
